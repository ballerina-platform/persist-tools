import ballerina/persist as _;
import ballerinax/persist.sql;

type Department record {|
    readonly string deptNo;
    readonly string branch;
    string name;
    Employee[] employees;
|};

type Employee record {|
    readonly int id;
    string name;
    Department department;
    Workspace? workspace;
    Assignment[] assignments;
    Task[] tasks;
    TimeSheet[] timeSheets;
    PerformanceReview[] reviews;
|};

type Workspace record {|
    readonly int id;
    string location;
    Employee employee;
|};

type Project record {|
    readonly int id;
    @sql:Index {name: "idx_assignment_projectid"}
    string name;
    Assignment[] assignments;
|};

type Assignment record {|
    readonly int employeeId;
    readonly int projectId;
    string role;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
    @sql:Relation {keys: ["projectId"]}
    Project project;
|};

type Task record {|
    readonly int id;
    string title;
    @sql:Index {name: "idx_task_owner"}
    int ownerId;
    @sql:Relation {keys: ["ownerId"]}
    Employee owner;
|};

@sql:Name {value: "time_sheets"}
type TimeSheet record {|
    readonly int id;
    int hours;
    @sql:Name {value: "employee_id"}
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

@sql:Name {value: "employee_performance_review_quarterly_feedback_entries"}
type PerformanceReview record {|
    readonly int id;
    string feedback;
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

// PostgreSQL keeps tables and indexes in one namespace, so the index of the foreign key of `TimeSheet` takes a suffix.
@sql:Name {value: "idx_time_sheets_employee_id"}
type TimeSheetArchive record {|
    readonly int id;
    int hours;
|};
