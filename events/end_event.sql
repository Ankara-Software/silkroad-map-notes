-- Ends one event and puts the old values back. A value that somebody changed in the meantime is left alone and shown.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @event varchar(32);
SET @event = 'unique_weekend';
IF NOT EXISTS (SELECT 1 FROM dbo.EVENT_NestBackup WHERE EventName = @event)
BEGIN
    RAISERROR('This event is not running.', 16, 1);
    RETURN;
END

BEGIN TRANSACTION;
UPDATE n SET dwDelayTimeMin = b.OldValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwDelayTimeMin' AND b.NewValue = n.dwDelayTimeMin;
UPDATE n SET dwDelayTimeMax = b.OldValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwDelayTimeMax' AND b.NewValue = n.dwDelayTimeMax;
UPDATE n SET nChampionGenPercentage = b.OldValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'nChampionGenPercentage' AND b.NewValue = n.nChampionGenPercentage;
UPDATE n SET dwMaxTotalCount = b.OldValue
FROM dbo.Tab_RefNest n JOIN dbo.EVENT_NestBackup b ON b.dwNestID = n.dwNestID AND b.EventName = @event AND b.Field = 'dwMaxTotalCount' AND b.NewValue = n.dwMaxTotalCount;

SELECT b.dwNestID, b.Field, b.OldValue AS BeforeTheEvent, v.Now AS LeftAsItIs
FROM dbo.EVENT_NestBackup b
JOIN dbo.Tab_RefNest n ON n.dwNestID = b.dwNestID
CROSS APPLY (SELECT CASE b.Field WHEN 'dwDelayTimeMin' THEN n.dwDelayTimeMin WHEN 'dwDelayTimeMax' THEN n.dwDelayTimeMax
                                 WHEN 'nChampionGenPercentage' THEN n.nChampionGenPercentage ELSE n.dwMaxTotalCount END AS Now) v
WHERE b.EventName = @event AND v.Now <> b.OldValue;

DELETE FROM dbo.EVENT_NestBackup WHERE EventName = @event;
COMMIT TRANSACTION;
SELECT @event AS Ended;
