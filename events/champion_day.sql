-- Champions appear more often. Only spawn points with the usual chance of 1 to 20 percent change.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @event varchar(32);
SET @event = 'champion_day';
IF EXISTS (SELECT 1 FROM dbo.EVENT_NestBackup WHERE EventName = @event)
BEGIN
    RAISERROR('This event is already running. End it first with end_event.sql.', 16, 1);
    RETURN;
END
DECLARE @chance int;
SET @chance = 30;

BEGIN TRANSACTION;
INSERT INTO dbo.EVENT_NestBackup (EventName, dwNestID, Field, OldValue, NewValue)
SELECT @event, dwNestID, 'nChampionGenPercentage', nChampionGenPercentage, @chance
FROM dbo.Tab_RefNest
WHERE nChampionGenPercentage BETWEEN 1 AND 20;

UPDATE n SET nChampionGenPercentage = b.NewValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'nChampionGenPercentage';
COMMIT TRANSACTION;
SELECT EventName, COUNT(DISTINCT dwNestID) AS SpawnPoints, MIN(OldValue) AS SmallestOld, MAX(NewValue) AS LargestNew
FROM dbo.EVENT_NestBackup WHERE EventName = @event GROUP BY EventName;
