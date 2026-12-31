-- Shard database. Log the character out first.
SET NOCOUNT ON;
DECLARE @character varchar(64), @points int;
SELECT @character = 'CharacterName', @points = 100000;

UPDATE dbo._Char
SET RemainSkillPoint = RemainSkillPoint + @points
OUTPUT inserted.CharName16, deleted.RemainSkillPoint AS Before, inserted.RemainSkillPoint AS After
WHERE CharName16 = @character AND CharID > 0 AND Deleted = 0 AND CONVERT(bigint, RemainSkillPoint) + @points BETWEEN 0 AND 2147483647;

IF @@ROWCOUNT = 0
    RAISERROR('Nothing changed: no such character, or the number does not fit.', 16, 1);
