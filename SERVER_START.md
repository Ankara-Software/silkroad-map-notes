# Starting a vSRO 1.188 server: messages and what they mean

Met on 26 December 2026 while starting a 2019 server package from zero on Windows Server 2022. Other packages can behave differently. We do not distribute server files.

| You see | Program | Reason | Fix |
|---|---|---|---|
| exit code `3221225477` right after the start | GlobalManager | data execution prevention | `bcdedit /set nx OptIn`, restart |
| no certificate | GameServer | addresses differ between `server.cfg`, `ServiceManager.cfg` and `srNodeType.ini` | same address in all three, run `Convert.exe`, use the new `packt.dat` |
| `Load Fail(NavMesh Obj)` | GameServer | `Data\prim\mesh` or `Data\compound` is missing | copy both beside `navmesh`, `res`, `dungeon` |
| shard never ready | ShardManager | waits for a FarmManager that is not there | point its row in `srNodeData.ini` to GlobalManager, correct `srNodeLink.ini` |
| start service refused | admin tool | a neighbour in `srNodeLink.ini` is not connected | remove links to servers you do not run, correct `count=`, build `packt.dat` |
| refused at the version check | GatewayServer | not in service yet; only `_PrivilegedIP` may enter | put it into service |
| `A102 02 04` with the right password | GatewayServer | no agent in service | ShardManager, GameServer, AgentServer, GatewayServer into service |
| `Failed to getting silk data`, `AQ Failed! Log out!!` | GameServer | the page behind `BILLING_SERVER_URL` is missing or has the wrong format | the answer starts with `1:` and ends with a signature |

The GameServer needed 85 seconds to load. Read the window of each program first; it says more than the log files.

The whole setup in the right order: [setting up a vSRO server](https://srofilter.com/en/guides/vsro-server-setup/).

In more words, in nine languages: [vSRO server will not start](https://srofilter.com/en/guides/vsro-server-errors/).

## After it runs: where the real address leaks

1. `divisioninfo.txt` in `Media.pk2`
2. the login answer `0xA102` (address of the agent)
3. the patch answer `0xA100` (address of the DownloadServer), sent only to clients that are out of date, so it is easy to miss
4. the ping answer `0xA106`: one address per server farm, given to every client at the server list, without a password
5. DNS records and mail headers, when the website runs on the same machine

Points 3 and 4 can be asked without an account: [address check](https://srofilter.com/en/address-check/), free, in the browser. It says whether another address is named and never shows it.

Test: `netstat -nb` on the PC of a player, during a patch, at the login and in the game. More: [hide the server address](https://srofilter.com/en/guides/hide-server-ip/).
