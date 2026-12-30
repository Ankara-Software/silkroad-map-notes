# Event scripts for vSRO, with a way back

Three events for a weekend, written as plain T-SQL for the shard database. Each one remembers the old values in its own table, and `end_event.sql` puts them back.

| Script | What changes | On the database we used |
|---|---|---|
| `unique_weekend.sql` | uniques come back twice as often | 76 spawn points |
| `champion_day.sql` | champion chance 30 percent where it was 1 to 20 | 11,462 spawn points |
| `more_monsters.sql` | half as many monsters again, for levels 1 to 40 | 5,865 spawn points |

## How to use them

1. Back up the shard database. The scripts have a way back, but a backup has more.
2. Run `0_install.sql` once.
3. Change the numbers at the top of an event script if you like, then run it.
4. Restart the GameServer.
5. After the event set `@event` in `end_event.sql` to the name of the script without `.sql`, run it and restart again.

An event that is already running is refused, so values cannot be doubled twice. If somebody changes a value while the event runs, that value is left alone and listed at the end.

## What we checked

On the shard database of a real vSRO 1.188 server (16,800 spawn points, compatibility level 100, SQL Server 2019) all three events were started together, started a second time (refused) and ended in another order. The checksum over the whole table was the same as before.

**Not checked:** the effect in the running game. More monsters cost the GameServer more work; try your numbers on a test server first.

Some databases have other column names or no `Tab_RefNest`. The scripts stop with an error then and change nothing.

To pick single spawn points on the map instead of all at once: [SRO Studio](https://srofilter.com/en/studio/), free, in the browser. How the three spawn tables work together: [monster spawns in vSRO](https://srofilter.com/en/guides/add-monster-spawn/).

Scripts: public domain (CC0).
