USE [SRO_VT_SHARD];
GO
IF EXISTS (SELECT 1 FROM sys.sql_modules WHERE object_id = OBJECT_ID(N'dbo._AddNewChar') AND definition LIKE N'%[_]GiveStarterKit%')
    PRINT 'Take the line with _GiveStarterKit out of _AddNewChar first, then run this file again. Nothing was removed.';
ELSE
BEGIN
    IF OBJECT_ID(N'dbo._GiveStarterKit', N'P') IS NOT NULL DROP PROCEDURE [dbo].[_GiveStarterKit];
    IF OBJECT_ID(N'dbo._StarterKit', N'U') IS NOT NULL DROP TABLE [dbo].[_StarterKit];
    IF OBJECT_ID(N'dbo._StarterKitGiven', N'U') IS NOT NULL DROP TABLE [dbo].[_StarterKitGiven];
    PRINT 'Removed. Characters keep what they were given.';
END
GO
