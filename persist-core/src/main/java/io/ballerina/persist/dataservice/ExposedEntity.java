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

package io.ballerina.persist.dataservice;

import io.ballerina.persist.inflector.Pluralizer;
import io.ballerina.persist.models.Entity;
import io.ballerina.persist.models.EntityField;
import io.ballerina.persist.models.Relation;
import io.ballerina.persist.nodegenerator.syntax.utils.BalSyntaxUtils;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

import static io.ballerina.persist.dataservice.DataServiceUtils.WORD_BOUNDARY;
import static io.ballerina.persist.dataservice.DataServiceUtils.isInternal;
import static io.ballerina.persist.dataservice.DataServiceUtils.unescape;

/**
 * An entity that the data service exposes, with the fields of its persist-generated types.
 */
public final class ExposedEntity {

    private final String name;
    private final String resourceName;
    private final EnumSet<Operation> operations;
    private final List<ServiceField> fields;
    private final List<ServiceField> insertFields;
    private final List<ServiceField> updateFields;
    private final List<String> doc;
    private final List<Column> columns;
    private final List<ExposedRelation> relations;
    private final Map<Operation, List<String>> scopes;
    private final Map<String, List<String>> constraints;
    private final Map<String, String> foreignKeys;
    private final List<String> keyOrder;
    private final String targetType;
    private final String table;
    private final String schema;

    private ExposedEntity(String name, String resourceName, EnumSet<Operation> operations,
                          List<ServiceField> fields, List<ServiceField> insertFields,
                          List<ServiceField> updateFields, List<String> doc, List<Column> columns,
                          List<ExposedRelation> relations, Map<Operation, List<String>> scopes,
                          Map<String, List<String>> constraints, Map<String, String> foreignKeys,
                          List<String> keyOrder, String targetType, String table, String schema) {
        this.name = name;
        this.resourceName = resourceName;
        this.operations = EnumSet.copyOf(operations);
        this.fields = fields;
        this.insertFields = insertFields;
        this.updateFields = updateFields;
        this.doc = doc;
        this.columns = columns;
        this.relations = relations;
        this.scopes = scopes;
        this.constraints = constraints;
        this.foreignKeys = foreignKeys;
        this.keyOrder = keyOrder;
        this.targetType = targetType;
        this.table = table;
        this.schema = schema;
    }

    /**
     * Builds the exposed entity from a persist entity, deriving the fields as persist does for its types.
     *
     * @param entity     the persist entity
     * @param operations the actions the entity allows
     * @param doc        the lines of the entity's doc comment in the model, without the parameter lines
     * @param rules      the rule of each field that has one, as `FieldRules` resolves them
     * @return the exposed entity
     */
    public static ExposedEntity of(Entity entity, EnumSet<Operation> operations, List<String> doc,
                                   Map<String, FieldRules.Applied> rules) {
        List<ServiceField> fields = new ArrayList<>();
        List<ServiceField> insertFields = new ArrayList<>();
        List<ServiceField> updateFields = new ArrayList<>();
        List<Column> columns = new ArrayList<>();
        Map<String, List<String>> constraints = new LinkedHashMap<>();
        Map<String, String> foreignKeys = new LinkedHashMap<>();
        for (EntityField field : entity.getFields()) {
            boolean isKey = entity.getKeys().stream().anyMatch(key -> key == field);
            if (field.getRelation() != null) {
                if (field.getRelation().isOwner()) {
                    for (Relation.Key key : field.getRelation().getKeyColumns()) {
                        FieldRules.Applied rule = rules.get(key.getField());
                        foreignKeys.put(key.getField(), field.getRelation().getAssocEntity().getEntityName());
                        field.getRelation().getAssocEntity().getFields().stream()
                                .filter(target -> target.getFieldName().equals(key.getReference())).findFirst()
                                .ifPresent(target -> constraints.put(key.getField(), constraintsOf(target)));
                        // Persist drops a declared foreign key field from the entity's fields, but keeps it in
                        // its keys when the field is also a key.
                        boolean keyField = entity.getKeys().stream()
                                .anyMatch(entityKey -> entityKey.getFieldName().equals(key.getField()));
                        fields.add(new ServiceField(key.getField(), key.getType(), false, false, keyField)
                                .withRule(rule));
                        if (!keyField) {
                            insertFields.add(new ServiceField(key.getField(), key.getType(), false, false, false)
                                    .withRule(rule));
                            updateFields.add(new ServiceField(key.getField(), key.getType(), false, true, false)
                                    .withRule(rule));
                        }
                        if (!isInternal(rule)) {
                            columns.add(new Column(unescape(key.getField()), unescape(key.getColumnName()),
                                    Column.typeOf(key.getType(), false), false, keyField, false));
                        }
                    }
                }
                continue;
            }
            String type = field.getFieldType() + (field.isArrayType() ? "[]" : "");
            FieldRules.Applied rule = rules.get(field.getFieldName());
            constraints.put(field.getFieldName(), constraintsOf(field));
            fields.add(new ServiceField(field.getFieldName(), type, !isKey && field.isOptionalType(),
                    field.isOptionalField(), isKey).withRule(rule).withDoc(field.getDocumentation()));
            if (!isInternal(rule)) {
                columns.add(new Column(unescape(field.getFieldName()), unescape(field.getFieldColumnName()),
                        Column.typeOf(type, field.getEnum() != null), !isKey && field.isOptionalType(), isKey,
                        field.isDbGenerated()));
            }
            if (!isKey) {
                insertFields.add(new ServiceField(field.getFieldName(), type, field.isOptionalType(),
                        field.isOptionalField(), false).withRule(rule).withDoc(field.getDocumentation()));
                updateFields.add(new ServiceField(field.getFieldName(), type, field.isOptionalType(), true, false)
                        .withRule(rule).withDoc(field.getDocumentation()));
            }
        }
        List<String> keyOrder = entity.getKeys().stream().map(EntityField::getFieldName).toList();
        boolean generated = entity.getFields().stream().anyMatch(EntityField::isDbGenerated);
        boolean related = entity.getFields().stream().anyMatch(field -> field.getRelation() != null);
        return new ExposedEntity(entity.getEntityName(), entity.getClientResourceName(), operations,
                List.copyOf(fields), generated ? List.copyOf(insertFields) : null, List.copyOf(updateFields),
                List.copyOf(doc), inKeyOrder(columns, keyOrder), List.of(), Map.of(), Map.copyOf(constraints),
                Map.copyOf(foreignKeys), keyOrder,
                entity.getEntityName() + (related ? "WithRelations" : "Optionalized"),
                unescape(entity.getTableName()), entity.getSchemaName());
    }

    // `ballerina/dataservice` pairs key values with the key columns by position, so the key columns follow the
    // order of the entity's keys, in the places the key columns take.
    private static List<Column> inKeyOrder(List<Column> columns, List<String> keyOrder) {
        List<Column> keys = columns.stream().filter(Column::key)
                .sorted(Comparator.comparingInt(column -> keyOrder.stream().map(DataServiceUtils::unescape)
                        .toList().indexOf(column.name()))).toList();
        List<Column> ordered = new ArrayList<>();
        int next = 0;
        for (Column column : columns) {
            ordered.add(column.key() ? keys.get(next++) : column);
        }
        return List.copyOf(ordered);
    }

    private static List<String> constraintsOf(EntityField field) {
        return field.getAnnotation().stream()
                .filter(annotation -> annotation.annotReference().toSourceCode().trim().startsWith("constraint:"))
                .map(BalSyntaxUtils::annotationText).toList();
    }

    /**
     * Returns the entity with the relations that callers can read.
     *
     * @param readable the relations, in model order
     * @return the entity with them
     */
    public ExposedEntity withRelations(List<ExposedRelation> readable) {
        return new ExposedEntity(name, resourceName, operations, fields, insertFields, updateFields, doc, columns,
                List.copyOf(readable), scopes, constraints, foreignKeys, keyOrder, targetType, table, schema);
    }

    /**
     * Returns the entity with the scopes its annotation lists.
     *
     * @param listed the scopes of each listed action
     * @return the entity with them
     */
    public ExposedEntity withScopes(Map<Operation, List<String>> listed) {
        return new ExposedEntity(name, resourceName, operations, fields, insertFields, updateFields, doc, columns,
                relations, Map.copyOf(listed), constraints, foreignKeys, keyOrder, targetType, table, schema);
    }

    /**
     * Returns the entity with the `+ field` lines of its doc comment, for the fields without their own doc comment.
     *
     * @param lines the line of each documented field, by field name
     * @return the entity with them
     */
    public ExposedEntity withFieldDocs(Map<String, String> lines) {
        return new ExposedEntity(name, resourceName, operations, withDocs(fields, lines),
                insertFields == null ? null : withDocs(insertFields, lines), withDocs(updateFields, lines), doc,
                columns, relations, scopes, constraints, foreignKeys, keyOrder, targetType, table, schema);
    }

    private static List<ServiceField> withDocs(List<ServiceField> fields, Map<String, String> lines) {
        return fields.stream().map(field -> field.doc().isPresent() || !lines.containsKey(field.name()) ? field :
                field.withDoc(lines.get(field.name()))).toList();
    }

    /**
     * Returns the `ballerina/constraint` annotations of a field, as written in the model. A foreign key field has
     * those of the key field it references.
     *
     * @param field the field name, as written in the model
     * @return the annotations, empty when the field has none
     */
    public List<String> constraints(String field) {
        return constraints.getOrDefault(field, List.of());
    }

    /**
     * Returns the entity a foreign key field references.
     *
     * @param field the field name, as written in the model
     * @return the related entity's name, or empty when the field is not a foreign key
     */
    public Optional<String> foreignKeyTarget(String field) {
        return Optional.ofNullable(foreignKeys.get(field));
    }

    /**
     * Returns the scopes an action requires when the service has auth.
     *
     * @param operation the action
     * @return the listed scopes, or `<collection>:<action>` when the annotation does not list the action
     */
    public List<String> scopes(Operation operation) {
        return scopes.getOrDefault(operation, List.of(collection() + ":" + operation.value()));
    }

    /**
     * Tells whether the annotation lists scopes.
     *
     * @return whether it does
     */
    public boolean hasScopes() {
        return !scopes.isEmpty();
    }

    /**
     * Returns the entity name.
     *
     * @return the name, as written in the model
     */
    public String name() {
        return name;
    }

    /**
     * Returns the persist type that a read of the entity narrows: the entity with every field optional, and with its
     * relations when it has any.
     *
     * @return the type name, such as `EmployeeWithRelations`
     */
    public String targetType() {
        return targetType;
    }

    /**
     * Returns the table of the entity.
     *
     * @return the table name, as the persist client writes it
     */
    public String table() {
        return table;
    }

    /**
     * Returns the schema that the model gives the entity's table.
     *
     * @return the schema name, or empty when the model gives none
     */
    public Optional<String> schema() {
        return Optional.ofNullable(schema).filter(name -> !name.isEmpty()).map(DataServiceUtils::unescape);
    }

    /**
     * Returns the resource name of the entity in the persist client.
     *
     * @return the resource name, such as `employees`
     */
    public String resourceName() {
        return resourceName;
    }

    /**
     * Returns the collection name of the entity in the service: the entity name with its first word in lowercase and
     * its last word pluralized as persist pluralizes resource names.
     *
     * @return the collection name, such as `projectAssignments` for `ProjectAssignment` or `httpLogs` for `HTTPLog`
     */
    public String collection() {
        return collectionOf(name);
    }

    static String collectionOf(String entityName) {
        String[] words = WORD_BOUNDARY.split(unescape(entityName));
        int last = words.length - 1;
        String plural = Pluralizer.pluralize(words[last].toLowerCase(Locale.ENGLISH));
        words[last] = last == 0 ? plural : Character.toUpperCase(plural.charAt(0)) + plural.substring(1);
        words[0] = words[0].toLowerCase(Locale.ENGLISH);
        return String.join("", words);
    }

    /**
     * Returns the actions the entity allows.
     *
     * @return a copy of the actions
     */
    public EnumSet<Operation> operations() {
        return EnumSet.copyOf(operations);
    }

    /**
     * Returns the fields of `<Entity>`.
     *
     * @return the fields, in declaration order
     */
    public List<ServiceField> fields() {
        return fields;
    }

    /**
     * Returns the fields of `<Entity>Insert`.
     *
     * @return the fields, or empty when persist declares `<Entity>Insert` as `<Entity>`
     */
    public Optional<List<ServiceField>> insertFields() {
        return Optional.ofNullable(insertFields);
    }

    /**
     * Returns the fields of `<Entity>Update`.
     *
     * @return the fields, in declaration order
     */
    public List<ServiceField> updateFields() {
        return updateFields;
    }

    /**
     * Returns the entity's doc comment in the model.
     *
     * @return the lines of the description, without the parameter lines; empty when the entity has none
     */
    public List<String> doc() {
        return doc;
    }

    /**
     * Returns the fields that callers can see, as the entity description of `ballerina/dataservice` holds them.
     *
     * @return the fields in model order, without the `Internal` ones
     */
    public List<Column> columns() {
        return columns;
    }

    /**
     * Returns the relations that callers can read, by get related and in `fields`.
     *
     * @return the relations in model order
     */
    public List<ExposedRelation> relations() {
        return relations;
    }

    /**
     * Returns the key fields, in the order of the entity's keys.
     *
     * @return the key fields
     */
    public List<ServiceField> keys() {
        return fields.stream().filter(ServiceField::key)
                .sorted(Comparator.comparingInt(field -> keyOrder.indexOf(field.name()))).toList();
    }

    /**
     * Tells whether the entity needs wire types, because a field has a date, time or `byte[]` type or a field rule.
     *
     * @return whether the entity has wire types
     */
    public boolean hasWireTypes() {
        return fields.stream().anyMatch(field -> field.conversion().isPresent() || field.rule().isPresent());
    }

    /**
     * Tells whether the entity allows an action.
     *
     * @param operation the action
     * @return whether it is allowed
     */
    public boolean allows(Operation operation) {
        return operations.contains(operation);
    }

    /**
     * A field of the entity description, with its unescaped name and its column name.
     *
     * @param name      the field name
     * @param column    the column name
     * @param type      the `dataservice:FieldType` member
     * @param nullable  whether the field can be nil
     * @param key       whether the field is a key field
     * @param generated whether the database generates the value
     */
    public record Column(String name, String column, String type, boolean nullable, boolean key, boolean generated) {

        static String typeOf(String type, boolean isEnum) {
            if (isEnum) {
                return "ENUM";
            }
            return switch (type) {
                case "int" -> "INT";
                case "float" -> "FLOAT";
                case "decimal" -> "DECIMAL";
                case "boolean" -> "BOOLEAN";
                case "byte[]" -> "BYTES";
                case "time:Date" -> "DATE";
                case "time:TimeOfDay" -> "TIME_OF_DAY";
                case "time:Civil" -> "CIVIL";
                case "time:Utc" -> "UTC";
                default -> "STRING";
            };
        }

        /**
         * Tells whether the field can be used in `filter` and `sort`.
         *
         * @return whether it can
         */
        public boolean queryable() {
            return !"BYTES".equals(type);
        }
    }
}
