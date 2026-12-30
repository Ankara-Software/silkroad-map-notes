-- More monsters for a level range. Uniques stay as they are, and so do hives with a common limit.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @event varchar(32);
SET @event = 'more_monsters';
IF EXISTS (SELECT 1 FROM dbo.EVENT_NestBackup WHERE EventName = @event)
BEGIN
    RAISERROR('This event is already running. End it first with end_event.sql.', 16, 1);
    RETURN;
END
DECLARE @from_level int, @to_level int, @percent int;
SELECT @from_level = 1, @to_level = 40, @percent = 50;

BEGIN TRANSACTION;
INSERT INTO dbo.EVENT_NestBackup (EventName, dwNestID, Field, OldValue, NewValue)
SELECT @event, n.dwNestID, 'dwMaxTotalCount', n.dwMaxTotalCount, n.dwMaxTotalCount + CEILING(n.dwMaxTotalCount * @percent / 100.0)
FROM dbo.Tab_RefNest n
JOIN dbo.Tab_RefHive h ON h.dwHiveID = n.dwHiveID
JOIN dbo.Tab_RefTactics t ON t.dwTacticsID = n.dwTacticsID
JOIN dbo._RefObjCommon o ON o.ID = t.dwObjID
JOIN dbo._RefObjChar c ON c.ID = o.Link
WHERE o.TypeID1 = 1 AND o.TypeID2 = 2 AND o.TypeID3 = 1 AND o.Rarity <> 3
  AND h.dwOverwriteMaxTotalCount = 0 AND n.btRespawn = 1 AND n.dwMaxTotalCount > 0
  AND c.Lvl BETWEEN @from_level AND @to_level;

UPDATE n SET dwMaxTotalCount = b.NewValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwMaxTotalCount';
COMMIT TRANSACTION;
SELECT EventName, COUNT(DISTINCT dwNestID) AS SpawnPoints, MIN(OldValue) AS SmallestOld, MAX(NewValue) AS LargestNew
FROM dbo.EVENT_NestBackup WHERE EventName = @event GROUP BY EventName;
