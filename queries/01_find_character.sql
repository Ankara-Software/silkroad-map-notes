-- Shard database. Whose character is this, and which other characters does the account have? Reads only.
DECLARE @character varchar(64);
SET @character = 'CharacterName';

SELECT a.JID, a.StrUserID AS Account, c.CharID, c.CharName16 AS Character, c.CurLevel, c.RemainGold, c.LastLogout, c.Deleted
FROM dbo._User own
JOIN dbo._Char wanted ON wanted.CharID = own.CharID AND wanted.CharName16 = @character
JOIN dbo._User alt ON alt.UserJID = own.UserJID
JOIN dbo._Char c ON c.CharID = alt.CharID
JOIN SRO_VT_ACCOUNT.dbo.TB_User a ON a.JID = own.UserJID
ORDER BY c.CurLevel DESC;
