import ballerina/persist as _;
import ballerinax/persist.sql;

public type Assignment record {|
    string role;
    readonly int employeeId;
    @sql:Index {name: "idx_assignment_projectid_1"}
    readonly int projectId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
    @sql:Relation {keys: ["projectId"]}
    Project project;
|};

@sql:Name {value: "time_sheets"}
public type TimeSheet record {|
    readonly int id;
    int hours;
    @sql:Name {value: "employee_id"}
    @sql:Index {name: "idx_time_sheets_employee_id"}
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

public type Project record {|
    readonly int id;
    @sql:Index {name: "idx_assignment_projectid"}
    string name;
    Assignment[] assignments;
|};

public type Department record {|
    readonly string deptNo;
    readonly string branch;
    string name;
    Employee[] employees;
|};

public type Task record {|
    readonly int id;
    string title;
    @sql:Index {name: "idx_task_owner"}
    int ownerId;
    @sql:Relation {keys: ["ownerId"]}
    Employee employee;
|};

public type Employee record {|
    readonly int id;
    string name;
    @sql:Index {name: "idx_employee_departmentdeptno_departmentbranch"}
    string departmentDeptNo;
    @sql:Index {name: "idx_employee_departmentdeptno_departmentbranch"}
    string departmentBranch;
    Assignment[] assignments;
    AuditLog[] auditlogs;
    @sql:Relation {keys: ["departmentDeptNo", "departmentBranch"]}
    Department department;
    EmployeePerformanceReviewQuarterlyFeedbackEntry[] employeeperformancereviewquarterlyfeedbackentries;
    Task[] tasks;
    TimeSheet[] timesheets;
    Workspace? workspace;
|};

@sql:Name {value: "employee_performance_review_quarterly_feedback_entries"}
public type EmployeePerformanceReviewQuarterlyFeedbackEntry record {|
    readonly int id;
    string feedback;
    @sql:Index {name: "idx_employee_performance_review_quarterly_feedback_entries_employeeid"}
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

public type AuditLog record {|
    readonly int id;
    string action;
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

public type Workspace record {|
    readonly int id;
    string location;
    @sql:UniqueIndex {name: "uq_workspace_employeeid"}
    int employeeId;
    @sql:Relation {keys: ["employeeId"]}
    Employee employee;
|};

