-- Account database. 1 and 1 makes a game master, 3 and 3 an ordinary player again.
SET NOCOUNT ON;
DECLARE @account varchar(128), @is_master bit;
SELECT @account = 'AccountName', @is_master = 1;

UPDATE dbo.TB_User
SET sec_primary = CASE WHEN @is_master = 1 THEN 1 ELSE 3 END, sec_content = CASE WHEN @is_master = 1 THEN 1 ELSE 3 END
OUTPUT inserted.StrUserID, deleted.sec_primary AS Before, inserted.sec_primary AS Now
WHERE StrUserID = @account;

IF @@ROWCOUNT = 0
    RAISERROR('Nothing changed: no such account.', 16, 1);

SELECT JID, StrUserID AS EveryGameMaster FROM dbo.TB_User WHERE sec_primary = 1 AND sec_content = 1;
