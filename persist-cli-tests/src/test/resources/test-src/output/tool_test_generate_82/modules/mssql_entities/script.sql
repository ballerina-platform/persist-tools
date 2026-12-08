-- AUTO-GENERATED FILE.

-- This file is an auto-generated file by Ballerina persistence layer for model.
-- Please verify the generated scripts and execute them against the target DB server.

DROP TABLE IF EXISTS [Car];
DROP TABLE IF EXISTS [User];

CREATE TABLE [User] (
	[id] INT NOT NULL,
	[nic] VARCHAR(191) NOT NULL,
	[name] VARCHAR(191) NOT NULL,
	[gender] VARCHAR(6) CHECK ([gender] IN ('MALE', 'FEMALE')) NOT NULL,
	[salary] DECIMAL(38,30),
	PRIMARY KEY([id],[nic])
);

CREATE TABLE [Car] (
	[id] INT NOT NULL,
	[name] VARCHAR(191) NOT NULL,
	[model] VARCHAR(191) NOT NULL,
	[ownerId] INT NOT NULL,
	[OWNER_NIC] VARCHAR(191) NOT NULL,
	FOREIGN KEY([ownerId], [OWNER_NIC]) REFERENCES [User]([id], [nic]),
	PRIMARY KEY([id])
);


CREATE INDEX [ownerId] ON [Car] ([ownerId]);
CREATE INDEX [ownerNic] ON [Car] ([OWNER_NIC]);
CREATE INDEX [idx_car_ownerid_owner_nic] ON [Car] ([ownerId], [OWNER_NIC]);
