USE [SRO_VT_SHARD];
GO
IF OBJECT_ID(N'dbo._StarterKit', N'U') IS NULL
    CREATE TABLE [dbo].[_StarterKit] (
        [ID] int IDENTITY(1, 1) NOT NULL PRIMARY KEY,
        [Race] tinyint NOT NULL,
        [Gender] tinyint NOT NULL,
        [CodeName] varchar(128) NOT NULL,
        [Amount] int NOT NULL,
        [PlusLevel] tinyint NOT NULL DEFAULT 0
    );
GO
IF OBJECT_ID(N'dbo._StarterKitGiven', N'U') IS NULL
    CREATE TABLE [dbo].[_StarterKitGiven] (
        [CharID] int NOT NULL PRIMARY KEY,
        [UserJID] int NOT NULL,
        [GivenAt] datetime NOT NULL,
        [Problems] varchar(1000) NOT NULL
    );
GO
IF OBJECT_ID(N'dbo._GiveStarterKit', N'P') IS NULL
    EXEC (N'CREATE PROCEDURE [dbo].[_GiveStarterKit] @CharName varchar(64) AS RETURN 0;');
GO
ALTER PROCEDURE [dbo].[_GiveStarterKit]
    @CharName varchar(64)
AS
SET NOCOUNT ON;

DECLARE @KitsPerAccount int;
SET @KitsPerAccount = 4;

DECLARE @CharID int, @UserJID int, @Race tinyint, @Gender tinyint, @Problems varchar(1000);
SET @Problems = '';

BEGIN TRY
    SELECT @CharID = c.CharID, @UserJID = u.UserJID, @Race = o.Country, @Gender = r.CharGender
    FROM dbo._Char c
    JOIN dbo._User u ON u.CharID = c.CharID
    JOIN dbo._RefObjCommon o ON o.ID = c.RefObjID
    JOIN dbo._RefObjChar r ON r.ID = o.Link
    WHERE c.CharName16 = @CharName;

    IF @CharID IS NULL RETURN -1;

    INSERT INTO dbo._StarterKitGiven (CharID, UserJID, GivenAt, Problems)
    SELECT @CharID, @UserJID, GETDATE(), ''
    WHERE NOT EXISTS (SELECT 1 FROM dbo._StarterKitGiven WITH (UPDLOCK, HOLDLOCK) WHERE CharID = @CharID)
      AND (SELECT COUNT(*) FROM dbo._StarterKitGiven WHERE UserJID = @UserJID) < @KitsPerAccount;
    IF @@ROWCOUNT = 0 RETURN -2;

    DECLARE @CodeName varchar(128), @Amount int, @PlusLevel int, @Answer int;
    DECLARE kit CURSOR LOCAL FAST_FORWARD FOR
        SELECT CodeName, Amount, PlusLevel FROM dbo._StarterKit
        WHERE Race IN (@Race, 3) AND Gender IN (@Gender, 2)
        ORDER BY ID;
    OPEN kit;
    FETCH NEXT FROM kit INTO @CodeName, @Amount, @PlusLevel;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @CodeName = 'GOLD'
            UPDATE dbo._Char SET RemainGold = RemainGold + @Amount WHERE CharID = @CharID;
        ELSE IF @CodeName = 'SKILL_POINTS'
            UPDATE dbo._Char SET RemainSkillPoint = RemainSkillPoint + @Amount WHERE CharID = @CharID;
        ELSE
        BEGIN
            SET @Answer = 0;
            EXEC @Answer = dbo._ADD_ITEM_EXTERN @CharName, @CodeName, @Amount, @PlusLevel;
            IF @Answer <> 1
                SET @Problems = LEFT(@Problems + @CodeName + ' (' + CAST(@Answer AS varchar(10)) + ') ', 1000);
        END
        FETCH NEXT FROM kit INTO @CodeName, @Amount, @PlusLevel;
    END
    CLOSE kit;
    DEALLOCATE kit;

    IF @Problems <> '' UPDATE dbo._StarterKitGiven SET Problems = @Problems WHERE CharID = @CharID;
    RETURN 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> -1
        UPDATE dbo._StarterKitGiven
        SET Problems = LEFT(@Problems + ISNULL(@CodeName, '') + ': ' + ERROR_MESSAGE(), 1000)
        WHERE CharID = @CharID;
    RETURN -3;
END CATCH
GO
