-- Run once in the shard database (usually SRO_VT_SHARD). Creates the table that remembers the old values.
IF OBJECT_ID(N'dbo.EVENT_NestBackup', N'U') IS NULL
    CREATE TABLE dbo.EVENT_NestBackup (
        EventName varchar(32) NOT NULL,
        dwNestID int NOT NULL,
        Field varchar(32) NOT NULL,
        OldValue int NOT NULL,
        NewValue int NOT NULL,
        StartedAt datetime NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT PK_EVENT_NestBackup PRIMARY KEY (EventName, dwNestID, Field)
    );
GO
