// AUTO-GENERATED FILE. DO NOT MODIFY.

// This file is an auto-generated file by Ballerina persistence layer for model.
// It should not be modified by hand.

import ballerina/jballerina.java;
import ballerina/persist;
import ballerina/sql;
import ballerinax/persist.sql as psql;
import ballerinax/postgresql;
import ballerinax/postgresql.driver as _;

const ASSIGNMENT = "assignments";
const TIME_SHEET = "timesheets";
const PROJECT = "projects";
const DEPARTMENT = "departments";
const TASK = "tasks";
const EMPLOYEE = "employees";
const EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY = "employeeperformancereviewquarterlyfeedbackentries";
const AUDIT_LOG = "auditlogs";
const WORKSPACE = "workspaces";

# PostgreSQL persist client.
public isolated client class Client {
    *persist:AbstractPersistClient;

    private final postgresql:Client dbClient;

    private final map<psql:SQLClient> persistClients;

    private final record {|psql:SQLMetadata...;|} metadata = {
        [ASSIGNMENT]: {
            entityName: "Assignment",
            tableName: "Assignment",
            fieldMetadata: {
                role: {columnName: "role"},
                employeeId: {columnName: "employeeId"},
                projectId: {columnName: "projectId"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}},
                "project.id": {relation: {entityName: "project", refField: "id"}},
                "project.name": {relation: {entityName: "project", refField: "name"}}
            },
            keyFields: ["employeeId", "projectId"],
            joinMetadata: {
                employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["employeeId"], 'type: psql:ONE_TO_MANY},
                project: {entity: Project, fieldName: "project", refTable: "Project", refColumns: ["id"], joinColumns: ["projectId"], 'type: psql:ONE_TO_MANY}
            }
        },
        [TIME_SHEET]: {
            entityName: "TimeSheet",
            tableName: "time_sheets",
            fieldMetadata: {
                id: {columnName: "id"},
                hours: {columnName: "hours"},
                employeeId: {columnName: "employee_id"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}}
            },
            keyFields: ["id"],
            joinMetadata: {employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["employee_id"], 'type: psql:ONE_TO_MANY}}
        },
        [PROJECT]: {
            entityName: "Project",
            tableName: "Project",
            fieldMetadata: {
                id: {columnName: "id"},
                name: {columnName: "name"},
                "assignments[].role": {relation: {entityName: "assignments", refField: "role"}},
                "assignments[].employeeId": {relation: {entityName: "assignments", refField: "employeeId"}},
                "assignments[].projectId": {relation: {entityName: "assignments", refField: "projectId"}}
            },
            keyFields: ["id"],
            joinMetadata: {assignments: {entity: Assignment, fieldName: "assignments", refTable: "Assignment", refColumns: ["projectId"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE}}
        },
        [DEPARTMENT]: {
            entityName: "Department",
            tableName: "Department",
            fieldMetadata: {
                deptNo: {columnName: "deptNo"},
                branch: {columnName: "branch"},
                name: {columnName: "name"},
                "employees[].id": {relation: {entityName: "employees", refField: "id"}},
                "employees[].name": {relation: {entityName: "employees", refField: "name"}},
                "employees[].departmentDeptNo": {relation: {entityName: "employees", refField: "departmentDeptNo"}},
                "employees[].departmentBranch": {relation: {entityName: "employees", refField: "departmentBranch"}}
            },
            keyFields: ["deptNo", "branch"],
            joinMetadata: {employees: {entity: Employee, fieldName: "employees", refTable: "Employee", refColumns: ["departmentDeptNo", "departmentBranch"], joinColumns: ["deptNo", "branch"], 'type: psql:MANY_TO_ONE}}
        },
        [TASK]: {
            entityName: "Task",
            tableName: "Task",
            fieldMetadata: {
                id: {columnName: "id"},
                title: {columnName: "title"},
                ownerId: {columnName: "ownerId"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}}
            },
            keyFields: ["id"],
            joinMetadata: {employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["ownerId"], 'type: psql:ONE_TO_MANY}}
        },
        [EMPLOYEE]: {
            entityName: "Employee",
            tableName: "Employee",
            fieldMetadata: {
                id: {columnName: "id"},
                name: {columnName: "name"},
                departmentDeptNo: {columnName: "departmentDeptNo"},
                departmentBranch: {columnName: "departmentBranch"},
                "assignments[].role": {relation: {entityName: "assignments", refField: "role"}},
                "assignments[].employeeId": {relation: {entityName: "assignments", refField: "employeeId"}},
                "assignments[].projectId": {relation: {entityName: "assignments", refField: "projectId"}},
                "auditlogs[].id": {relation: {entityName: "auditlogs", refField: "id"}},
                "auditlogs[].action": {relation: {entityName: "auditlogs", refField: "action"}},
                "auditlogs[].employeeId": {relation: {entityName: "auditlogs", refField: "employeeId"}},
                "department.deptNo": {relation: {entityName: "department", refField: "deptNo"}},
                "department.branch": {relation: {entityName: "department", refField: "branch"}},
                "department.name": {relation: {entityName: "department", refField: "name"}},
                "tasks[].id": {relation: {entityName: "tasks", refField: "id"}},
                "tasks[].title": {relation: {entityName: "tasks", refField: "title"}},
                "tasks[].ownerId": {relation: {entityName: "tasks", refField: "ownerId"}},
                "workspace.id": {relation: {entityName: "workspace", refField: "id"}},
                "workspace.location": {relation: {entityName: "workspace", refField: "location"}},
                "workspace.employeeId": {relation: {entityName: "workspace", refField: "employeeId"}},
                "employeeperformancereviewquarterlyfeedbackentries[].id": {relation: {entityName: "employeeperformancereviewquarterlyfeedbackentries", refField: "id"}},
                "employeeperformancereviewquarterlyfeedbackentries[].feedback": {relation: {entityName: "employeeperformancereviewquarterlyfeedbackentries", refField: "feedback"}},
                "employeeperformancereviewquarterlyfeedbackentries[].employeeId": {relation: {entityName: "employeeperformancereviewquarterlyfeedbackentries", refField: "employeeId"}},
                "timesheets[].id": {relation: {entityName: "timesheets", refField: "id"}},
                "timesheets[].hours": {relation: {entityName: "timesheets", refField: "hours"}},
                "timesheets[].employeeId": {relation: {entityName: "timesheets", refField: "employeeId", refColumn: "employee_id"}}
            },
            keyFields: ["id"],
            joinMetadata: {
                assignments: {entity: Assignment, fieldName: "assignments", refTable: "Assignment", refColumns: ["employeeId"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE},
                auditlogs: {entity: AuditLog, fieldName: "auditlogs", refTable: "AuditLog", refColumns: ["employeeId"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE},
                department: {entity: Department, fieldName: "department", refTable: "Department", refColumns: ["deptNo", "branch"], joinColumns: ["departmentDeptNo", "departmentBranch"], 'type: psql:ONE_TO_MANY},
                tasks: {entity: Task, fieldName: "tasks", refTable: "Task", refColumns: ["ownerId"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE},
                workspace: {entity: Workspace, fieldName: "workspace", refTable: "Workspace", refColumns: ["employeeId"], joinColumns: ["id"], 'type: psql:ONE_TO_ONE},
                employeeperformancereviewquarterlyfeedbackentries: {entity: EmployeePerformanceReviewQuarterlyFeedbackEntry, fieldName: "employeeperformancereviewquarterlyfeedbackentries", refTable: "employee_performance_review_quarterly_feedback_entries", refColumns: ["employeeId"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE},
                timesheets: {entity: TimeSheet, fieldName: "timesheets", refTable: "time_sheets", refColumns: ["employee_id"], joinColumns: ["id"], 'type: psql:MANY_TO_ONE}
            }
        },
        [EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY]: {
            entityName: "EmployeePerformanceReviewQuarterlyFeedbackEntry",
            tableName: "employee_performance_review_quarterly_feedback_entries",
            fieldMetadata: {
                id: {columnName: "id"},
                feedback: {columnName: "feedback"},
                employeeId: {columnName: "employeeId"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}}
            },
            keyFields: ["id"],
            joinMetadata: {employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["employeeId"], 'type: psql:ONE_TO_MANY}}
        },
        [AUDIT_LOG]: {
            entityName: "AuditLog",
            tableName: "AuditLog",
            fieldMetadata: {
                id: {columnName: "id"},
                action: {columnName: "action"},
                employeeId: {columnName: "employeeId"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}}
            },
            keyFields: ["id"],
            joinMetadata: {employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["employeeId"], 'type: psql:ONE_TO_MANY}}
        },
        [WORKSPACE]: {
            entityName: "Workspace",
            tableName: "Workspace",
            fieldMetadata: {
                id: {columnName: "id"},
                location: {columnName: "location"},
                employeeId: {columnName: "employeeId"},
                "employee.id": {relation: {entityName: "employee", refField: "id"}},
                "employee.name": {relation: {entityName: "employee", refField: "name"}},
                "employee.departmentDeptNo": {relation: {entityName: "employee", refField: "departmentDeptNo"}},
                "employee.departmentBranch": {relation: {entityName: "employee", refField: "departmentBranch"}}
            },
            keyFields: ["id"],
            joinMetadata: {employee: {entity: Employee, fieldName: "employee", refTable: "Employee", refColumns: ["id"], joinColumns: ["employeeId"], 'type: psql:ONE_TO_ONE}}
        }
    };

    # Initialize the persist client with PostgreSQL database connection parameters.
    #
    # + host - Database server host
    # + port - Database server port
    # + user - Database username
    # + password - Database password
    # + database - Database name
    # + connectionOptions - Additional PostgreSQL connection options
    # + defaultSchema - Default schema name for the database
    # + return - An error if initialization fails
    public isolated function init(string host, int port, string user, string password, string database, postgresql:Options connectionOptions = {}, string? defaultSchema = ()) returns persist:Error? {
        postgresql:Client|error dbClient = new (host = host, username = user, password = password, database = database, port = port, options = connectionOptions);
        if dbClient is error {
            return <persist:Error>error(dbClient.message());
        }
        self.dbClient = dbClient;
        if defaultSchema != () {
            lock {
                foreach string key in self.metadata.keys() {
                    psql:SQLMetadata metadata = self.metadata.get(key);
                    if metadata.schemaName == () {
                        metadata.schemaName = defaultSchema;
                    }
                    map<psql:JoinMetadata>? joinMetadataMap = metadata.joinMetadata;
                    if joinMetadataMap == () {
                        continue;
                    }
                    foreach [string, psql:JoinMetadata] [_, joinMetadata] in joinMetadataMap.entries() {
                        if joinMetadata.refSchema == () {
                            joinMetadata.refSchema = defaultSchema;
                        }
                    }
                }
            }
        }
        self.persistClients = {
            [ASSIGNMENT]: check new (dbClient, self.metadata.get(ASSIGNMENT).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [TIME_SHEET]: check new (dbClient, self.metadata.get(TIME_SHEET).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [PROJECT]: check new (dbClient, self.metadata.get(PROJECT).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [DEPARTMENT]: check new (dbClient, self.metadata.get(DEPARTMENT).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [TASK]: check new (dbClient, self.metadata.get(TASK).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [EMPLOYEE]: check new (dbClient, self.metadata.get(EMPLOYEE).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY]: check new (dbClient, self.metadata.get(EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [AUDIT_LOG]: check new (dbClient, self.metadata.get(AUDIT_LOG).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS),
            [WORKSPACE]: check new (dbClient, self.metadata.get(WORKSPACE).cloneReadOnly(), psql:POSTGRESQL_SPECIFICS)
        };
    }

    # Get rows from Assignment table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get assignments(AssignmentTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Assignment table.
    #
    # + employeeId - The value of the primary key field employeeId
    # + projectId - The value of the primary key field projectId
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get assignments/[int employeeId]/[int projectId](AssignmentTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Assignment table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post assignments(AssignmentInsert[] data) returns [int, int][]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(ASSIGNMENT);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from AssignmentInsert inserted in data
            select [inserted.employeeId, inserted.projectId];
    }

    # Update row in Assignment table.
    #
    # + employeeId - The value of the primary key field employeeId
    # + projectId - The value of the primary key field projectId
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put assignments/[int employeeId]/[int projectId](AssignmentUpdate value) returns Assignment|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(ASSIGNMENT);
        }
        _ = check sqlClient.runUpdateQuery({"employeeId": employeeId, "projectId": projectId}, value);
        Assignment|persist:Error result = self->/assignments/[employeeId]/[projectId].get();
        if result is Assignment || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Assignment table.
    #
    # + employeeId - The value of the primary key field employeeId
    # + projectId - The value of the primary key field projectId
    # + return - The deleted record or an error
    isolated resource function delete assignments/[int employeeId]/[int projectId]() returns Assignment|persist:Error {
        Assignment result = check self->/assignments/[employeeId]/[projectId].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(ASSIGNMENT);
        }
        _ = check sqlClient.runDeleteQuery({"employeeId": employeeId, "projectId": projectId});
        return result;
    }

    # Get rows from time_sheets table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get timesheets(TimeSheetTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from time_sheets table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get timesheets/[int id](TimeSheetTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into time_sheets table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post timesheets(TimeSheetInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TIME_SHEET);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from TimeSheetInsert inserted in data
            select inserted.id;
    }

    # Update row in time_sheets table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put timesheets/[int id](TimeSheetUpdate value) returns TimeSheet|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TIME_SHEET);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        TimeSheet|persist:Error result = self->/timesheets/[id].get();
        if result is TimeSheet || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from time_sheets table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete timesheets/[int id]() returns TimeSheet|persist:Error {
        TimeSheet result = check self->/timesheets/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TIME_SHEET);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from Project table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get projects(ProjectTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Project table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get projects/[int id](ProjectTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Project table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post projects(ProjectInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(PROJECT);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from ProjectInsert inserted in data
            select inserted.id;
    }

    # Update row in Project table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put projects/[int id](ProjectUpdate value) returns Project|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(PROJECT);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        Project|persist:Error result = self->/projects/[id].get();
        if result is Project || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Project table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete projects/[int id]() returns Project|persist:Error {
        Project result = check self->/projects/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(PROJECT);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from Department table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get departments(DepartmentTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Department table.
    #
    # + deptNo - The value of the primary key field deptNo
    # + branch - The value of the primary key field branch
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get departments/[string deptNo]/[string branch](DepartmentTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Department table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post departments(DepartmentInsert[] data) returns [string, string][]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(DEPARTMENT);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from DepartmentInsert inserted in data
            select [inserted.deptNo, inserted.branch];
    }

    # Update row in Department table.
    #
    # + deptNo - The value of the primary key field deptNo
    # + branch - The value of the primary key field branch
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put departments/[string deptNo]/[string branch](DepartmentUpdate value) returns Department|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(DEPARTMENT);
        }
        _ = check sqlClient.runUpdateQuery({"deptNo": deptNo, "branch": branch}, value);
        Department|persist:Error result = self->/departments/[deptNo]/[branch].get();
        if result is Department || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Department table.
    #
    # + deptNo - The value of the primary key field deptNo
    # + branch - The value of the primary key field branch
    # + return - The deleted record or an error
    isolated resource function delete departments/[string deptNo]/[string branch]() returns Department|persist:Error {
        Department result = check self->/departments/[deptNo]/[branch].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(DEPARTMENT);
        }
        _ = check sqlClient.runDeleteQuery({"deptNo": deptNo, "branch": branch});
        return result;
    }

    # Get rows from Task table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get tasks(TaskTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Task table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get tasks/[int id](TaskTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Task table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post tasks(TaskInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TASK);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from TaskInsert inserted in data
            select inserted.id;
    }

    # Update row in Task table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put tasks/[int id](TaskUpdate value) returns Task|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TASK);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        Task|persist:Error result = self->/tasks/[id].get();
        if result is Task || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Task table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete tasks/[int id]() returns Task|persist:Error {
        Task result = check self->/tasks/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(TASK);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from Employee table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get employees(EmployeeTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Employee table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get employees/[int id](EmployeeTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Employee table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post employees(EmployeeInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from EmployeeInsert inserted in data
            select inserted.id;
    }

    # Update row in Employee table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put employees/[int id](EmployeeUpdate value) returns Employee|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        Employee|persist:Error result = self->/employees/[id].get();
        if result is Employee || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Employee table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete employees/[int id]() returns Employee|persist:Error {
        Employee result = check self->/employees/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from employee_performance_review_quarterly_feedback_entries table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get employeeperformancereviewquarterlyfeedbackentries(EmployeePerformanceReviewQuarterlyFeedbackEntryTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from employee_performance_review_quarterly_feedback_entries table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get employeeperformancereviewquarterlyfeedbackentries/[int id](EmployeePerformanceReviewQuarterlyFeedbackEntryTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into employee_performance_review_quarterly_feedback_entries table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post employeeperformancereviewquarterlyfeedbackentries(EmployeePerformanceReviewQuarterlyFeedbackEntryInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from EmployeePerformanceReviewQuarterlyFeedbackEntryInsert inserted in data
            select inserted.id;
    }

    # Update row in employee_performance_review_quarterly_feedback_entries table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put employeeperformancereviewquarterlyfeedbackentries/[int id](EmployeePerformanceReviewQuarterlyFeedbackEntryUpdate value) returns EmployeePerformanceReviewQuarterlyFeedbackEntry|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        EmployeePerformanceReviewQuarterlyFeedbackEntry|persist:Error result = self->/employeeperformancereviewquarterlyfeedbackentries/[id].get();
        if result is EmployeePerformanceReviewQuarterlyFeedbackEntry || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from employee_performance_review_quarterly_feedback_entries table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete employeeperformancereviewquarterlyfeedbackentries/[int id]() returns EmployeePerformanceReviewQuarterlyFeedbackEntry|persist:Error {
        EmployeePerformanceReviewQuarterlyFeedbackEntry result = check self->/employeeperformancereviewquarterlyfeedbackentries/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(EMPLOYEE_PERFORMANCE_REVIEW_QUARTERLY_FEEDBACK_ENTRY);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from AuditLog table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get auditlogs(AuditLogTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from AuditLog table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get auditlogs/[int id](AuditLogTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into AuditLog table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post auditlogs(AuditLogInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(AUDIT_LOG);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from AuditLogInsert inserted in data
            select inserted.id;
    }

    # Update row in AuditLog table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put auditlogs/[int id](AuditLogUpdate value) returns AuditLog|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(AUDIT_LOG);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        AuditLog|persist:Error result = self->/auditlogs/[id].get();
        if result is AuditLog || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from AuditLog table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete auditlogs/[int id]() returns AuditLog|persist:Error {
        AuditLog result = check self->/auditlogs/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(AUDIT_LOG);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Get rows from Workspace table.
    #
    # + targetType - Defines which fields to retrieve from the results
    # + whereClause - SQL WHERE clause to filter the results (e.g., `column_name = value`)
    # + orderByClause - SQL ORDER BY clause to sort the results (e.g., `column_name ASC`)
    # + limitClause - SQL LIMIT clause to limit the number of results (e.g., `10`)
    # + groupByClause - SQL GROUP BY clause to group the results (e.g., `column_name`)
    # + offsetClause - Number of rows to skip before returning results (e.g., `10`)
    # + return - A collection of matching records or an error
    isolated resource function get workspaces(WorkspaceTargetType targetType = <>, sql:ParameterizedQuery whereClause = ``, sql:ParameterizedQuery orderByClause = ``, sql:ParameterizedQuery limitClause = ``, sql:ParameterizedQuery groupByClause = ``, sql:ParameterizedQuery offsetClause = ``) returns stream<targetType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryWithOffset"
    } external;

    # Get row from Workspace table.
    #
    # + id - The value of the primary key field id
    # + targetType - Defines which fields to retrieve from the result
    # + return - The matching record or an error
    isolated resource function get workspaces/[int id](WorkspaceTargetType targetType = <>) returns targetType|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor",
        name: "queryOne"
    } external;

    # Insert rows into Workspace table.
    #
    # + data - A list of records to be inserted
    # + return - The primary key value(s) of the inserted rows or an error
    isolated resource function post workspaces(WorkspaceInsert[] data) returns int[]|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(WORKSPACE);
        }
        _ = check sqlClient.runBatchInsertQuery(data);
        return from WorkspaceInsert inserted in data
            select inserted.id;
    }

    # Update row in Workspace table.
    #
    # + id - The value of the primary key field id
    # + value - The record containing updated field values
    # + return - The updated record or an error
    isolated resource function put workspaces/[int id](WorkspaceUpdate value) returns Workspace|persist:Error {
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(WORKSPACE);
        }
        _ = check sqlClient.runUpdateQuery(id, value);
        Workspace|persist:Error result = self->/workspaces/[id].get();
        if result is Workspace || result is persist:NotFoundError {
            return result;
        }
        return error persist:ReadBackError(string `The record was updated but could not be read back: ${result.message()}`, result);
    }

    # Delete row from Workspace table.
    #
    # + id - The value of the primary key field id
    # + return - The deleted record or an error
    isolated resource function delete workspaces/[int id]() returns Workspace|persist:Error {
        Workspace result = check self->/workspaces/[id].get();
        psql:SQLClient sqlClient;
        lock {
            sqlClient = self.persistClients.get(WORKSPACE);
        }
        _ = check sqlClient.runDeleteQuery(id);
        return result;
    }

    # Execute a custom SQL query and return results.
    #
    # + sqlQuery - The SQL query to execute
    # + rowType - Defines the structure of the result rows
    # + return - A collection of result rows or an error
    remote isolated function queryNativeSQL(sql:ParameterizedQuery sqlQuery, typedesc<record {}> rowType = <>) returns stream<rowType, persist:Error?> = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor"
    } external;

    # Execute a custom SQL command (INSERT, UPDATE, DELETE, etc.).
    #
    # + sqlQuery - The SQL command to execute
    # + return - The execution result or an error
    remote isolated function executeNativeSQL(sql:ParameterizedQuery sqlQuery) returns psql:ExecutionResult|persist:Error = @java:Method {
        'class: "io.ballerina.stdlib.persist.sql.datastore.PostgreSQLProcessor"
    } external;

    # Close the database client and release connections.
    #
    # + return - An error if closing fails
    public isolated function close() returns persist:Error? {
        error? result = self.dbClient.close();
        if result is error {
            return <persist:Error>error(result.message());
        }
        return result;
    }
}

