# Ten SQL queries for a vSRO 1.188 database

| Query | Database | What it does |
|---|---|---|
| [01_find_character.sql](01_find_character.sql) | shard | whose character is this, and which others does the account have |
| [02_give_gold.sql](02_give_gold.sql) | shard | gives or takes gold, never below zero |
| [03_give_item.sql](03_give_item.sql) | shard | gives an item through the game's own procedure |
| [04_find_item_code.sql](04_find_item_code.sql) | shard | finds the code of an item |
| [05_back_to_town.sql](05_back_to_town.sql) | shard | frees a stuck character |
| [06_reset_stats.sql](06_reset_stats.sql) | shard | gives all stat points back |
| [07_give_skill_points.sql](07_give_skill_points.sql) | shard | gives skill points |
| [08_game_master.sql](08_game_master.sql) | account | makes or removes a game master and lists all of them |
| [09_block_account.sql](09_block_account.sql) | account | blocks the login for some hours, or lifts the block |
| [10_watch_the_economy.sql](10_watch_the_economy.sql) | shard | richest characters, highest plus, copied items |

Change the name at the top, run. Log the character out first: the GameServer keeps its own copy while somebody plays.

## What we checked

Every query ran on the databases of a real vSRO 1.188 server (SQL Server 2019, compatibility level 100) on our own test characters: once with a name that exists, once with one that does not. The second case changes nothing and says so. Everything ran inside a transaction that was rolled back; the tables were the same afterwards.

- Stat points: 20 and 20 at level 1, then 1, 1 and 3 free points with each level. This was right for 2,118 of 2,123 living characters; the other five had been edited by hand.
- Items: a row put into `_Items` by hand has no serial number and no free slot. The procedure `_ADD_ITEM_EXTERN` takes care of both and limits the plus to 12.
- Block: the login procedure looks for type 1 in `_BlockedUser` between `timeBegin` and `timeEnd`, nothing else.

**Not checked:** the result in a running game. Other packages can have other names and columns; then a query stops with an error. Make a backup first.

With a copy button, in nine languages: [vSRO SQL queries](https://srofilter.com/en/guides/vsro-sql-queries/). For silk see [SILK.md](../SILK.md).

Queries: public domain (CC0).
