Ballerina Persist Tools
===================

[![Build](https://github.com/ballerina-platform/persist-tools/actions/workflows/build-timestamped-master.yml/badge.svg)](https://github.com/ballerina-platform/persist-tools/actions/workflows/build-timestamped-master.yml)
[![codecov](https://codecov.io/gh/ballerina-platform/persist-tools/branch/main/graph/badge.svg)](https://codecov.io/gh/ballerina-platform/persist-tools)
[![GitHub Last Commit](https://img.shields.io/github/last-commit/ballerina-platform/persist-tools.svg)](https://github.com/ballerina-platform/persist-tools/commits/main)

## Overview

The bal persist feature allows you to store data in different data stores and retrieve them when needed. A data store can be a database or an in-memory cache. The bal persist feature currently supports in-memory tables, SQL databases, Google Sheets, and Redis as data stores. As you can use the same syntax to access data in all these data stores, you do not need to learn different syntaxes to access data in different data stores.

The bal persist CLI tool is used to initialize the project with the bal persist command and generate the required files.

There are two ways that you can use the bal persist feature.

1. Integrate the client code generation with the package build.
2. One-time generation of the client code against the data model.

The tool can also expose the tables of a database as a REST (HTTP) or GraphQL API, with no hand-written service: see [Expose a database as a REST or GraphQL API](#expose-a-database-as-a-rest-or-graphql-api).

## Expose a database as a REST or GraphQL API

A data service is a generated CRUD API over the tables of a SQL database: list, get, create, update and delete, with filters, sorting, paging, relations and auth scopes. The `--dataservice` option takes `http` or `graphql`.

From an existing database, introspect it and enable the data service in one step. Every pulled table that a data service can serve is exposed, or only those named in `--expose-tables=<table1>,<table2>`. Without `--expose-tables`, a table that a data service cannot serve, such as one with an unsupported column type, stays in the model but is not exposed, and `pull` names it in a warning. With `--expose-tables`, naming such a table, or a table that is not pulled, is an error, and nothing is written:

```
$ bal persist pull --datastore mysql --host localhost --port 3306 --user root --database db --dataservice http
$ bal build
```

`bal build` generates the persist client and the data service, and creates `Config.toml` with the database connection values. Fill them in, then run the service. It has no authentication unless `auth` is enabled, as described below, so any caller that reaches it can use the exposed operations:

```
$ bal run
$ curl localhost:9090/api/employees
```

From a new model, add the persist entry with a data service for the `mysql`, `mssql`, `postgresql` or `h2` datastore, import `ballerina/dataservice` in `persist/model.bal`, annotate each entity to expose with `@dataservice:Expose`, and build:

```
$ bal persist add --datastore mysql --dataservice http
$ bal build
```

### When to use

Use a data service when the API is the tables as they are: create, read, update and delete, with filters, sorting, paging, relations and auth scopes. For custom business logic, a response shaped differently from the tables, or an operation that spans entities, write an `http` or `graphql` service that calls the generated persist client instead, as `ballerinax/persist.sql` shows. A service of the same protocol in the same package can attach to the generated `dataserviceListener` under another base path, so both are served on one port.

### What the data service commands write

- **`persist/model.bal`:** `bal persist pull --dataservice` names each entity after its table in the singular, such as `Order` for the `orders` table, which the service serves as `orders`. It writes `@dataservice:Expose` on each exposed entity, which allows create, read, update and delete. To restrict an entity, edit the annotation, such as `@dataservice:Expose {operations: [dataservice:READ]}` for read-only.
- **`Ballerina.toml`:** `pull` and `add` write the `[tool.persist.options.dataservice]` table with `protocol`. It also takes `basePath`, `/api` or `/graphql` by default, `auth` and `introspection`. When the table is already there, `pull --dataservice` fails: to pull the model again, run `pull` without `--dataservice`, which exposes the tables for the protocol of the table, and to change the protocol, edit the table.
- **`generated/`:** `bal build` generates the persist client and the service, `dataservice.bal`, `dataservice_types.bal` and `dataservice_config.bal`. They are rewritten by the build and must not be edited. The generated code imports the database driver, so none is added by hand.
- **`Config.toml`:** `bal build` adds the `[<packageName>]` table, named after the default module that holds the client, with `host`, `port`, `user`, `password` and `database` for `mysql`, `mssql` and `postgresql`. A table that is already there is left as it is, so a key it lacks must be added by hand. The password is never taken from the command line: `pull` prompts for it, and it is set here for the service.

`bal persist generate --dataservice` generates the same client and service once, outside the build: the service files are written into the package root, are the user's code to edit, and are replaced if the command runs again.

For the paths, methods and query parameters of the generated service, see `ballerina/dataservice.http`, and for the generated schema, `ballerina/dataservice.graphql`.

To require credentials, set `auth = true` in the `[tool.persist.options.dataservice]` table of `Ballerina.toml`. For the annotations, the auth providers and the other runtime settings, such as the port and CORS, see `ballerina/dataservice`, `ballerina/dataservice.http` and `ballerina/dataservice.graphql`. The [specification](https://github.com/ballerina-platform/persist-tools/blob/main/docs/spec/spec.md#9-data-service-generation) describes the generation in full.

## Integrate the client code generation with the package build

The Ballerina project should be initialized with `bal persist` before generating the derived types, clients, and script files. This can be done using the `add` command. You can specify the preferred data store and the module, which you need to generate files. If you do not specify the data store and the module, the default values will be used.

```
$ bal persist add --datastore mysql --module store --test-datastore h2
```

|  Command option  |                                                                                          Description                                                                                           | Mandatory  |  Default value  |
|:----------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:----------:|:---------------:|
|   --datastore    |              Used to indicate the preferred database client. Currently, `inmemory`, `mysql`, `mssql`, `postgresql`, `h2`, `googlesheets`, and  `redis` are supported.                          |     No     |   `inmemory`    |
|     --module     |                                               Used to indicate the persist-enabled module in which the files are generated.                                                                    |     No     | `<root_module>` |
| --test-datastore |              Used to indicate the preferred data store for the test cases. It can be either `inmemory` for non-SQL or `h2` for SQL, as these are the supported datastore.                      |     No     |       No        |
|     --model      | Used to indicate the name of the model. If specified, creates a subdirectory model at `persist/<model-name>/model.bal`. If not specified, creates a root-level model at `persist/model.bal`.   |     No     |       No        |
| --dataservice | Used to enable a data service of the given protocol, `http` or `graphql`, which `bal build` generates with the client. It cannot be combined with `--module` or `--model`. See [Expose a database as a REST or GraphQL API](#expose-a-database-as-a-rest-or-graphql-api). | No | None |

The command initializes the `bal persist` feature in the project. This command will do the following,

1. Create the `persist` directory in the project root directory.
   By default, the `persist` directory contains a root-level model definition file (`model.bal`). If the `--model` option is specified, it creates a subdirectory `persist/<model-name>/` with a `model.bal` file inside.

2. Create a model definition file in the `persist` directory.
   This file is used to model the data, which need to be persisted in the project. Entities defined in this file should be based on the [`persist model` specification](https://ballerina.io/learn/persist-model).

3. Update the `Ballerina.toml` file with the `persist` module configurations.
   It will update the `Ballerina.toml` file with `persist` configurations as follows.
    ```ballerina
   [[tool.persist]]
   id = "generate-db-client"
   targetModule = "<package_name>.store"
   options.datastore = "mysql"
   options.testDatastore = "h2"
   filePath = "persist/model.bal"
   ```

The directory structure will be,
```
rainier
   ├── persist
            └── model.bal
   ├── Ballerina.toml
   └── main.bal
```

For a multi-model project using `--model users`, the directory structure will be,
```text
rainier
   ├── persist
            └── users
                     └── model.bal
   ├── Ballerina.toml
   └── main.bal
```

Behaviour of the `add` command,
- You should invoke the command from within a Ballerina project.
- You can use the optional arguments to indicate the preferred module name and data store. Otherwise, the default values will be used.
- You can use `--model` to create a subdirectory model at `persist/<model-name>/model.bal`. Model names must be valid identifiers and cannot be reserved words like `migrations`.
- You can use test-datastore to indicate the preferred database client for testing. It can be either `inmemory` for non-SQL or `h2` for SQL, as these are the supported datastore. If specified it will update the Ballerina.toml file with the testDatastore option to generate the test client along with the main client at the build time.
- You can execute the command again for another model, with `--model` and `--module`. It fails when `Ballerina.toml` already has an entry with the same ID, which `--id` sets. To reinitialize a model, remove its entry from `Ballerina.toml`.

## One-time generation of the client code against the data model

### Initialize `bal persist` in the project

you can initialize the project with the following `init` command,

```
bal persist init [--model <model-name>]
```

| Command option |                                                                                            Description                                                                                            | Mandatory | Default value |
|:--------------:|:-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:---------:|:-------------:|
|    --model     | Used to indicate the name of the model. If specified, creates a subdirectory model at `persist/<model-name>/model.bal`. If not specified, creates a root-level model at `persist/model.bal`.      |     No    |      No       |

This command includes the following steps,

1. Create persist directory:
   Within this directory, a data model definition file should be created. This file will outline the necessary entities according to the [`persist` specification](https://github.com/ballerina-platform/module-ballerina-persist/blob/main/docs/spec/spec.md#2-data-model-definition)
2. Generate a model definition file within the persist directory:
   This action will create a file named `model.bal` with the requisite imports (`import ballerina/persist as _;`) if no files currently exist in the persist directory.
   - If `--model <model-name>` is specified, it creates the directory `persist/<model-name>/` and generates `model.bal` inside it.
   - If `--model` is not specified, it generates `persist/model.bal` (default behavior).

### Generate the derived types, client, and script files

You can use the `bal persist generate` command to generate the derived types, client, and script files.

```
bal persist generate --datastore mysql --module store --test-datastore h2
```

|  Command option  |                                                                                          Description                                                                                           | Mandatory | Default Value  |
|:----------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:---------:|:--------------:|
|   --datastore    |              Used to indicate the preferred database client. Currently, `inmemory`, `mysql`, `mssql`, `postgresql`, `h2`, `googlesheets`, and  `redis` are supported.                          |    Yes    |                |
|     --module     |                                               Used to indicate the persist-enabled module in which the files are generated.                                                                    |    No     | `<package_name>` |
| --test-datastore |              Used to indicate the preferred data store for the test cases. It can be either `inmemory` for non-SQL or `h2` for SQL, as these are the supported datastore.                      |    No     |       No       |
|     --model      | Used to indicate the name of the model. If specified, uses the subdirectory model at `persist/<model-name>/model.bal`. If not specified, uses the root-level model at `persist/model.bal`.     |    No     |       No       |
| --dataservice | Used to also generate a data service of the given protocol, `http` or `graphql`, once into the package root. It cannot be combined with `--module` or `--model`. See [Expose a database as a REST or GraphQL API](#expose-a-database-as-a-rest-or-graphql-api). | No | None |

If the module name is provided, it will generate the files under a new subdirectory with the module name like below. Otherwise, it will generate the files under the `root` directory.

```
rainier
   ├── modules
        └── store
              ├── persist_client.bal
              ├── persist_db_config.bal
              ├── persist_types.bal
              ├── persist_test_client.bal (This file will be generated if the test-datastore is provided)
              ├── persist_test_init.bal (This file will be generated if h2 is provided as the test-datastore)
              └── script.sql
   ├── persist
        └── model.bal
   ├── Ballerina.toml
   ├── Config.toml
   └── main.bal
```

Behaviour of the `generate` command,
- User should invoke the command within a Ballerina project
- The model definition file should contain the `persist` module import (`import ballerina/persist as _;`)
- The model definition file should contain at least one entity
- If the user invokes the command twice, it will fail if the client's native dependency exists in the `Ballerina.toml` file and is different from the current version. The user should remove the persist native dependency from the `Ballerina.toml` configurations to generate the files again.

## Generate the data model by introspecting an existing database

The command below generates the data model for an existing database. The generated data model can be used to generate the client API for the existing database after verifying it.

```
$ bal persist pull --datastore mysql --host localhost --port 3306 --user root --database db

# To introspect only specific tables
$ bal persist pull --datastore mysql --host localhost --port 3306 --user root --database db --tables=employees,departments

# To use interactive mode to select tables
$ bal persist pull --datastore mysql --host localhost --port 3306 --user root --database db --tables

# To also expose the tables as an HTTP data service (use `graphql` for a GraphQL data service)
$ bal persist pull --datastore postgresql --host localhost --port 5432 --user postgres --database db --dataservice http

# To expose only specific tables
$ bal persist pull --datastore mssql --host localhost --port 1433 --user sa --database db --dataservice graphql --expose-tables=employees,departments
```

| Command option |                                                                                          Description                                                                                           | Mandatory | Default Value |
|:--------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:---------:|:-------------:|
|  --datastore   |                              Used to indicate the preferred data store. Currently, `mysql`, `mssql`, and `postgresql` are supported.                                                           |    No     |     mysql     |
|     --host     |                                                             Used to indicate the database host                                                                                                 |    Yes    |     None      |
|     --port     |                                                             Used to indicate the database port                                                                                                 |    No     | `3306` for `mysql`, `5432` for `postgresql`, `1433` for `mssql` |
|     --user     |                                                             Used to indicate the database user                                                                                                 |    Yes    |     None      |
|   --database   |                                                             Used to indicate the database name                                                                                                 |    Yes    |     None      |
|    --tables    |        Enables table selection. Accepts comma-separated table names. If no value is provided, triggers interactive mode. Tables referenced by foreign keys are auto-included.                  |    No     |  All tables   |
|    --model     | Used to indicate the name of the model. If specified, writes to `persist/<model-name>/model.bal`. If not specified, writes to the root-level model at `persist/model.bal`. It cannot be combined with `--dataservice`.                    |    No     |      No       |
| --dataservice | Exposes the pulled tables through a data service of the given protocol, `http` or `graphql`. It cannot be combined with `--model`. See [Expose a database as a REST or GraphQL API](#expose-a-database-as-a-rest-or-graphql-api). | No | None |
| --expose-tables | Exposes only the given tables, as comma-separated table names, out of the tables that `--tables` pulls. Requires `--dataservice`, unless the project already enables a data service. | No | All tables |

The file structure of the project after executing the command will be as follows.

```
rainier
   ├── persist
         └── model.bal
   ├── Ballerina.toml
   └── main.bal
```

This command introspects the schema of the database and creates a `model.bal` file with the entities and relations based on the schema of the database. The database configuration should be provided as command-line arguments.

The `persist` directory is created if it is not already present. If a `model.bal` file is already present in the `persist` directory, it will prompt the user to confirm overwriting the existing `model.bal` file.

Running the `pull` command will,
1. Create a `model.bal` file with the entities and relations based on the introspected schema of the database.
2. Not change the schema of the database in any way.

The behaviour of the `pull` command is as follows
- User should invoke the command within a Ballerina project.
- User should provide the relevant database configuration as command-line arguments.
- The database password is not provided as a command-line argument. The user will be prompted to enter the password.
- By default (without `--tables`), all tables in the database will be introspected. Use `--tables=table1,table2` to introspect specific tables, or `--tables` without a value to trigger interactive selection mode. Tables referenced by foreign keys are automatically included.
- You can use `--model` to write the generated model to a subdirectory at `persist/<model-name>/model.bal`.
- If the user invokes the command while a `model.bal` file exists in the `persist` directory (or specific model directory if `--model` is used), it will prompt the user to confirm overwriting the existing `model.bal` file.
- To pull again into a model that already has a data service, run the command without `--dataservice`. The tables are exposed for the protocol in `Ballerina.toml`, and with `--dataservice` the command fails. The command also fails when `Ballerina.toml` has more than one entry for `persist/model.bal` and one of them has a data service.
- Pulling again replaces the model, so the `@dataservice:Expose` annotations are written anew: an entity restricted in the annotation, such as to read-only, allows every operation again, and a table left out before is exposed unless `--expose-tables` names the tables. Restore the restrictions in `persist/model.bal` before the next build.
- If the user introspects a database with unsupported data types, it will inform the user by giving a warning and will comment out the relevant field with the tag `[Unsupported[DATA_TYPE]]`.
- The `pull` command creates the model and, with `--dataservice`, the entry of the model in `Ballerina.toml`. `bal build` generates the derived types and client API of a model that has an entry in `Ballerina.toml`, from `bal persist add` or from `pull --dataservice`. For a model without one, such as a model pulled with `--model` into a project whose entry is of the default model, the user must execute the `generate` command after the `pull` command.

## Generate migration scripts for the model definition changes [Experimental]

>**Info:** The support for migrations is currently an experimental feature, and its behavior may be subject to change in future releases. Also, the support for migrations is currently limited to the MySQL data store.

The command below generates the migration scripts for the model definition changes. This command is executed in the project root directory. This command will generate the migration scripts based on the changes in the model definition file. The generated migration scripts will be added to the `migrations` directory inside the `persist` directory (or `persist/<model-name>/migrations/` for subdirectory models).

```bash
bal persist migrate add_employee
```

| Command option |                                                                                            Description                                                                                           | Mandatory | Default Value |
|:--------------:|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:---------:|:-------------:|
|    --model     | Used to indicate the name of the model. If specified, works with `persist/<model-name>/model.bal` and stores migrations in `persist/<model-name>/migrations/`. If not specified, uses the root-level model. |    No     |      No       |

The file structure of the project after executing the command will be as follows.

```text
rainier
   ├── persist
         └── model.bal
         └── migrations
               └── 20200820120000_add_employee
                  ├── model.bal
                  └── script.sql
   ├── Ballerina.toml
   ├── Config.toml
   └── main.bal
```

For a multi-model project using `--model users`, the migrations are stored under `persist/users/migrations/`:

```text
rainier
   ├── persist
         └── users
               └── model.bal
               └── migrations
                     └── 20200820120000_add_employee
                        ├── model.bal
                        └── script.sql
   ├── Ballerina.toml
   ├── Config.toml
   └── main.bal
```

This command will create a new directory for the migration with the timestamp and the label provided by the user. The directory will contain the model definition file and the script file. The script file will contain the SQL script to update the database schema. The model definition file will be the snapshot of the model definition file at the time of executing the command. The next time you execute the command, it will compare the model definition file with the latest snapshot file and generate the SQL script to update the database schema. Therefore, you should not modify the snapshot file.

The behaviour of the `migrate` command will be as follows.
- You should invoke the command within a Ballerina project.
- You should provide a valid label for the migration.
- You should have `bal persist` initiated in the project and the model definition file updated.
- You can use `--model` to work with a subdirectory model. Migrations will be stored in `persist/<model-name>/migrations/` for subdirectory models.
- You can execute the command multiple times. It will generate the migration scripts based on the changes in the model definition file.
- Once the migration is generated, you cannot change the data store type in the `Ballerina.toml` file. If you want to change the data store type, you need to remove the migration directory and reinitialize the project.

## Issues and projects

Issues and Projects tabs are disabled for this repository as this is part of the Ballerina Standard Library. To report bugs, request new features, start new discussions, view project boards, etc. please visit Ballerina Standard Library [parent repository](https://github.com/ballerina-platform/ballerina-standard-library).

This repository only contains the source code for the package.

## Build from the source

### Set up the prerequisites

1. Download and install Java SE Development Kit (JDK) version 25 (from one of the following locations).
    * [Oracle](https://www.oracle.com/java/technologies/downloads/)

    * [OpenJDK](https://adoptium.net/)

      > **Note:** Set the JAVA_HOME environment variable to the path name of the directory into which you installed JDK.
2. Export Github Personal access token with read package permissions as follows,

        export packageUser=<Username>
        export packagePAT=<Personal access token>

### Build the source

Execute the commands below to build from source.

1. To build the package:
    ```    
    ./gradlew clean build
    ```
2. To run the tests:
    ```
    ./gradlew clean test
    ```

3. To run a group of tests
    ```
    ./gradlew clean test -Pgroups=<test_group_names>
    ```

4. To build the without the tests:
    ```
    ./gradlew clean build -x test
    ```

5. To debug package implementation:
    ```
    ./gradlew clean build -Pdebug=<port>
    ```

6. To debug with Ballerina language:
    ```
    ./gradlew clean build -PbalJavaDebug=<port>
    ```

## Contributing to Ballerina

As an open source project, Ballerina welcomes contributions from the community. 

For more information, go to the [contribution guidelines](https://github.com/ballerina-platform/ballerina-lang/blob/master/CONTRIBUTING.md).

## Code of conduct

All contributors are encouraged to read the [Ballerina code of conduct](https://ballerina.io/code-of-conduct).

## Useful links

* Chat live with us via our [Discord server](https://discord.gg/ballerinalang).
* Post all technical questions on Stack Overflow with the [#ballerina](https://stackoverflow.com/questions/tagged/ballerina) tag.
