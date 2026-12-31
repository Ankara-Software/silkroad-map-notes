# Starter items for new characters on vSRO 1.188

Every new character gets the items, gold and skill points you list, by race and gender, once.

| File | What it does |
|---|---|
| [1_install.sql](1_install.sql) | two tables and the procedure `_GiveStarterKit`; changes nothing in the game's own tables |
| [2_contents.sql](2_contents.sql) | your list. It says for every row whether the item code exists and how many fit in one stack |
| [3_line.sql](3_line.sql) | the one line that belongs into the game's procedure `_AddNewChar` |
| [4_check.sql](4_check.sql) | the last 50 characters that got the kit, and what went wrong |
| [5_remove.sql](5_remove.sql) | takes everything out again; refuses while the line is still in `_AddNewChar` |

In the list `Race` is 0 for Chinese, 1 for European, 3 for both. `Gender` is 0 for women, 1 for men, 2 for both. `GOLD` and `SKILL_POINTS` are special names, everything else is a code from `_RefObjCommon`.

In SQL Server Management Studio: SRO_VT_SHARD, Programmability, Stored Procedures, right click on `_AddNewChar`, Modify. Put the line between the last `COMMIT TRANSACTION` and `RETURN @NewCharID`, then F5. Save the old text first.

## Why after the COMMIT

Many packages call `_ADD_ITEM_EXTERN` inside the transaction of `_AddNewChar`. Outside of it a problem with the kit cannot take the new character with it.

## What we checked

On the database of a real vSRO 1.188 server (SQL Server 2019, compatibility level 100), inside a transaction that was rolled back:

- A Chinese man and a European woman were created with the game's own procedure. Each got the common items and only the weapon of the own race, 100,000 gold and 5,000 skill points.
- The second call for the same character answers -2 and gives nothing. An unknown name answers -1.
- One account gets at most four kits (`@KitsPerAccount` at the top of the procedure), also after deleting characters. The fifth call answered -2. Without this limit somebody creates and deletes characters for the gold.
- An error inside (we forced an overflow) answers -3 and is written into `Problems`; the character stays.
- A code that does not exist lands in `Problems`; the other items arrive.
- With the line in `_AddNewChar` a new character has the kit at once. After the rollback the procedure and all counts were as before.

**Not checked:** the character in a running game.

Weapons and armour arrive in the bag, not on the body. A new bag has 32 free slots.

Files: public domain (CC0).
