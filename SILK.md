# Silk in the vSRO database

Checked on the databases of a real vSRO 1.188 server (compatibility level 100) on SQL Server 2008 R2 and 2019.

- Table `SRO_VT_ACCOUNT.dbo.SK_Silk`: `JID`, `silk_own`, `silk_gift`, `silk_point`.
- From a character name to the account: `SRO_VT_SHARD.dbo._Char` (`CharName16` to `CharID`), then `_User` (`CharID` to `UserJID`).
- `UPDATE ... SET silk_own = silk_own + 100` changes nothing for an account without a row, and new accounts have none.
- The table had no key in the database we checked. A careless `INSERT` makes a second row for the same account.

One way that is safe for both cases, inside a transaction (`SET XACT_ABORT ON` first):

```sql
BEGIN TRANSACTION;
UPDATE dbo.SK_Silk WITH (TABLOCKX) SET silk_own = silk_own + @amount WHERE JID = @jid;
IF @@ROWCOUNT = 0
    INSERT INTO dbo.SK_Silk (JID, silk_own, silk_gift, silk_point) VALUES (@jid, @amount, 0, 0);
COMMIT;
```

Tried on SQL Server 2019 with 40 connections and 200 bookings for five new accounts at the same time: no error, one row per account, every amount right. The often recommended `WITH (UPDLOCK, SERIALIZABLE)` failed here with a deadlock in 198 of 200 bookings, because the table has no key. The lock covers the whole table, so keep the transaction as short as this one.

Give every tool its own login with rights on these tables only. A program that connects as `sa` can read the password hashes of your players.

Not checked: the moment at which a running game shows the new silk. More: [silk per hour, wheel and codes](https://srofilter.com/en/guides/vsro-silk-system/).
