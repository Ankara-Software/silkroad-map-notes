# Silkroad Online map and server notes

Rules we measured while building a map editor that writes the same files as the game. The map rules come from comparing our output with the files of a current official client (4,000 regions). The database part comes from public server files and forum threads that agree with each other. Game files are not included.

Maintained by the team behind [SRO Studio](https://srofilter.com/en/studio/), a free editor that runs in the browser.

- [SERVER_START.md](SERVER_START.md): messages while starting a vSRO server and their fixes; where the real address leaks
- [SILK.md](SILK.md): silk in the database, and a booking that is safe when many run at once
- [events/](events/README.md): unique weekend, champion day, more monsters, as T-SQL with a script that puts everything back
- [queries/](queries/README.md): ten tested SQL queries: give an item or gold, free a stuck character, reset stats, game master, block an account, copied items
- [starter-kit/](starter-kit/README.md): items, gold and skill points for new characters, by race and gender, with one line in `_AddNewChar`
- Tools in the browser, nothing is uploaded: [DDJ to PNG and back](https://srofilter.com/en/ddj-converter/), [PK2 editor](https://srofilter.com/en/pk2-viewer/). As a command: [silkroad-ddj](https://github.com/Ankara-Software/silkroad-ddj)
- [PACKETS.md](PACKETS.md): packet numbers of gateway and agent
- below: map files, regions, borders, spawns

## Regions and positions

- Region id = `z * 256 + x`. Jangan is x 168, z 97, so its id is 25000. In the database the id is a signed 16-bit number.
- A region is 1,920 units wide, 6 by 6 blocks of 320 units, 96 by 96 tiles of 20 units.
- The position players see: `X = (region x - 135) * 192 + local x / 10`, `Y = (region z - 92) * 192 + local z / 10`.

## Which files an object goes into

Take the first box after the collision path in the `.bsr` file. For a `.cpd`, take the box around the boxes of all its parts. Turn its four corners by the yaw of the object and put a straight rectangle around them.

- `.o2`: the object is listed in every block this rectangle overlaps, also in the files of neighbouring regions. The copy keeps the position of its home region.
- `.nvm`: the object is listed in every region this rectangle overlaps, if its mesh has a navmesh section. Here the position is shifted into the neighbour.
- Taking every object out and putting it back with these rules gives the original files: 75,217 of 75,217 objects in the `.o2` files, 25,935 of 25,935 in the `.nvm` files.

## Which navmesh cells list an object

The cell is turned into the axes of the object, not the other way round. Turn the four corners of the cell, put a straight rectangle around them, and compare it with the rectangle around the navmesh points of the mesh. For objects turned by 0 or 90 degrees this is a plain overlap test. For other angles a plain test misses about ten percent of the cells, and players walk through the corner of a building.

## Joints between bridge parts

An outline edge of an object navmesh with bit 8 in its flag is a door. In the `.nvm` an object has one link record for every door it has, in the order of the edges; a door without a partner is written as three times -1.

Two doors are joined when their ends meet within 4 units and the middle of the edge lies inside the region of the file. Both objects get a record: index of the partner, edge of the partner, own edge. All 328 records of the client follow this rule, and 186 pairs that meet outside the region are not joined there.

## Borders between regions

Counted over all 1,536,000 border tiles of the 4,000 regions, without one exception:

| Own tile | Tile across the border | In the `.nvm` file |
|---|---|---|
| walkable | walkable | a global edge, in the files of both regions |
| walkable | closed, or no region there | an inner edge with flag 2 and no second cell: a wall |
| closed | any | nothing |

So a region that is copied to a new place cannot keep the borders of its source. The wall of the old neighbour has to be opened too, otherwise players stop at an invisible line.

## Copying a region

Changing file names is not enough. What has to change:

- the region number in every object of the `.o2` and `.nvm` file
- the copies of objects that reach over the edge, in the files of the neighbours, and theirs in the new region. Everything that reaches in is listed in one of the eight files around the place, even when the object stands four regions away
- the borders, by the table above
- the bit in both `mapinfo.mfo` files, in `Map.pk2` and in `Data.pk2\navmesh`
- `minimap\XxZ.ddj`, and the rows in `refregion.txt`, `regioncode.txt` and `regioninfo.txt`
- `_RefRegion` and `_RefInstance_World_Region` in the database. The order of `LinkedRegion_1` to `LinkedRegion_8` differs between public sources, so read it from rows that are already there

We took each of the 4,000 regions out and built it again with these rules: objects, cells, joints and borders were the same as in the client every time. Step by step: [How to add a new map region to vSRO](https://srofilter.com/en/guides/add-map-region/).

## Blocked tiles

A tile is walkable when its cell index is below the number of open cells. The tile flag alone changes nothing for the server. After blocking a tile the cells have to be cut again, and a tile at the border needs the file of the neighbour as well.

## Textures of models

In a `.bmt` file a texture name without a folder lies beside the `.bmt`. A name with a folder starts at the root of `Data.pk2`.

## A lasting monster spawn

Three tables: `Tab_RefTactics` (which monster, how it behaves), `Tab_RefHive` (the group), `Tab_RefNest` (place and time).

- `dwDelayTimeMin` and `dwDelayTimeMax` are seconds.
- `dwOverwriteMaxTotalCount` other than 0 limits all nests of the hive together.
- Some databases have the identity property on these tables and some do not, so a ready-made `SET IDENTITY_INSERT` fails where it is missing. Ask first: `SELECT OBJECTPROPERTY(OBJECT_ID('dbo.Tab_RefHive'), 'TableHasIdentity')`.

Step by step: [How to add a unique or monster spawn in vSRO](https://srofilter.com/en/guides/add-monster-spawn/).

## Client address files

`divisioninfo.txt` in `Media.pk2` is binary: every text has a 32-bit length before it and a zero byte after it. `gateport.txt` is plain text. A wrong length makes the file unreadable for the client.

## What we have not checked

Dungeon files and clients older than the current Turkish one.

Silkroad Online and its files belong to Joymax. This project is not connected to Joymax.

The text of these notes may be used under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Corrections are welcome as issues.
