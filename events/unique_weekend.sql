-- Uniques come back twice as often. @speed 2 halves the waiting time, 4 quarters it.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @event varchar(32);
SET @event = 'unique_weekend';
IF EXISTS (SELECT 1 FROM dbo.EVENT_NestBackup WHERE EventName = @event)
BEGIN
    RAISERROR('This event is already running. End it first with end_event.sql.', 16, 1);
    RETURN;
END
DECLARE @speed int;
SET @speed = 2;

BEGIN TRANSACTION;
INSERT INTO dbo.EVENT_NestBackup (EventName, dwNestID, Field, OldValue, NewValue)
SELECT @event, n.dwNestID, f.Field,
       CASE f.Field WHEN 'dwDelayTimeMin' THEN n.dwDelayTimeMin ELSE n.dwDelayTimeMax END,
       CASE f.Field WHEN 'dwDelayTimeMin' THEN n.dwDelayTimeMin ELSE n.dwDelayTimeMax END / @speed
FROM dbo.Tab_RefNest n
JOIN dbo.Tab_RefTactics t ON t.dwTacticsID = n.dwTacticsID
JOIN dbo._RefObjCommon o ON o.ID = t.dwObjID
CROSS JOIN (SELECT 'dwDelayTimeMin' AS Field UNION ALL SELECT 'dwDelayTimeMax') f
WHERE o.Rarity = 3 AND n.btRespawn = 1 AND n.dwDelayTimeMin >= 600;

UPDATE n SET dwDelayTimeMin = b.NewValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwDelayTimeMin';
UPDATE n SET dwDelayTimeMax = b.NewValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwDelayTimeMax';
COMMIT TRANSACTION;
SELECT EventName, COUNT(DISTINCT dwNestID) AS SpawnPoints, MIN(OldValue) AS SmallestOld, MAX(NewValue) AS LargestNew
FROM dbo.EVENT_NestBackup WHERE EventName = @event GROUP BY EventName;
