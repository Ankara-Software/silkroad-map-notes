USE [SRO_VT_SHARD];
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DELETE FROM dbo._StarterKit;

INSERT INTO dbo._StarterKit (Race, Gender, CodeName, Amount, PlusLevel)
SELECT 3, 2, 'GOLD', 100000, 0 UNION ALL
SELECT 3, 2, 'SKILL_POINTS', 5000, 0 UNION ALL
SELECT 3, 2, 'ITEM_ETC_HP_POTION_03', 100, 0 UNION ALL
SELECT 3, 2, 'ITEM_ETC_HP_POTION_03', 100, 0 UNION ALL
SELECT 3, 2, 'ITEM_ETC_MP_POTION_03', 100, 0 UNION ALL
SELECT 3, 2, 'ITEM_ETC_SCROLL_RETURN_02', 20, 0 UNION ALL
SELECT 3, 2, 'ITEM_ETC_SPEED_UP_BASIC', 10, 0 UNION ALL
SELECT 0, 2, 'ITEM_CH_SWORD_01_A', 1, 5 UNION ALL
SELECT 1, 2, 'ITEM_EU_DAGGER_01_A', 1, 5;
COMMIT TRANSACTION;

SELECT k.ID, k.CodeName, k.Amount, k.PlusLevel,
    CASE
        WHEN k.CodeName IN ('GOLD', 'SKILL_POINTS') THEN 'ok'
        WHEN c.ID IS NULL THEN 'UNKNOWN CODE'
        WHEN c.Service = 0 THEN 'SWITCHED OFF IN _RefObjCommon'
        WHEN c.TypeID2 = 3 AND k.Amount > i.MaxStack THEN 'one stack holds ' + CAST(i.MaxStack AS varchar(10)) + ', add more rows'
        ELSE 'ok'
    END AS Verdict
FROM dbo._StarterKit k
LEFT JOIN dbo._RefObjCommon c ON c.CodeName128 = k.CodeName
LEFT JOIN dbo._RefObjItem i ON i.ID = c.Link
ORDER BY k.ID;
GO
