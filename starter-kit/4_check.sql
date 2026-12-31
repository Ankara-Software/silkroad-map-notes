USE [SRO_VT_SHARD];
GO
SELECT TOP 50 c.CharName16, g.GivenAt, g.Problems
FROM dbo._StarterKitGiven g
JOIN dbo._Char c ON c.CharID = g.CharID
ORDER BY g.GivenAt DESC;
GO
