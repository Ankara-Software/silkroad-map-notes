-- Shard database. Finds the code of an item. Reads only.
DECLARE @part varchar(64);
SET @part = 'HP_POTION';

SELECT TOP 50 o.ID, o.CodeName128, o.NameStrID128, i.MaxStack, o.Service
FROM dbo._RefObjCommon o
JOIN dbo._RefObjItem i ON i.ID = o.Link
WHERE o.TypeID1 = 3 AND o.CodeName128 LIKE '%' + REPLACE(@part, '_', '[_]') + '%'
ORDER BY o.CodeName128;
