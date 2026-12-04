// AUTO-GENERATED FILE. DO NOT MODIFY.

// This file is an auto-generated file by Ballerina persistence layer for model.
// It should not be modified by hand.

# Represents the `Department` entity.
public type Department record {|
    readonly string deptNo;
    readonly string branch;
    string name;

|};

# Represents `Department` with every field optional, for projected reads.
public type DepartmentOptionalized record {|
    string deptNo?;
    string branch?;
    string name?;
|};

# Represents `Department` with its related entities, for projected reads.
public type DepartmentWithRelations record {|
    *DepartmentOptionalized;
    EmployeeOptionalized[] employees?;
|};

# The `Department` type or a projection of it, for reads.
public type DepartmentTargetType typedesc<DepartmentWithRelations>;

# The fields to insert a new `Department`.
public type DepartmentInsert Department;

# The fields to update on an existing `Department`.
public type DepartmentUpdate record {|
    string name?;
|};

# Represents the `Employee` entity.
public type Employee record {|
    readonly int id;
    string name;
    # The key of the related 'Department'.
    string departmentDeptNo;
    # The key of the related 'Department'.
    string departmentBranch;

|};

# Represents `Employee` with every field optional, for projected reads.
public type EmployeeOptionalized record {|
    int id?;
    string name?;
    # The key of the related 'Department'.
    string departmentDeptNo?;
    # The key of the related 'Department'.
    string departmentBranch?;
|};

# Represents `Employee` with its related entities, for projected reads.
public type EmployeeWithRelations record {|
    *EmployeeOptionalized;
    DepartmentOptionalized department?;
    WorkspaceOptionalized workspace?;
    AssignmentOptionalized[] assignments?;
    TaskOptionalized[] tasks?;
    TimeSheetOptionalized[] timeSheets?;
    PerformanceReviewOptionalized[] reviews?;
|};

# The `Employee` type or a projection of it, for reads.
public type EmployeeTargetType typedesc<EmployeeWithRelations>;

# The fields to insert a new `Employee`.
public type EmployeeInsert Employee;

# The fields to update on an existing `Employee`.
public type EmployeeUpdate record {|
    string name?;
    # The key of the related 'Department'.
    string departmentDeptNo?;
    # The key of the related 'Department'.
    string departmentBranch?;
|};

# Represents the `Workspace` entity.
public type Workspace record {|
    readonly int id;
    string location;
    # The key of the related 'Employee'.
    int employeeId;
|};

# Represents `Workspace` with every field optional, for projected reads.
public type WorkspaceOptionalized record {|
    int id?;
    string location?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents `Workspace` with its related entities, for projected reads.
public type WorkspaceWithRelations record {|
    *WorkspaceOptionalized;
    EmployeeOptionalized employee?;
|};

# The `Workspace` type or a projection of it, for reads.
public type WorkspaceTargetType typedesc<WorkspaceWithRelations>;

# The fields to insert a new `Workspace`.
public type WorkspaceInsert Workspace;

# The fields to update on an existing `Workspace`.
public type WorkspaceUpdate record {|
    string location?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents the `Project` entity.
public type Project record {|
    readonly int id;
    string name;

|};

# Represents `Project` with every field optional, for projected reads.
public type ProjectOptionalized record {|
    int id?;
    string name?;
|};

# Represents `Project` with its related entities, for projected reads.
public type ProjectWithRelations record {|
    *ProjectOptionalized;
    AssignmentOptionalized[] assignments?;
|};

# The `Project` type or a projection of it, for reads.
public type ProjectTargetType typedesc<ProjectWithRelations>;

# The fields to insert a new `Project`.
public type ProjectInsert Project;

# The fields to update on an existing `Project`.
public type ProjectUpdate record {|
    string name?;
|};

# Represents the `Assignment` entity.
public type Assignment record {|
    string role;
    # The key of the related 'Employee'.
    int employeeId;
    # The key of the related 'Project'.
    int projectId;
|};

# Represents `Assignment` with every field optional, for projected reads.
public type AssignmentOptionalized record {|
    string role?;
    # The key of the related 'Employee'.
    int employeeId?;
    # The key of the related 'Project'.
    int projectId?;
|};

# Represents `Assignment` with its related entities, for projected reads.
public type AssignmentWithRelations record {|
    *AssignmentOptionalized;
    EmployeeOptionalized employee?;
    ProjectOptionalized project?;
|};

# The `Assignment` type or a projection of it, for reads.
public type AssignmentTargetType typedesc<AssignmentWithRelations>;

# The fields to insert a new `Assignment`.
public type AssignmentInsert Assignment;

# The fields to update on an existing `Assignment`.
public type AssignmentUpdate record {|
    string role?;
    # The key of the related 'Employee'.
    int employeeId?;
    # The key of the related 'Project'.
    int projectId?;
|};

# Represents the `Task` entity.
public type Task record {|
    readonly int id;
    string title;
    # The key of the related 'Employee'.
    int ownerId;
|};

# Represents `Task` with every field optional, for projected reads.
public type TaskOptionalized record {|
    int id?;
    string title?;
    # The key of the related 'Employee'.
    int ownerId?;
|};

# Represents `Task` with its related entities, for projected reads.
public type TaskWithRelations record {|
    *TaskOptionalized;
    EmployeeOptionalized owner?;
|};

# The `Task` type or a projection of it, for reads.
public type TaskTargetType typedesc<TaskWithRelations>;

# The fields to insert a new `Task`.
public type TaskInsert Task;

# The fields to update on an existing `Task`.
public type TaskUpdate record {|
    string title?;
    # The key of the related 'Employee'.
    int ownerId?;
|};

# Represents the `TimeSheet` entity.
public type TimeSheet record {|
    readonly int id;
    int hours;
    # The key of the related 'Employee'.
    int employeeId;
|};

# Represents `TimeSheet` with every field optional, for projected reads.
public type TimeSheetOptionalized record {|
    int id?;
    int hours?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents `TimeSheet` with its related entities, for projected reads.
public type TimeSheetWithRelations record {|
    *TimeSheetOptionalized;
    EmployeeOptionalized employee?;
|};

# The `TimeSheet` type or a projection of it, for reads.
public type TimeSheetTargetType typedesc<TimeSheetWithRelations>;

# The fields to insert a new `TimeSheet`.
public type TimeSheetInsert TimeSheet;

# The fields to update on an existing `TimeSheet`.
public type TimeSheetUpdate record {|
    int hours?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents the `PerformanceReview` entity.
public type PerformanceReview record {|
    readonly int id;
    string feedback;
    # The key of the related 'Employee'.
    int employeeId;
|};

# Represents `PerformanceReview` with every field optional, for projected reads.
public type PerformanceReviewOptionalized record {|
    int id?;
    string feedback?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents `PerformanceReview` with its related entities, for projected reads.
public type PerformanceReviewWithRelations record {|
    *PerformanceReviewOptionalized;
    EmployeeOptionalized employee?;
|};

# The `PerformanceReview` type or a projection of it, for reads.
public type PerformanceReviewTargetType typedesc<PerformanceReviewWithRelations>;

# The fields to insert a new `PerformanceReview`.
public type PerformanceReviewInsert PerformanceReview;

# The fields to update on an existing `PerformanceReview`.
public type PerformanceReviewUpdate record {|
    string feedback?;
    # The key of the related 'Employee'.
    int employeeId?;
|};

# Represents the `TimeSheetArchive` entity.
public type TimeSheetArchive record {|
    readonly int id;
    int hours;
|};

# Represents `TimeSheetArchive` with every field optional, for projected reads.
public type TimeSheetArchiveOptionalized record {|
    int id?;
    int hours?;
|};

# The `TimeSheetArchive` type or a projection of it, for reads.
public type TimeSheetArchiveTargetType typedesc<TimeSheetArchiveOptionalized>;

# The fields to insert a new `TimeSheetArchive`.
public type TimeSheetArchiveInsert TimeSheetArchive;

# The fields to update on an existing `TimeSheetArchive`.
public type TimeSheetArchiveUpdate record {|
    int hours?;
|};

