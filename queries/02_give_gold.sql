-- Shard database. Log the character out first. A negative amount takes gold away, never below zero.
SET NOCOUNT ON;
DECLARE @character varchar(64), @amount bigint;
SELECT @character = 'CharacterName', @amount = 1000000;

UPDATE dbo._Char
SET RemainGold = RemainGold + @amount
OUTPUT inserted.CharName16, deleted.RemainGold AS Before, inserted.RemainGold AS After
WHERE CharName16 = @character AND CharID > 0 AND Deleted = 0 AND RemainGold + @amount >= 0;

IF @@ROWCOUNT = 0
    RAISERROR('Nothing changed: no such character, or not enough gold.', 16, 1);
