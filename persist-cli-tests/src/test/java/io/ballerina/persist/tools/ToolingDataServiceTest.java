/*
 * Copyright (c) 2026, WSO2 LLC. (http://www.wso2.com).
 *
 * WSO2 LLC. licenses this file to you under the Apache License,
 * Version 2.0 (the "License"); you may not use this file except
 * in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied. See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */

package io.ballerina.persist.tools;

import org.testng.Assert;
import org.testng.annotations.DataProvider;
import org.testng.annotations.Test;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;

/**
 * End-to-end tests of data service generation, run through the test distribution as `bal` would be run.
 */
public class ToolingDataServiceTest {

    private static final Path SOURCES = Paths.get("build", "generated-sources").toAbsolutePath();
    private static final Path DISTRIBUTION = Paths.get("build", "ballerina-distribution").toAbsolutePath();
    private static final Path GOLDEN_MODELS = Paths.get("..", "persist-core", "src", "test", "resources",
            "dataservice").toAbsolutePath().normalize();
    private static final String SERVICE = "dataservice.bal";
    private static final String TYPES = "dataservice_types.bal";
    private static final String CONFIG = "dataservice_config.bal";

    private static final String MODEL = """
            import ballerina/dataservice;
            import ballerina/persist as _;
            import ballerina/time;

            @dataservice:Expose
            type Employee record {|
                readonly int id;
                string name;
                time:Date hiredOn;
            |};

            @dataservice:Expose {operations: [dataservice:READ]}
            type Assignment record {|
                readonly string projectCode;
                readonly int seq;
                decimal hours;
            |};

            type AuditLog record {|
                readonly int id;
                string entry;
            |};
            """;
    private static final String PLAIN_MODEL = """
            import ballerina/persist as _;

            type Employee record {|
                readonly int id;
                string name;
            |};

            type Department record {|
                readonly int id;
                string name;
            |};
            """;

    private record Result(int exitCode, String output) {
    }

    // Behaviour

    // H2 reads a time:Utc back from a TIMESTAMP column as local time, so the service runs in UTC.
    @Test(description = "Every operation and error of the HTTP data service against the H2 datastore")
    public void testBehaviourH2() throws IOException, InterruptedException {
        Path project = SOURCES.resolve("tool_test_dataservice_h2");
        assertSucceeded(bal(project, Map.of(), "build", "--offline"));
        Path db = Files.createDirectories(project.resolve("db"));
        Path init = db.resolve("init.sql");
        // H2 runs the INIT script on every new connection, so the schema must not drop tables.
        String schema = Files.readAllLines(project.resolve("generated").resolve("script.sql")).stream()
                .filter(line -> !line.startsWith("DROP"))
                .map(line -> line.replace("CREATE TABLE ", "CREATE TABLE IF NOT EXISTS "))
                .collect(Collectors.joining(System.lineSeparator()));
        Files.writeString(init, schema);
        Files.writeString(project.resolve("tests").resolve("Config.toml"), """
                [dataserviceConfig]
                port = 9591
                pageSize = 5
                maxPageSize = 5

                [dataserviceConfig.serviceConfig.cors]
                allowOrigins = ["https://app.example.com"]
                allowMethods = ["GET", "POST", "PATCH", "DELETE"]

                [dataservice_test.dataservice_h2]
                url = "jdbc:h2:mem:dstest;DB_CLOSE_DELAY=-1;INIT=RUNSCRIPT FROM '{init}'"
                user = "sa"
                password = ""
                """.replace("{init}", init.toString().replace('\\', '/')));
        assertTestsPassed(bal(project, Map.of("TZ", "UTC"), "test", "--offline"), 64);
    }

    @Test(description = "Authentication, scopes and relation checks of a service with auth, against H2")
    public void testAuthBehaviourH2() throws IOException, InterruptedException {
        Path project = SOURCES.resolve("tool_test_dataservice_auth");
        Result build = bal(project, Map.of(), "build", "--offline");
        assertSucceeded(build);
        Assert.assertFalse(build.output().contains("WARNING: the relation"), build.output());
        Path db = Files.createDirectories(project.resolve("db"));
        Path init = db.resolve("init.sql");
        String schema = Files.readAllLines(project.resolve("generated").resolve("script.sql")).stream()
                .filter(line -> !line.startsWith("DROP"))
                .map(line -> line.replace("CREATE TABLE ", "CREATE TABLE IF NOT EXISTS "))
                .collect(Collectors.joining(System.lineSeparator()));
        Files.writeString(init, schema);
        Files.writeString(project.resolve("tests").resolve("Config.toml"), """
                [dataserviceConfig]
                port = 9592

                [[dataserviceConfig.serviceConfig.auth]]
                [dataserviceConfig.serviceConfig.auth.fileUserStoreConfig]

                [[dataserviceConfig.serviceConfig.auth]]
                [dataserviceConfig.serviceConfig.auth.jwtValidatorConfig]
                issuer = "dataservice"
                [dataserviceConfig.serviceConfig.auth.jwtValidatorConfig.signatureConfig]
                secret = "dataservice-test-secret"

                [dataservice_test.dataservice_auth]
                url = "jdbc:h2:mem:dsauth;DB_CLOSE_DELAY=-1;INIT=RUNSCRIPT FROM '{init}'"
                user = "sa"
                password = ""

                [[ballerina.auth.users]]
                username = "reader"
                password = "reader"
                scopes = ["hr:read"]

                [[ballerina.auth.users]]
                username = "org"
                password = "org"
                scopes = ["org:read"]

                [[ballerina.auth.users]]
                username = "writer"
                password = "writer"
                scopes = ["employees:create"]

                [[ballerina.auth.users]]
                username = "updater"
                password = "updater"
                scopes = ["employees:update", "hr:admin"]

                [[ballerina.auth.users]]
                username = "editor"
                password = "editor"
                scopes = ["employees:update", "hr:read"]
                """.replace("{init}", init.toString().replace('\\', '/')));
        assertTestsPassed(bal(project, Map.of(), "test", "--offline"), 15);
    }

    @Test(description = "The GraphQL data service against the H2 datastore")
    public void testGraphqlBehaviourH2() throws IOException, InterruptedException {
        Path project = SOURCES.resolve("tool_test_dataservice_graphql");
        assertSucceeded(bal(project, Map.of(), "build", "--offline"));
        Path db = Files.createDirectories(project.resolve("db"));
        Path init = db.resolve("init.sql");
        String schema = Files.readAllLines(project.resolve("generated").resolve("script.sql")).stream()
                .filter(line -> !line.startsWith("DROP"))
                .map(line -> line.replace("CREATE TABLE ", "CREATE TABLE IF NOT EXISTS "))
                .collect(Collectors.joining(System.lineSeparator()));
        Files.writeString(init, schema);
        Files.writeString(project.resolve("tests").resolve("Config.toml"), """
                [dataserviceConfig]
                port = 9593
                pageSize = 2
                maxPageSize = 3

                [dataservice_test.dataservice_graphql]
                url = "jdbc:h2:mem:dsgraphql;DB_CLOSE_DELAY=-1;INIT=RUNSCRIPT FROM '{init}'"
                user = "sa"
                password = ""
                """.replace("{init}", init.toString().replace('\\', '/')));
        // H2 reads a time:Utc back from a TIMESTAMP column as local time, so the service runs in UTC.
        assertTestsPassed(bal(project, Map.of("TZ", "UTC"), "test", "--offline"), 69);
    }

    @Test(description = "Authentication, scopes and relation checks of the GraphQL data service, against H2")
    public void testGraphqlAuthBehaviourH2() throws IOException, InterruptedException {
        Path project = SOURCES.resolve("tool_test_dataservice_graphql_auth");
        assertSucceeded(bal(project, Map.of(), "build", "--offline"));
        Path db = Files.createDirectories(project.resolve("db"));
        Path init = db.resolve("init.sql");
        String schema = Files.readAllLines(project.resolve("generated").resolve("script.sql")).stream()
                .filter(line -> !line.startsWith("DROP"))
                .map(line -> line.replace("CREATE TABLE ", "CREATE TABLE IF NOT EXISTS "))
                .collect(Collectors.joining(System.lineSeparator()));
        Files.writeString(init, schema);
        Files.writeString(project.resolve("tests").resolve("Config.toml"), """
                [dataserviceConfig]
                port = 9594

                [dataserviceConfig.serviceConfig.cors]
                allowOrigins = ["https://app.example.com"]

                [[dataserviceConfig.serviceConfig.auth]]
                [dataserviceConfig.serviceConfig.auth.fileUserStoreConfig]

                [[dataserviceConfig.serviceConfig.auth]]
                scopes = ["jwt:default"]
                [dataserviceConfig.serviceConfig.auth.jwtValidatorConfig]
                issuer = "dataservice"
                [dataserviceConfig.serviceConfig.auth.jwtValidatorConfig.signatureConfig]
                secret = "dataservice-test-secret"

                [dataservice_test.dataservice_graphql_auth]
                url = "jdbc:h2:mem:dsgraphqlauth;DB_CLOSE_DELAY=-1;INIT=RUNSCRIPT FROM '{init}'"
                user = "sa"
                password = ""

                [[ballerina.auth.users]]
                username = "admin"
                password = "admin"
                scopes = ["hr:read", "hr:admin", "employees:create", "employees:update", "assignments:read"]

                [[ballerina.auth.users]]
                username = "reader"
                password = "reader"
                scopes = ["hr:read"]

                [[ballerina.auth.users]]
                username = "writer"
                password = "writer"
                scopes = ["employees:create", "employees:update"]

                [[ballerina.auth.users]]
                username = "remover"
                password = "remover"
                scopes = ["hr:admin"]

                [[ballerina.auth.users]]
                username = "logger"
                password = "logger"
                scopes = ["log:write"]

                [[ballerina.auth.users]]
                username = "guest"
                password = "guest"
                """.replace("{init}", init.toString().replace('\\', '/')));
        assertTestsPassed(bal(project, Map.of(), "test", "--offline"), 19);
    }

    // Generation from bal build

    @Test(description = "The service is generated next to the client, with the default base path")
    public void testBuildGeneratesTheService() throws IOException, InterruptedException {
        Path project = project("ds_build", entry("h2", "\n[tool.persist.options.dataservice]\nprotocol = \"http\""),
                MODEL);
        assertSucceeded(build(project));
        String service = read(project.resolve("generated").resolve(SERVICE));
        Assert.assertTrue(service.startsWith("// AUTO-GENERATED FILE. DO NOT MODIFY."), service);
        Assert.assertTrue(service.contains("service http:InterceptableService /api on dataserviceListener {"),
                service);
        Assert.assertTrue(service.contains(
                "resource function get assignments/[string projectCode]/[int seq](string[]? fields = ())"), service);
        Assert.assertFalse(service.toLowerCase(Locale.ROOT).contains("auditlogs"), service);
        Assert.assertTrue(service.contains("@openapi:ServiceInfo {embed: true, title: \"ds_build\"}\n" +
                "@http:ServiceConfig {cors: dataserviceConfig.serviceConfig.cors}\n" +
                "service http:InterceptableService /api on"), service);
        Assert.assertTrue(Files.exists(project.resolve("generated").resolve(CONFIG)));
        String types = read(project.resolve("generated").resolve(TYPES));
        Assert.assertTrue(types.contains("public type EmployeePayload record {|"), types);
        Assert.assertTrue(types.contains("public type AssignmentList record {\n"), types);
        Assert.assertFalse(service.contains("public type "), service);
    }

    @Test(description = "The GraphQL service is generated with the GraphQL base path, and without GraphiQL when " +
            "introspection is off")
    public void testBuildGeneratesTheGraphqlService() throws IOException, InterruptedException {
        Path project = project("ds_build_graphql", entry("h2",
                "options.dataservice.protocol = \"graphql\"\noptions.dataservice.introspection = false"), MODEL);
        assertSucceeded(build(project));
        String service = read(project.resolve("generated").resolve(SERVICE));
        Assert.assertTrue(service.contains("@graphql:ServiceConfig {\n    introspection: false,\n" +
                "    cors: dataserviceConfig.serviceConfig.cors,\n" +
                "    maxQueryDepth: dataserviceConfig.serviceConfig.maxQueryDepth,\n" +
                "    queryComplexityConfig: {maxComplexity: dataserviceConfig.serviceConfig.maxQueryComplexity},\n" +
                "    validation: false\n}\nservice graphql:Service /graphql on dataserviceListener {"), service);
        Assert.assertTrue(service.contains("resource function get assignment(string projectCode, int seq) " +
                "returns AssignmentObject?|error {"), service);
        Assert.assertFalse(service.toLowerCase(Locale.ROOT).contains("auditlog"), service);
        Assert.assertTrue(Files.readString(project.resolve("generated").resolve(CONFIG))
                .contains("configurable dsGraphql:Config dataserviceConfig = {};"));
        String types = Files.readString(project.resolve("generated").resolve(TYPES));
        Assert.assertTrue(types.contains("public isolated service class EmployeeObject {"), types);
        Assert.assertTrue(types.contains("self._hiredOnText = dataservice:dateToString(row.hiredOn);"), types);
        Assert.assertTrue(types.contains("returns string => self._hiredOnText;"), types);
    }

    @Test(description = "An invalid field rule fails the build, and a rule without effect is a warning")
    public void testFieldRuleChecks() throws IOException, InterruptedException {
        String http = "options.dataservice.protocol = \"http\"";
        Path invalid = project("ds_rule_error", entry("h2", http), MODEL.replace("    string name;",
                "    @dataservice:Internal\n    string name;"));
        Result failed = build(invalid);
        Assert.assertNotEquals(failed.exitCode(), 0, failed.output());
        Assert.assertTrue(failed.output().contains("the field 'name' of the entity 'Employee' needs a 'value' in " +
                "@dataservice:Internal."), failed.output());
        Path noEffect = project("ds_rule_warning", entry("h2", http), MODEL.replace("    decimal hours;",
                "    @dataservice:Immutable\n    decimal hours;"));
        Result built = build(noEffect);
        Assert.assertEquals(built.exitCode(), 0, built.output());
        Assert.assertTrue(Pattern.compile("WARNING \\[model\\.bal:\\([0-9:,]+\\)] @dataservice:Immutable on the " +
                "field 'hours' of the entity 'Assignment' has no effect\\. Remove it, or add 'update' to " +
                "'operations'\\.").matcher(built.output()).find(), built.output());
    }

    @Test(description = "An invalid data service configuration stops the program at startup")
    public void testStartupFailures() throws IOException, InterruptedException {
        String database = "url = \"jdbc:h2:mem:dsstartup\"\nuser = \"sa\"\npassword = \"\"\n";
        Path plain = project("ds_startup", entry("h2", "options.dataservice.protocol = \"http\""), MODEL);
        assertSucceeded(build(plain));
        assertStartupFails(plain, database + "[dataserviceConfig]\nfoo = 1\n",
                "undefined field 'foo' provided for closed record");
        Path auth = project("ds_startup_auth", entry("h2",
                "options.dataservice.protocol = \"http\"\noptions.dataservice.auth = true"), MODEL);
        assertSucceeded(build(auth));
        assertStartupFails(auth, database, "value not provided for required configurable variable " +
                "'dataserviceConfig'");
        assertStartupFails(auth, database + "[dataserviceConfig.serviceConfig]\nauth = []\n",
                "'dataserviceConfig.serviceConfig.auth' must hold at least one");
    }

    @Test(description = "An invalid configuration stops the GraphQL data service at startup")
    public void testGraphqlStartupFailures() throws IOException, InterruptedException {
        String database = "url = \"jdbc:h2:mem:dsstartupgraphql\"\nuser = \"sa\"\npassword = \"\"\n";
        Path auth = project("ds_startup_graphql_auth", entry("h2",
                "options.dataservice.protocol = \"graphql\"\noptions.dataservice.auth = true"), MODEL);
        assertSucceeded(build(auth));
        assertStartupFails(auth, database, "value not provided for required configurable variable " +
                "'dataserviceConfig'");
        assertStartupFails(auth, database + "[dataserviceConfig.serviceConfig]\nauth = []\n",
                "'dataserviceConfig.serviceConfig.auth' must hold at least one");
        assertStartupFails(auth, database + "[dataserviceConfig]\npageSize = 0\n" +
                "[[dataserviceConfig.serviceConfig.auth]]\n" +
                "[dataserviceConfig.serviceConfig.auth.fileUserStoreConfig]\n",
                "'dataserviceConfig.pageSize' must be between 1 and");
        assertStartupFails(auth, database + "[dataserviceConfig.serviceConfig]\nmaxQueryComplexity = 0\n" +
                "[[dataserviceConfig.serviceConfig.auth]]\n" +
                "[dataserviceConfig.serviceConfig.auth.fileUserStoreConfig]\n",
                "The configurable value 'dataserviceConfig.serviceConfig.maxQueryComplexity' must be at least 1, " +
                        "found 0.");
    }

    @Test(description = "With introspection = false, the service does not publish its OpenAPI definition")
    public void testIntrospectionOff() throws IOException, InterruptedException {
        Path project = project("ds_introspection", entry("h2",
                "\n[tool.persist.options.dataservice]\nprotocol = \"http\"\nintrospection = false"), MODEL);
        assertSucceeded(build(project));
        String service = read(project.resolve("generated").resolve(SERVICE));
        Assert.assertFalse(service.contains("openapi"), service);
        Assert.assertTrue(service.contains("\nservice http:InterceptableService /api on dataserviceListener {"),
                service);
    }

    @Test(description = "Changing the base path, dotted or in a table, regenerates the service, and removing the " +
            "options deletes it")
    public void testRegenerationAndCleanup() throws IOException, InterruptedException {
        Path project = project("ds_regenerate", entry("h2", "options.dataservice.protocol = \"http\""),
                MODEL);
        assertSucceeded(build(project));
        Path service = project.resolve("generated").resolve(SERVICE);
        Assert.assertTrue(read(service).contains("service http:InterceptableService /api on"));

        writeToml(project, entry("h2", "\n[tool.persist.options.dataservice]\nprotocol = \"http\"\n" +
                "basePath = \"/hr/v2/\""));
        assertSucceeded(build(project));
        Assert.assertTrue(read(service).contains("service http:InterceptableService /hr/v2 on"));
        Assert.assertTrue(read(service).contains("dsHttp:toLocation(\"/hr/v2/employees\""));

        writeToml(project, entry("h2", ""));
        Result result = build(project);
        Assert.assertFalse(Files.exists(service), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(CONFIG)));
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(TYPES)));
        Assert.assertTrue(Files.exists(project.resolve("generated").resolve("persist_client.bal")));
        Assert.assertTrue(result.output().contains("WARNING: the model has @dataservice:Expose annotations, but no " +
                "data service is generated. Set 'options.dataservice.protocol' in the [[tool.persist]] entry to " +
                "generate one."), result.output());
    }

    @Test(description = "Removing the options while moving the client to a submodule deletes the service")
    public void testCleanupAfterTargetModuleChange() throws IOException, InterruptedException {
        Path project = project("ds_cleanup_module", entry("h2", "options.dataservice.protocol = \"http\""),
                MODEL);
        assertSucceeded(build(project));
        Path service = project.resolve("generated").resolve(SERVICE);
        Assert.assertTrue(Files.exists(service));

        writeToml(project, entry("h2", "targetModule = \"ds_cleanup_module.db\""));
        Result result = build(project);
        Assert.assertFalse(Files.exists(service), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(CONFIG)), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(TYPES)), result.output());
    }

    @Test(description = "Without options.dataservice and annotations, persist behaves as it does today")
    public void testNoDataService() throws IOException, InterruptedException {
        Path project = project("ds_none", entry("h2", ""), PLAIN_MODEL);
        Result result = build(project);
        assertSucceeded(result);
        Assert.assertFalse(result.output().contains("@dataservice:Expose"), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(SERVICE)));
    }

    @Test(dataProvider = "sqlDatastores", description = "The generated package compiles on every SQL datastore")
    public void testCompilesOnEverySqlDatastore(String datastore) throws IOException, InterruptedException {
        Path project = project("ds_datastore_" + datastore,
                entry(datastore, "options.dataservice.protocol = \"http\""), MODEL);
        assertSucceeded(build(project));
        Assert.assertTrue(Files.exists(project.resolve("generated").resolve(SERVICE)));
    }

    @DataProvider
    public Object[][] sqlDatastores() {
        return new Object[][]{{"h2"}, {"mysql"}, {"mssql"}, {"postgresql"}};
    }

    @Test(dataProvider = "goldenModels", description = "Each model of the generator's expected outputs compiles")
    public void testGoldenModelCompiles(String model, boolean auth) throws IOException, InterruptedException {
        Path project = project("ds_golden_" + model, entry("h2", "options.dataservice.protocol = \"http\"" +
                (auth ? "\noptions.dataservice.auth = true" : "")), read(GOLDEN_MODELS.resolve(model)
                .resolve("model.bal")));
        assertSucceeded(build(project));
        Assert.assertTrue(Files.exists(project.resolve("generated").resolve(SERVICE)));
    }

    @DataProvider
    public Object[][] goldenModels() {
        return new Object[][]{{"auth", true}, {"combinations", false}, {"composite", false}, {"employees", false},
                {"generated_key", false}, {"key_relations", false}, {"rules", false}, {"wire", false}};
    }

    @Test(dataProvider = "graphqlGoldenModels", description = "Each model of the GraphQL generator's expected " +
            "outputs compiles")
    public void testGraphqlGoldenModelCompiles(String model, boolean auth) throws IOException, InterruptedException {
        Path project = project("ds_golden_graphql_" + model, entry("h2", "options.dataservice.protocol = \"graphql\"" +
                (auth ? "\noptions.dataservice.auth = true" : "")),
                Files.readString(GOLDEN_MODELS.resolve("graphql").resolve(model).resolve("model.bal")));
        assertSucceeded(build(project));
        Assert.assertTrue(Files.exists(project.resolve("generated").resolve(SERVICE)));
    }

    @DataProvider
    public Object[][] graphqlGoldenModels() {
        return new Object[][]{{"demo", false}, {"relations", false}, {"writes", false}, {"types", false},
                {"auth", true}, {"constraints", false}};
    }

    @Test(dataProvider = "otherDatastores", description = "Every datastore other than a SQL datastore fails the build")
    public void testBuildRejectsOtherDatastore(String datastore) throws IOException, InterruptedException {
        Path project = project("ds_datastore_" + datastore,
                entry(datastore, "options.dataservice.protocol = \"http\""), MODEL);
        Result result = build(project);
        Assert.assertNotEquals(result.exitCode(), 0, result.output());
        Assert.assertTrue(result.output().contains(sqlOnly(datastore)), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(SERVICE)), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve("persist_client.bal")), result.output());
    }

    @DataProvider
    public Object[][] otherDatastores() {
        return new Object[][]{{"inmemory"}, {"googlesheets"}, {"redis"}};
    }

    // Messages from bal build

    @Test(dataProvider = "buildErrors", description = "Each Ballerina.toml and model error fails the build")
    public void testBuildError(String name, String options, String filePath, String model, String message)
            throws IOException, InterruptedException {
        String toml = entry("h2", options);
        if (filePath != null) {
            toml = toml.replace("filePath = \"persist/model.bal\"", "filePath = \"" + filePath + "\"");
        }
        Path project = project("ds_error_" + name, toml, model);
        if (filePath != null) {
            Files.createDirectories(Objects.requireNonNull(project.resolve(filePath).getParent()));
            Files.move(project.resolve("persist").resolve("model.bal"), project.resolve(filePath));
        }
        Result result = build(project);
        Assert.assertNotEquals(result.exitCode(), 0, result.output());
        Assert.assertTrue(result.output().contains(message), "expected '" + message + "' in:\n" + result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(SERVICE)), result.output());
    }

    @Test(description = "Changing the datastore regenerates the sources of an unchanged model")
    public void testDatastoreChangeRegenerates() throws IOException, InterruptedException {
        Path project = project("ds_datastore_change", entry("h2", "options.dataservice.protocol = \"http\""), MODEL);
        assertSucceeded(build(project));
        Path toml = project.resolve("Ballerina.toml");
        Files.writeString(toml, read(toml).replace("options.datastore = \"h2\"", "options.datastore = \"mysql\""));
        assertSucceeded(build(project));
        Assert.assertTrue(read(project.resolve("generated").resolve("persist_client.bal")).contains("mysql"),
                "the client was not regenerated for mysql");
    }

    @Test(description = "A GraphQL data service over an eagerly loading client compiles")
    public void testGraphqlEagerLoadingCompiles() throws IOException, InterruptedException {
        Path project = project("ds_graphql_eager_loading", entry("h2", "options.eagerLoading = true\n" +
                "options.dataservice.protocol = \"graphql\""), MODEL);
        assertSucceeded(build(project));
        Assert.assertTrue(read(project.resolve("generated").resolve(SERVICE)).contains("[]|persist:Error items = "));
    }

    @Test(description = "A data service over an eagerly loading client compiles")
    public void testEagerLoadingCompiles() throws IOException, InterruptedException {
        Path project = project("ds_eager_loading", entry("h2", "options.eagerLoading = true\n" +
                "options.dataservice.protocol = \"http\""), MODEL);
        assertSucceeded(build(project));
        Assert.assertTrue(read(project.resolve("generated").resolve(SERVICE)).contains("[]|persist:Error rows = "));
    }

    @Test(description = "A data service needs the only entry of the default model")
    public void testSharedModelEntries() throws IOException, InterruptedException {
        String batch = "\n[[tool.persist]]\nid = \"batch\"\nfilePath = \"persist/model.bal\"\n" +
                "targetModule = \"ds_shared_entries.db\"\noptions.datastore = \"h2\"\n";
        Path project = project("ds_shared_entries", entry("h2", "options.dataservice.protocol = \"http\"") + batch,
                MODEL);
        Result result = build(project);
        Assert.assertNotEquals(result.exitCode(), 0, result.output());
        Assert.assertTrue(result.output().contains("the persist model persist/model.bal has more than one " +
                "[[tool.persist]] entry, and a data service needs one."), result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(SERVICE)), result.output());
    }

    @Test(description = "add does not add a second entry of the default model when a data service is involved")
    public void testAddSecondEntry() throws IOException, InterruptedException {
        String message = "ERROR: a data service needs the only [[tool.persist]] entry of persist/model.bal, and " +
                "Ballerina.toml already has one. Change that entry instead of adding another.";
        Path plain = project("ds_add_second_plain", entry("h2", ""), MODEL);
        String plainToml = read(plain.resolve("Ballerina.toml"));
        Result withService = bal(plain, Map.of(), "persist", "add", "--datastore", "h2", "--dataservice", "http",
                "--id", "api");
        Assert.assertTrue(withService.output().contains(message), withService.output());
        Assert.assertEquals(read(plain.resolve("Ballerina.toml")), plainToml);
        Path service = project("ds_add_second_service", entry("h2", "options.dataservice.protocol = \"http\""),
                MODEL);
        String serviceToml = read(service.resolve("Ballerina.toml"));
        Result withoutService = bal(service, Map.of(), "persist", "add", "--datastore", "h2", "--module", "db",
                "--id", "batch");
        Assert.assertTrue(withoutService.output().contains(message), withoutService.output());
        Assert.assertEquals(read(service.resolve("Ballerina.toml")), serviceToml);
    }

    @DataProvider
    public Object[][] buildErrors() {
        String http = "options.dataservice.protocol = \"http\"";
        return new Object[][]{
                {"protocol_missing", "options.dataservice.basePath = \"/api\"", null, MODEL,
                        "'options.dataservice.protocol' is required. Supported values: http, graphql."},
                {"mcp", "options.dataservice.protocol = \"mcp\"", null, MODEL,
                        "the protocol 'mcp' is not supported yet. Supported values: http, graphql."},
                {"odata", "options.dataservice.protocol = \"odata\"", null, MODEL,
                        "the protocol 'odata' is not supported yet. Supported values: http, graphql."},
                {"soap", "options.dataservice.protocol = \"soap\"", null, MODEL,
                        "the protocol 'soap' is not supported yet. Supported values: http, graphql."},
                {"rest", "options.dataservice.protocol = \"rest\"", null, MODEL,
                        "invalid 'options.dataservice.protocol' 'rest'. Supported values: http, graphql."},
                {"graphql_no_read", "options.dataservice.protocol = \"graphql\"", null,
                        MODEL.replace("@dataservice:Expose\n",
                                        "@dataservice:Expose {operations: [dataservice:CREATE]}\n")
                                .replace("[dataservice:READ]", "[dataservice:CREATE]"),
                        "a GraphQL data service needs at least one entity that allows 'read'."},
                {"base_path_slash", http + "\noptions.dataservice.basePath = \"api\"", null, MODEL,
                        "invalid 'options.dataservice.basePath' 'api': the base path must start with '/'."},
                {"base_path_segment", http + "\noptions.dataservice.basePath = \"/api//v1\"", null, MODEL,
                        "invalid 'options.dataservice.basePath' '/api//v1': each path segment must be non-empty " +
                                "and contain only letters, digits, '_', '-' and '.'."},
                {"target_module", http + "\ntargetModule = \"ds_error_target_module.db\"", null, MODEL,
                        "a data service is generated only into the default module 'ds_error_target_module'. " +
                                "Remove 'targetModule' or set it to 'ds_error_target_module'."},
                {"init_params", http + "\noptions.withInitParams = true", null, MODEL,
                        "'options.withInitParams' cannot be used with a data service. Remove it or set it to " +
                                "false."},
                {"named_model", http, "persist/hr/model.bal", MODEL,
                        "a data service is not supported for a named persist model. Use 'persist/model.bal' or " +
                                "remove 'options.dataservice'."},
                {"no_entity", http, null, PLAIN_MODEL.replace("import ballerina/persist as _;",
                        "import ballerina/dataservice as _;\nimport ballerina/persist as _;"),
                        "the data service exposes no entity. Add the @dataservice:Expose annotation to the " +
                                "entities to expose: Employee, Department."},
                {"unsupported", http, null, """
                        import ballerina/dataservice;
                        import ballerina/persist as _;

                        @dataservice:Expose
                        type Gadget record {|
                            readonly int id;
                            //Unsupported[GEOMETRY] location;
                        |};

                        type Widget record {|
                            readonly int id;
                        |};
                        """, "the entity 'Gadget' has an unsupported data type and cannot be exposed. Remove its " +
                        "@dataservice:Expose annotation."},
                {"placement", http, null, MODEL + "\n@dataservice:Expose\nenum Status {\n    ACTIVE\n}\n",
                        "the @dataservice:Expose annotation is allowed only on a record type in the persist model."},
                {"duplicate", http, null, MODEL.replace("operations: [dataservice:READ]",
                        "operations: [dataservice:READ, \"read\"]"),
                        "duplicate operation '\"read\"' in the @dataservice:Expose annotation of the entity " +
                                "'Assignment'. Remove the duplicate."},
                {"empty_operations", http, null, MODEL.replace("operations: [dataservice:READ]", "operations: []"),
                        "invalid usage of list constructor"},
                {"unknown_operation", http, null, MODEL.replace("operations: [dataservice:READ]",
                        "operations: [\"write\"]"), "incompatible types"},
        };
    }

    // Ballerina reports a schema error and skips the tool, but does not fail the build.
    @Test(description = "The options schema rejects a key that options.dataservice does not define")
    public void testUnknownOptionKey() throws IOException, InterruptedException {
        Path project = project("ds_unknown_key", entry("h2", "options.dataservice.protocol = \"http\"\n" +
                "options.dataservice.port = 8080"), MODEL);
        Result result = build(project);
        Assert.assertTrue(result.output().contains("key 'port' not supported in schema 'dataservice'"),
                result.output());
        Assert.assertFalse(Files.exists(project.resolve("generated").resolve(SERVICE)), result.output());
    }

    // bal persist add

    @Test(description = "add --dataservice writes the protocol as a table after the new entry")
    public void testAdd() throws IOException, InterruptedException {
        Path project = emptyProject("ds_add");
        Result result = bal(project, Map.of(), "persist", "add", "--datastore", "h2", "--dataservice", "http");
        assertSucceeded(result);
        String toml = read(project.resolve("Ballerina.toml"));
        Assert.assertTrue(toml.contains("options.datastore = \"h2\""), toml);
        Assert.assertTrue(toml.contains("filePath = \"persist/model.bal\"\n\n[tool.persist.options.dataservice]\n" +
                "protocol = \"http\"\n"), toml);
        Assert.assertFalse(toml.contains("\noptions.dataservice"), toml);
        Assert.assertFalse(toml.contains("basePath"), toml);
        Assert.assertTrue(result.output().contains("2. Add the @dataservice:Expose annotation to each entity to " +
                "expose.\n3. Execute `bal build` to generate the persist client and the HTTP data service during " +
                "package build."), result.output());
    }

    @Test(description = "add outside a package names the missing Ballerina.toml once")
    public void testAddOutsidePackage() throws IOException, InterruptedException {
        Path directory = SOURCES.resolve("ds_add_no_package");
        deleteDirectory(directory);
        Files.createDirectories(directory);
        Result result = bal(directory, Map.of(), "persist", "add", "--dataservice", "http");
        String error = "ERROR: invalid Ballerina package directory: " + directory +
                ", cannot find 'Ballerina.toml' file.";
        Assert.assertEquals(result.output().split(Pattern.quote(error), -1).length - 1, 1, result.output());
    }

    @Test(description = "pull outside a package names the missing Ballerina.toml with one ERROR prefix")
    public void testPullOutsidePackage() throws IOException, InterruptedException {
        Path directory = SOURCES.resolve("ds_pull_no_package");
        deleteDirectory(directory);
        Files.createDirectories(directory);
        Result result = bal(directory, Map.of(), "persist", "pull", "--dataservice", "http", "--host", "localhost",
                "--port", "3307", "--user", "root", "--database", "persist");
        Assert.assertTrue(result.output().contains("ERROR: invalid Ballerina package directory"), result.output());
        Assert.assertFalse(result.output().contains("ERROR: ERROR:"), result.output());
    }

    @Test(description = "An empty model is reported as a model without entities")
    public void testEmptyModel() throws IOException, InterruptedException {
        Path project = project("ds_empty_model", entry("h2", "options.dataservice.protocol = \"http\""),
                "import ballerina/persist as _;\n");
        Result result = build(project);
        Assert.assertTrue(result.output().contains("the model definition file(model.bal) does not contain any " +
                "entity definition."), result.output());
        Assert.assertFalse(result.output().contains("unsupported data type"), result.output());
    }

    @Test(dataProvider = "addErrors", description = "add rejects --dataservice with the options it cannot combine")
    public void testAddError(String name, List<String> args, String message)
            throws IOException, InterruptedException {
        Path project = emptyProject("ds_add_" + name);
        String toml = read(project.resolve("Ballerina.toml"));
        List<String> command = new ArrayList<>(List.of("persist", "add"));
        command.addAll(args);
        Result result = bal(project, Map.of(), command.toArray(String[]::new));
        Assert.assertTrue(result.output().contains("ERROR: " + message), result.output());
        Assert.assertEquals(read(project.resolve("Ballerina.toml")), toml);
        Assert.assertFalse(Files.exists(project.resolve("persist")));
    }

    @DataProvider
    public Object[][] addErrors() {
        return new Object[][]{
                {"module", List.of("--datastore", "h2", "--dataservice", "http", "--module", "db"),
                        "'--module' cannot be used with '--dataservice'. Remove '--module'."},
                {"model", List.of("--datastore", "h2", "--dataservice", "http", "--model", "hr"),
                        "'--model' cannot be used with '--dataservice'. Remove '--model'."},
                {"init_params", List.of("--datastore", "h2", "--dataservice", "http", "--with-init-params"),
                        "'--with-init-params' cannot be used with '--dataservice'. Remove '--with-init-params'."},
                {"mcp", List.of("--dataservice", "mcp"),
                        "the protocol 'mcp' is not supported yet. Supported values: http, graphql."},
                {"rest", List.of("--dataservice", "rest"),
                        "invalid '--dataservice' value 'rest'. Supported values: http, graphql."},
                {"default_datastore", List.of("--dataservice", "http"), sqlOnly("inmemory")},
                {"redis", List.of("--datastore", "redis", "--dataservice", "http"), sqlOnly("redis")},
        };
    }

    // bal persist generate

    @Test(description = "generate --dataservice writes the service into the package root for the user to own")
    public void testGenerate() throws IOException, InterruptedException {
        Path project = emptyProject("ds_generate");
        writeModel(project, MODEL);
        Result result = bal(project, Map.of(), "persist", "generate", "--datastore", "h2", "--dataservice",
                "http");
        assertSucceeded(result);
        Path service = project.resolve(SERVICE);
        String generated = read(service);
        Assert.assertTrue(generated.startsWith("// AUTO-GENERATED FILE.\n"), generated);
        Assert.assertFalse(generated.contains("DO NOT MODIFY") || generated.contains("should not be modified"));
        Assert.assertTrue(read(project.resolve(CONFIG)).startsWith("// AUTO-GENERATED FILE.\n"));
        Assert.assertTrue(read(project.resolve(TYPES)).startsWith("// AUTO-GENERATED FILE.\n"));
        assertSucceeded(build(project));

        Files.writeString(service, generated + "\n// edited by the user\n");
        assertSucceeded(bal(project, Map.of(), "persist", "generate", "--datastore", "h2", "--dataservice",
                "http"));
        Assert.assertEquals(read(service), generated);
    }

    @Test(description = "generate without --dataservice on an annotated model says what the option would do")
    public void testGenerateWithoutOption() throws IOException, InterruptedException {
        Path project = emptyProject("ds_generate_info");
        writeModel(project, MODEL);
        Result result = bal(project, Map.of(), "persist", "generate", "--datastore", "h2");
        assertSucceeded(result);
        Assert.assertTrue(result.output().contains("the model has @dataservice:Expose annotations. Use the " +
                "'--dataservice' option to also generate a data service."), result.output());
        Assert.assertFalse(Files.exists(project.resolve(SERVICE)));
    }

    @Test(dataProvider = "generateErrors", description = "generate --dataservice errors leave the package unchanged")
    public void testGenerateError(String name, String model, List<String> args, String message)
            throws IOException, InterruptedException {
        Path project = emptyProject("ds_generate_" + name);
        writeModel(project, model);
        String toml = read(project.resolve("Ballerina.toml"));
        List<String> command = new ArrayList<>(List.of("persist", "generate"));
        if (!args.contains("--datastore")) {
            command.addAll(List.of("--datastore", "h2"));
        }
        command.addAll(args);
        Result result = bal(project, Map.of(), command.toArray(String[]::new));
        Assert.assertTrue(result.output().contains("ERROR: " + message), result.output());
        Assert.assertEquals(read(project.resolve("Ballerina.toml")), toml);
        Assert.assertFalse(Files.exists(project.resolve(SERVICE)));
        Assert.assertFalse(Files.exists(project.resolve("persist_client.bal")));
    }

    @DataProvider
    public Object[][] generateErrors() {
        return new Object[][]{
                {"module", MODEL, List.of("--dataservice", "http", "--module", "db"),
                        "'--module' cannot be used with '--dataservice'. Remove '--module'."},
                {"model", MODEL, List.of("--dataservice", "http", "--model", "hr"),
                        "'--model' cannot be used with '--dataservice'. Remove '--model'."},
                {"init_params", MODEL, List.of("--dataservice", "http", "--with-init-params"),
                        "'--with-init-params' cannot be used with '--dataservice'. Remove '--with-init-params'."},
                {"mcp", MODEL, List.of("--dataservice", "mcp"),
                        "the protocol 'mcp' is not supported yet. Supported values: http, graphql."},
                {"inmemory", MODEL, List.of("--dataservice", "http", "--datastore", "inmemory"),
                        sqlOnly("inmemory")},
                {"no_entity", PLAIN_MODEL.replace("import ballerina/persist as _;",
                        "import ballerina/dataservice as _;\nimport ballerina/persist as _;"),
                        List.of("--dataservice", "http"), "the data service exposes no entity. Add the " +
                        "@dataservice:Expose annotation to the entities to expose: Employee, Department."},
        };
    }

    // bal persist pull: the errors that are reported before the database is reached

    @Test(dataProvider = "pullErrors", description = "pull rejects data service options before introspecting")
    public void testPullError(String name, String entryOptions, List<String> args, String message)
            throws IOException, InterruptedException {
        assertPullFails(name, entryOptions == null ? null : entry("mysql", entryOptions), args, message);
    }

    @Test(dataProvider = "pullEntryErrors", description = "pull checks the entry of the default model, wherever its " +
            "filePath points")
    public void testPullEntryError(String name, String entry, String message)
            throws IOException, InterruptedException {
        assertPullFails(name, entry, List.of("--dataservice", "http"), message);
    }

    @Test(description = "pull without --dataservice checks every entry of the default model for a data service")
    public void testPullSharedModelEntries() throws IOException, InterruptedException {
        String entries = entry("mysql", "") + "\n[[tool.persist]]\nid = \"api\"\nfilePath = \"persist/model.bal\"\n" +
                "options.datastore = \"mysql\"\noptions.dataservice.protocol = \"http\"\n";
        assertPullFails("shared_entries", entries, List.of(), "the persist model persist/model.bal has more than one " +
                "[[tool.persist]] entry, and a data service needs one.");
    }

    @DataProvider
    public Object[][] pullEntryErrors() {
        return new Object[][]{
                {"inmemory", entry("inmemory", ""), sqlOnly("inmemory")},
                {"relative_path", "[[tool.persist]]\nid = \"generate-db-client\"\n" +
                        "filePath = \"./persist/model.bal\"\noptions.datastore = \"mysql\"\n" +
                        "options.withInitParams = true\n",
                        "'options.withInitParams' cannot be used with a data service."},
        };
    }

    private static void assertPullFails(String name, String entry, List<String> args, String message)
            throws IOException, InterruptedException {
        Path project = emptyProject("ds_pull_" + name);
        if (entry != null) {
            writeToml(project, entry);
        }
        String toml = read(project.resolve("Ballerina.toml"));
        List<String> command = new ArrayList<>(List.of("persist", "pull", "--datastore", "mysql", "--host",
                "localhost", "--port", "3307", "--user", "root", "--database", "persist"));
        command.addAll(args);
        Result result = bal(project, Map.of(), command.toArray(String[]::new));
        Assert.assertTrue(result.output().contains("ERROR: " + message), result.output());
        Assert.assertFalse(result.output().contains("password"), result.output());
        Assert.assertEquals(read(project.resolve("Ballerina.toml")), toml);
        Assert.assertFalse(Files.exists(project.resolve("persist").resolve("model.bal")));
    }

    @DataProvider
    public Object[][] pullErrors() {
        return new Object[][]{
                {"expose_without_dataservice", null, List.of("--expose-tables", "employees"),
                        "the '--expose-tables' option requires the '--dataservice' option."},
                {"soap", null, List.of("--dataservice", "soap"),
                        "the protocol 'soap' is not supported yet. Supported values: http, graphql."},
                {"named_model", null, List.of("--dataservice", "http", "--model", "hr"),
                        "'--model' cannot be used with '--dataservice'. Remove '--model'."},
                {"target_module", "targetModule = \"ds_pull_target_module.db\"", List.of("--dataservice", "http"),
                        "a data service is generated only into the default module 'ds_pull_target_module'."},
                {"init_params", "options.withInitParams = true", List.of("--dataservice", "http"),
                        "'options.withInitParams' cannot be used with a data service."},
                {"expose_entry_without_dataservice", "", List.of("--expose-tables", "employees"),
                        "the '--expose-tables' option requires the '--dataservice' option."},
                {"entry_protocol", "options.dataservice.protocol = \"odata\"", List.of(),
                        "the protocol 'odata' is not supported yet. Supported values: http, graphql."},
                {"entry_base_path", "options.dataservice.protocol = \"http\"\noptions.dataservice.basePath = \"api\"",
                        List.of(), "invalid 'options.dataservice.basePath' 'api': the base path must start with '/'."},
                {"existing_group", "options.dataservice.protocol = \"http\"", List.of("--dataservice", "http"),
                        "the [[tool.persist]] entry of persist/model.bal already has an 'options.dataservice' group. " +
                                "Remove it from Ballerina.toml and run the command again"},
                {"existing_base_path", "options.dataservice.basePath = \"/hr\"", List.of("--dataservice", "http"),
                        "the [[tool.persist]] entry of persist/model.bal already has an 'options.dataservice' group."},
                {"entry_expose_tables", "options.dataservice.protocol = \"http\"\n" +
                        "targetModule = \"ds_pull_entry_expose_tables.db\"", List.of("--expose-tables", "employees"),
                        "a data service is generated only into the default module 'ds_pull_entry_expose_tables'."},
        };
    }

    private static String sqlOnly(String datastore) {
        return "the datastore '" + datastore + "' does not support a data service. Use mysql, mssql, postgresql " +
                "or h2.";
    }

    private static Result build(Path project) throws IOException, InterruptedException {
        return bal(project, Map.of(), "build", "--offline");
    }

    // The persist tool under test is registered only in the test distribution, so builds run offline.
    private static Result bal(Path directory, Map<String, String> environment, String... args)
            throws IOException, InterruptedException {
        List<String> command = new ArrayList<>();
        command.add(DISTRIBUTION.resolve("bin").resolve(System.getProperty("os.name").startsWith("Windows") ?
                "bal.bat" : "bal").toString());
        command.addAll(List.of(args));
        ProcessBuilder builder = new ProcessBuilder(command).directory(directory.toFile()).redirectErrorStream(true);
        builder.environment().putAll(environment);
        Process process = builder.start();
        process.getOutputStream().close();
        String output;
        try (InputStream stream = process.getInputStream()) {
            output = new String(stream.readAllBytes(), StandardCharsets.UTF_8).replace("\r\n", "\n");
        }
        return new Result(process.waitFor(), output);
    }

    // A configuration that does not fail would start the service, so the run is stopped after a timeout.
    private static void assertStartupFails(Path project, String config, String message)
            throws IOException, InterruptedException {
        Path configFile = project.resolve("startup.toml");
        Files.writeString(configFile, config);
        Path log = project.resolve("startup.log");
        String bal = DISTRIBUTION.resolve("bin").resolve(System.getProperty("os.name").startsWith("Windows") ?
                "bal.bat" : "bal").toString();
        String jar = project.resolve("target").resolve("bin").resolve(project.getFileName() + ".jar").toString();
        ProcessBuilder builder = new ProcessBuilder(bal, "run", jar).directory(project.toFile())
                .redirectErrorStream(true).redirectOutput(log.toFile());
        builder.environment().put("BAL_CONFIG_FILES", configFile.toString());
        Process process = builder.start();
        boolean exited = process.waitFor(120, TimeUnit.SECONDS);
        if (!exited) {
            process.destroyForcibly().waitFor();
        }
        String output = read(log);
        Assert.assertTrue(exited, "the program did not stop: " + output);
        Assert.assertNotEquals(process.exitValue(), 0, output);
        Assert.assertTrue(output.contains(message), output);
    }

    private static Path emptyProject(String name) throws IOException {
        Path project = SOURCES.resolve(name);
        deleteDirectory(project);
        Files.createDirectories(project);
        writeToml(project, "");
        Files.writeString(project.resolve("main.bal"), "public function main() {\n}\n");
        return project;
    }

    private static Path project(String name, String toolEntry, String model) throws IOException {
        Path project = emptyProject(name);
        writeToml(project, toolEntry);
        writeModel(project, model);
        return project;
    }

    private static void writeModel(Path project, String model) throws IOException {
        Files.createDirectories(project.resolve("persist"));
        Files.writeString(project.resolve("persist").resolve("model.bal"), model);
    }

    private static String read(Path file) throws IOException {
        // The tool writes the platform's line separator, and the expectations use \n.
        return Files.readString(file).replace("\r\n", "\n");
    }

    private static void writeToml(Path project, String toolEntry) throws IOException {
        Path name = project.getFileName();
        Files.writeString(project.resolve("Ballerina.toml"), """
                [package]
                org = "dataservice_test"
                name = "{name}"
                version = "0.1.0"
                distribution = "2201.14.0"
                {tool}""".replace("{name}", String.valueOf(name))
                .replace("{tool}", toolEntry.isEmpty() ? "" : System.lineSeparator() + toolEntry));
    }

    private static String entry(String datastore, String options) {
        return "[[tool.persist]]\nid = \"generate-db-client\"\nfilePath = \"persist/model.bal\"\n" +
                "options.datastore = \"" + datastore + "\"\n" + (options.isEmpty() ? "" : options + "\n");
    }

    private static void assertSucceeded(Result result) {
        Assert.assertEquals(result.exitCode(), 0, result.output());
        Assert.assertFalse(result.output().contains("ERROR"), result.output());
    }

    private static void assertTestsPassed(Result result, int count) {
        Assert.assertEquals(result.exitCode(), 0, result.output());
        Assert.assertTrue(result.output().contains(count + " passing"), result.output());
        Assert.assertTrue(result.output().contains("0 failing"), result.output());
    }

    private static void deleteDirectory(Path directory) throws IOException {
        if (!Files.exists(directory)) {
            return;
        }
        try (Stream<Path> paths = Files.walk(directory)) {
            for (Path path : paths.sorted(Comparator.reverseOrder()).toList()) {
                Files.delete(path);
            }
        }
    }
}
