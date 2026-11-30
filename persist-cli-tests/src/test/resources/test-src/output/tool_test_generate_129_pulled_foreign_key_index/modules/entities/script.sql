-- AUTO-GENERATED FILE.

-- This file is an auto-generated file by Ballerina persistence layer for model.
-- Please verify the generated scripts and execute them against the target DB server.

DROP TABLE IF EXISTS "Workspace";
DROP TABLE IF EXISTS "AuditLog";
DROP TABLE IF EXISTS "employee_performance_review_quarterly_feedback_entries";
DROP TABLE IF EXISTS "time_sheets";
DROP TABLE IF EXISTS "Task";
DROP TABLE IF EXISTS "Assignment";
DROP TABLE IF EXISTS "Employee";
DROP TABLE IF EXISTS "Department";
DROP TABLE IF EXISTS "Project";

CREATE TABLE "Project" (
	"id" INT NOT NULL,
	"name" VARCHAR(191) NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE "Department" (
	"deptNo" VARCHAR(191) NOT NULL,
	"branch" VARCHAR(191) NOT NULL,
	"name" VARCHAR(191) NOT NULL,
	PRIMARY KEY("deptNo","branch")
);

CREATE TABLE "Employee" (
	"id" INT NOT NULL,
	"name" VARCHAR(191) NOT NULL,
	"departmentDeptNo" VARCHAR(191) NOT NULL,
	"departmentBranch" VARCHAR(191) NOT NULL,
	FOREIGN KEY("departmentDeptNo", "departmentBranch") REFERENCES "Department"("deptNo", "branch"),
	PRIMARY KEY("id")
);

CREATE TABLE "Assignment" (
	"role" VARCHAR(191) NOT NULL,
	"employeeId" INT NOT NULL,
	FOREIGN KEY("employeeId") REFERENCES "Employee"("id"),
	"projectId" INT NOT NULL,
	FOREIGN KEY("projectId") REFERENCES "Project"("id"),
	PRIMARY KEY("employeeId","projectId")
);

CREATE TABLE "Task" (
	"id" INT NOT NULL,
	"title" VARCHAR(191) NOT NULL,
	"ownerId" INT NOT NULL,
	FOREIGN KEY("ownerId") REFERENCES "Employee"("id"),
	PRIMARY KEY("id")
);

CREATE TABLE "time_sheets" (
	"id" INT NOT NULL,
	"hours" INT NOT NULL,
	"employee_id" INT NOT NULL,
	FOREIGN KEY("employee_id") REFERENCES "Employee"("id"),
	PRIMARY KEY("id")
);

CREATE TABLE "employee_performance_review_quarterly_feedback_entries" (
	"id" INT NOT NULL,
	"feedback" VARCHAR(191) NOT NULL,
	"employeeId" INT NOT NULL,
	FOREIGN KEY("employeeId") REFERENCES "Employee"("id"),
	PRIMARY KEY("id")
);

CREATE TABLE "AuditLog" (
	"id" INT NOT NULL,
	"action" VARCHAR(191) NOT NULL,
	"employeeId" INT NOT NULL,
	FOREIGN KEY("employeeId") REFERENCES "Employee"("id"),
	PRIMARY KEY("id")
);

CREATE TABLE "Workspace" (
	"id" INT NOT NULL,
	"location" VARCHAR(191) NOT NULL,
	"employeeId" INT NOT NULL,
	FOREIGN KEY("employeeId") REFERENCES "Employee"("id"),
	PRIMARY KEY("id")
);


CREATE INDEX "idx_assignment_projectid_1" ON "Assignment" ("projectId");
CREATE INDEX "idx_time_sheets_employee_id" ON "time_sheets" ("employee_id");
CREATE INDEX "idx_assignment_projectid" ON "Project" ("name");
CREATE INDEX "idx_task_owner" ON "Task" ("ownerId");
CREATE INDEX "idx_employee_departmentdeptno_departmentbranch" ON "Employee" ("departmentDeptNo", "departmentBranch");
CREATE INDEX "idx_employee_performance_review_quarterly_feedback_ent_191263c3" ON "employee_performance_review_quarterly_feedback_entries" ("employeeId");
CREATE INDEX "idx_auditlog_employeeid" ON "AuditLog" ("employeeId");
CREATE UNIQUE INDEX "Workspace_employeeId_key" ON "Workspace" ("employeeId");
