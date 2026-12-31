-- Shard database. Log the character out first. Uses the procedure the game brings along.
-- Equipment: @plus is 0 to 12, @count is ignored. Other items: @count, at most one stack; 0 means a full stack.
SET NOCOUNT ON;
DECLARE @character varchar(64), @item varchar(128), @count int, @plus int, @answer int;
SELECT @character = 'CharacterName', @item = 'ITEM_ETC_HP_POTION_01', @count = 100, @plus = 0;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC @answer = dbo._ADD_ITEM_EXTERN @character, @item, @count, @plus;
    IF @answer <> 1
        RAISERROR('The item was not given.', 16, 1);
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    DECLARE @reason nvarchar(2000);
    SET @reason = ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    RAISERROR(@reason, 16, 1);
    RETURN;
END CATCH

SELECT i.Slot, o.CodeName128, t.OptLevel AS Plus, t.Data AS CountOrDurability
FROM dbo._Char c
JOIN dbo._Inventory i ON i.CharID = c.CharID
JOIN dbo._Items t ON t.ID64 = i.ItemID
JOIN dbo._RefObjCommon o ON o.ID = t.RefItemID
WHERE c.CharName16 = @character AND o.CodeName128 = @item;
