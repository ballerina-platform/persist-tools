-- Copyright (c) 2024 WSO2 LLC. (http://www.wso2.com).
--
-- WSO2 LLC. licenses this file to you under the Apache License,
-- Version 2.0 (the "License"); you may not use this file except
-- in compliance with the License.
-- You may obtain a copy of the License at
--
-- http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing,
-- software distributed under the License is distributed on an
-- "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
-- KIND, either express or implied.  See the License for the
-- specific language governing permissions and limitations
-- under the License.

CREATE TABLE [Project] (
	[id] INT NOT NULL,
	[name] VARCHAR(191) NOT NULL,
	PRIMARY KEY([id])
);

CREATE TABLE [Department] (
	[deptNo] VARCHAR(191) NOT NULL,
	[branch] VARCHAR(191) NOT NULL,
	[name] VARCHAR(191) NOT NULL,
	PRIMARY KEY([deptNo],[branch])
);

CREATE TABLE [Employee] (
	[id] INT NOT NULL,
	[name] VARCHAR(191) NOT NULL,
	[departmentDeptNo] VARCHAR(191) NOT NULL,
	[departmentBranch] VARCHAR(191) NOT NULL,
	FOREIGN KEY([departmentDeptNo], [departmentBranch]) REFERENCES [Department]([deptNo], [branch]),
	PRIMARY KEY([id])
);

CREATE TABLE [Assignment] (
	[role] VARCHAR(191) NOT NULL,
	[employeeId] INT NOT NULL,
	FOREIGN KEY([employeeId]) REFERENCES [Employee]([id]),
	[projectId] INT NOT NULL,
	FOREIGN KEY([projectId]) REFERENCES [Project]([id]),
	PRIMARY KEY([employeeId],[projectId])
);

CREATE TABLE [Task] (
	[id] INT NOT NULL,
	[title] VARCHAR(191) NOT NULL,
	[ownerId] INT NOT NULL,
	FOREIGN KEY([ownerId]) REFERENCES [Employee]([id]),
	PRIMARY KEY([id])
);

CREATE TABLE [time_sheets] (
	[id] INT NOT NULL,
	[hours] INT NOT NULL,
	[employee_id] INT NOT NULL,
	FOREIGN KEY([employee_id]) REFERENCES [Employee]([id]),
	PRIMARY KEY([id])
);

CREATE TABLE [employee_performance_review_quarterly_feedback_entries] (
	[id] INT NOT NULL,
	[feedback] VARCHAR(191) NOT NULL,
	[employeeId] INT NOT NULL,
	FOREIGN KEY([employeeId]) REFERENCES [Employee]([id]),
	PRIMARY KEY([id])
);

CREATE TABLE [Workspace] (
	[id] INT NOT NULL,
	[location] VARCHAR(191) NOT NULL,
	[employeeId] INT NOT NULL,
	CONSTRAINT [uq_workspace_employeeid] UNIQUE ([employeeId]),
	FOREIGN KEY([employeeId]) REFERENCES [Employee]([id]),
	PRIMARY KEY([id])
);

CREATE INDEX [idx_employee_departmentdeptno_departmentbranch] ON [Employee] ([departmentDeptNo], [departmentBranch]);
CREATE INDEX [idx_assignment_projectid] ON [Project] ([name]);
CREATE INDEX [idx_assignment_projectid_1] ON [Assignment] ([projectId]);
CREATE INDEX [idx_task_owner] ON [Task] ([ownerId]);
CREATE INDEX [idx_time_sheets_employee_id] ON [time_sheets] ([employee_id]);
CREATE INDEX [idx_employee_performance_review_quarterly_feedback_entries_employeeid] ON [employee_performance_review_quarterly_feedback_entries] ([employeeId]);

CREATE TABLE [AuditLog] (
	[id] INT NOT NULL,
	[action] VARCHAR(191) NOT NULL,
	[employeeId] INT NOT NULL,
	CONSTRAINT [fk_audit_log_employee] FOREIGN KEY([employeeId]) REFERENCES [Employee]([id]),
	PRIMARY KEY([id])
);
