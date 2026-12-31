-- Shard database. For a character that is stuck or crashes at login. Log it out first.
-- 25000 Jangan, 26265 Donwhang, 23687 Hotan, 26959 Constantinople, 27244 Samarkand.
SET NOCOUNT ON;
DECLARE @character varchar(64), @town smallint;
SELECT @character = 'CharacterName', @town = 25000;

UPDATE c
SET LatestRegion = t.GenRegionID, PosX = t.GenPos_X, PosY = t.GenPos_Y, PosZ = t.GenPos_Z, WorldID = t.GenWorldID
OUTPUT inserted.CharName16, deleted.LatestRegion AS RegionBefore, inserted.LatestRegion AS RegionNow
FROM dbo._Char c
JOIN dbo._RefTeleport t ON t.GenRegionID = @town AND t.CanBeResurrectPos = 1 AND t.Service = 1
WHERE c.CharName16 = @character AND c.CharID > 0 AND c.Deleted = 0;

IF @@ROWCOUNT = 0
    RAISERROR('Nothing changed: no such character or town.', 16, 1);
