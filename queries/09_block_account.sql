-- Account database. Type 1 is the entry the login itself looks at. @hours = 0 lifts the block.
-- A player who is online stays online until the next login.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @account varchar(128), @hours int, @reason varchar(512), @jid int, @from datetime, @until datetime;
SELECT @account = 'AccountName', @hours = 72, @reason = 'Reason', @from = GETDATE();
SET @until = DATEADD(hour, @hours, @from);
SELECT @jid = JID FROM dbo.TB_User WHERE StrUserID = @account;
IF @jid IS NULL
BEGIN
    RAISERROR('No such account.', 16, 1);
    RETURN;
END

BEGIN TRANSACTION;
DELETE FROM dbo._BlockedUser WHERE UserJID = @jid AND Type = 1;
IF @hours > 0
BEGIN
    INSERT INTO dbo._Punishment (UserJID, Type, Executor, Shard, CharName, CharInfo, PosInfo, Guide, Description, RaiseTime, BlockStartTime, BlockEndTime, PunishTime, Status)
    VALUES (@jid, 1, 'owner', 0, '', '', '', @reason, @reason, @from, @from, @until, @from, 0);
    INSERT INTO dbo._BlockedUser (UserJID, UserID, Type, SerialNo, timeBegin, timeEnd)
    VALUES (@jid, @account, 1, SCOPE_IDENTITY(), @from, @until);
END
COMMIT TRANSACTION;

SELECT UserID, timeBegin, timeEnd FROM dbo._BlockedUser WHERE Type = 1 AND timeEnd > GETDATE();
