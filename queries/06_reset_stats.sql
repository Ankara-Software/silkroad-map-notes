-- Shard database. Gives all stat points back. Log the character out first.
-- A character starts with 20 and 20 and gets 1 and 1 and 3 free points with every level.
SET NOCOUNT ON;
DECLARE @character varchar(64);
SET @character = 'CharacterName';

UPDATE dbo._Char
SET Strength = CONVERT(int, MaxLevel) + 19, Intellect = CONVERT(int, MaxLevel) + 19, RemainStatPoint = (CONVERT(int, MaxLevel) - 1) * 3
OUTPUT inserted.CharName16, deleted.Strength AS StrBefore, deleted.Intellect AS IntBefore, inserted.Strength AS StrNow, inserted.Intellect AS IntNow, inserted.RemainStatPoint AS FreePoints
WHERE CharName16 = @character AND CharID > 0 AND Deleted = 0;

IF @@ROWCOUNT = 0
    RAISERROR('Nothing changed: no such character.', 16, 1);
