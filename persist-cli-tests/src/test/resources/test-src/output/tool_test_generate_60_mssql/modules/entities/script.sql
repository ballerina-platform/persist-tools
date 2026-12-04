-- AUTO-GENERATED FILE.

-- This file is an auto-generated file by Ballerina persistence layer for model.
-- Please verify the generated scripts and execute them against the target DB server.

DROP TABLE IF EXISTS [Employee];
DROP TABLE IF EXISTS [Workspace];
DROP TABLE IF EXISTS [OrderItem];
DROP TABLE IF EXISTS [Department];
DROP TABLE IF EXISTS [Building];

CREATE TABLE [Building] (
	[buildingCode] VARCHAR(191) NOT NULL,
	[city] VARCHAR(191) NOT NULL,
	[state] VARCHAR(191) NOT NULL,
	[country] VARCHAR(191) NOT NULL,
	[postalCode] VARCHAR(191) NOT NULL,
	[type] VARCHAR(191) NOT NULL,
	PRIMARY KEY([buildingCode])
);

CREATE TABLE [Department] (
	[deptNo] VARCHAR(191) NOT NULL,
	[deptName] VARCHAR(191) NOT NULL,
	[location] VARCHAR(191) NOT NULL,
	PRIMARY KEY([deptNo],[deptName])
);

CREATE TABLE [OrderItem] (
	[orderId] VARCHAR(191) NOT NULL,
	[itemId] VARCHAR(191) NOT NULL,
	[quantity] INT NOT NULL,
	[notes] VARCHAR(191) NOT NULL,
	PRIMARY KEY([orderId],[itemId])
);

CREATE TABLE [Workspace] (
	[workspaceId] VARCHAR(191) NOT NULL,
	[workspaceType] VARCHAR(191) NOT NULL,
	[locationBuildingCode] VARCHAR(191) NOT NULL,
	FOREIGN KEY([locationBuildingCode]) REFERENCES [Building]([buildingCode]),
	PRIMARY KEY([workspaceId],[workspaceType])
);

CREATE TABLE [Employee] (
	[empNo] VARCHAR(191) NOT NULL,
	[firstName] VARCHAR(191) NOT NULL,
	[lastName] VARCHAR(191) NOT NULL,
	[birthDate] DATE NOT NULL,
	[gender] VARCHAR(191) NOT NULL,
	[hireDate] DATE NOT NULL,
	[departmentDeptNo] VARCHAR(191) NOT NULL,
	[departmentDeptName] VARCHAR(191) NOT NULL,
	FOREIGN KEY([departmentDeptNo], [departmentDeptName]) REFERENCES [Department]([deptNo], [deptName]),
	[workspaceWorkspaceId] VARCHAR(191) NOT NULL,
	[workspaceWorkspaceType] VARCHAR(191) NOT NULL,
	FOREIGN KEY([workspaceWorkspaceId], [workspaceWorkspaceType]) REFERENCES [Workspace]([workspaceId], [workspaceType]),
	PRIMARY KEY([empNo],[firstName])
);


CREATE INDEX [idx_workspace_locationbuildingcode] ON [Workspace] ([locationBuildingCode]);
CREATE INDEX [idx_employee_departmentdeptno_departmentdeptname] ON [Employee] ([departmentDeptNo], [departmentDeptName]);
CREATE INDEX [idx_employee_workspaceworkspaceid_workspaceworkspacetype] ON [Employee] ([workspaceWorkspaceId], [workspaceWorkspaceType]);
