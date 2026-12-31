-- Shard database. Three lists for a weekly look. Reads only; run it at a quiet hour.
SELECT TOP 20 CharName16 AS Richest, CurLevel, RemainGold
FROM dbo._Char WHERE CharID > 0 AND Deleted = 0 ORDER BY RemainGold DESC;

SELECT TOP 20 o.CodeName128 AS HighestPlus, t.OptLevel AS Plus, c.CharName16 AS Owner
FROM dbo._Items t
JOIN dbo._Inventory i ON i.ItemID = t.ID64
JOIN dbo._Char c ON c.CharID = i.CharID
JOIN dbo._RefObjCommon o ON o.ID = t.RefItemID
WHERE t.ID64 > 0 AND c.CharID > 0 AND o.TypeID1 = 3 AND o.TypeID2 = 1
ORDER BY t.OptLevel DESC;

SELECT t.Serial64 AS CopiedItem, COUNT(*) AS Copies, MIN(o.CodeName128) AS Item
FROM dbo._Items t
JOIN dbo._RefObjCommon o ON o.ID = t.RefItemID
WHERE t.Serial64 <> 0
GROUP BY t.Serial64
HAVING COUNT(*) > 1
ORDER BY COUNT(*) DESC;
