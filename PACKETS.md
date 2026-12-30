# vSRO 1.188 packet numbers

80 numbers from the protocol library of our filter. On 26 December 2026 the filter stood in front of a real vSRO 1.188 server while 40 test accounts logged in, walked and chatted through it. The list is not complete; modified servers and other versions use further numbers. The names are ours.

## How to read a number

- `0x6...` and `0x7...` are sent by the client, the answers are `0xA...` and `0xB...` with the same last three digits: `0x7021` asks to walk, `0xB021` says where to.
- Most `0x3...` numbers are sent by the server without being asked. `0x3012`, `0x34B6` and `0x34C5` are the client saying that it has finished loading.
- Login order: `0x6100` version, `0x6101` server list, `0x6102` login, answer `0xA102` with the address of the agent and a one-time number, then `0x6103` on the agent.
- `0x6103` ends with six bytes: the number of the first network card of the player, after token, account, password and locale. Tools use it as a limit per computer. It is a fence, not a wall: some computers report zeros, multi-client loaders send random bytes, and virtual cards (VMware, VirtualBox, Windows loopback) carry the same number on every computer, so a limit must skip those. The answer `0xA103` `02 05` tells the client that a limit was reached. Layout from the public [packet documentation](https://www.elitepvpers.com/forum/sro-coding-corner/3034938-release-silkroad-packet-documentation.html); our filter reads it since 0.8.1.
- `0x7010` carries game master commands. An ordinary client has no reason to send it.

Closing a number closes it for everybody: without `0x7150` no alchemy, without `0x7081` no exchange, without `0x70B1` no stalls.

| Number | Name | Sent by | Where |
|---|---|---|---|
| `0x2001` | IDENTIFY | both | gateway and agent |
| `0x2002` | PING | both | gateway and agent |
| `0x2113` | CLIENT_XTRAP_RESPONSE | client | agent |
| `0x2114` | CLIENT_ICON_REQUEST | client | agent |
| `0x2322` | SERVER_CAPTCHA_CHALLENGE | server | gateway |
| `0x300A` | SERVER_LOGOUT_SUCCESS | server | agent |
| `0x300C` | SERVER_GENERAL_NOTICE | server | agent |
| `0x3011` | SERVER_CHAR_DIE | server | agent |
| `0x3012` | CLIENT_LOADING_COMPLETE | client | agent |
| `0x3013` | SERVER_CHAR_DATA | server | agent |
| `0x3015` | SERVER_SPAWN_SINGLE | server | agent |
| `0x3016` | SERVER_DESPAWN_SINGLE | server | agent |
| `0x3017` | SERVER_SPAWN_GROUP_BEGIN | server | agent |
| `0x3018` | SERVER_SPAWN_GROUP_END | server | agent |
| `0x3019` | SERVER_SPAWN_GROUP_DATA | server | agent |
| `0x3020` | SERVER_CELESTIAL_POSITION | server | agent |
| `0x3026` | SERVER_CHAT_BROADCAST | server | agent |
| `0x3027` | SERVER_CELESTIAL_UPDATE | server | agent |
| `0x3028` | SERVER_POSITION_UPDATE | server | agent |
| `0x302D` | SERVER_CHAT_RESTRICT | server | agent |
| `0x303D` | SERVER_CHAR_STATS | server | agent |
| `0x304E` | SERVER_CHAR_INFO_UPDATE | server | agent |
| `0x3054` | SERVER_LEVEL_UP | server | agent |
| `0x3056` | SERVER_EXP_UPDATE | server | agent |
| `0x3057` | SERVER_OBJECT_VITALS_UPDATE | server | agent |
| `0x30BF` | SERVER_STATUS_UPDATE | server | agent |
| `0x30D0` | SERVER_SPEED_UPDATE | server | agent |
| `0x34A5` | SERVER_CHAR_DATA_BEGIN | server | agent |
| `0x34A6` | SERVER_CHAR_DATA_END | server | agent |
| `0x34B5` | SERVER_TELEPORT_SUCCESS | server | agent |
| `0x34B6` | CLIENT_TELEPORT_COMPLETE | client | agent |
| `0x34C5` | CLIENT_INGAME_SUCCESS | client | agent |
| `0x3809` | SERVER_WEATHER_UPDATE | server | agent |
| `0x5000` | HANDSHAKE | both | gateway and agent |
| `0x600D` | MASSIVE | both | gateway and agent |
| `0x6100` | CLIENT_PATCH_REQUEST | client | gateway |
| `0x6101` | CLIENT_SERVER_LIST | client | gateway |
| `0x6102` | CLIENT_AUTH_LOGIN | client | gateway |
| `0x6103` | CLIENT_AGENT_AUTH | client | agent |
| `0x6104` | CLIENT_NEWS_REQUEST | client | gateway |
| `0x6106` | CLIENT_SHARD_PING_REQUEST | client | gateway |
| `0x6323` | CLIENT_CAPTCHA | client | gateway |
| `0x7001` | CLIENT_CHAR_SELECT | client | agent |
| `0x7005` | CLIENT_LEAVE_REQUEST | client | agent |
| `0x7006` | CLIENT_LEAVE_CANCEL | client | agent |
| `0x7007` | CLIENT_CHAR_SELECTION | client | agent |
| `0x7010` | CLIENT_GM_COMMAND | client | agent |
| `0x7021` | CLIENT_MOVEMENT | client | agent |
| `0x7023` | CLIENT_STOP_MOVEMENT | client | agent |
| `0x7024` | CLIENT_ANGLE_MOVEMENT | client | agent |
| `0x7025` | CLIENT_CHAT | client | agent |
| `0x7045` | CLIENT_SELECT_OBJECT | client | agent |
| `0x704F` | CLIENT_SIT_TOGGLE | client | agent |
| `0x7081` | CLIENT_EXCHANGE_REQUEST | client | agent |
| `0x70B1` | CLIENT_STALL_CREATE | client | agent |
| `0x70F9` | CLIENT_GUILD_NOTICE | client | agent |
| `0x7150` | CLIENT_ALCHEMY_FUSE | client | agent |
| `0x7158` | CLIENT_SAVE_CONFIG | client | agent |
| `0x7450` | CLIENT_CHAR_RENAME | client | agent |
| `0x7470` | CLIENT_ACADEMY_CREATE | client | agent |
| `0x750E` | CLIENT_CONSIGNMENT_LIST_REQUEST | client | agent |
| `0x9000` | HANDSHAKE_ACCEPT | both | gateway and agent |
| `0xA100` | SERVER_PATCH_RESPONSE | server | gateway |
| `0xA101` | SERVER_LIST_RESPONSE | server | gateway |
| `0xA102` | SERVER_LOGIN_RESPONSE | server | gateway |
| `0xA103` | SERVER_AGENT_AUTH_RESPONSE | server | agent |
| `0xA104` | SERVER_NEWS_RESPONSE | server | gateway |
| `0xA106` | SERVER_SHARD_PING_RESPONSE | server | gateway |
| `0xA323` | SERVER_CAPTCHA_RESPONSE | server | gateway |
| `0xB001` | SERVER_CHAR_SELECT_RESPONSE | server | agent |
| `0xB005` | SERVER_LEAVE_RESPONSE | server | agent |
| `0xB006` | SERVER_LEAVE_CANCEL_RESPONSE | server | agent |
| `0xB007` | SERVER_CHAR_SELECTION_RESPONSE | server | agent |
| `0xB010` | SERVER_GM_COMMAND_RESPONSE | server | agent |
| `0xB021` | SERVER_MOVEMENT | server | agent |
| `0xB023` | SERVER_MOVEMENT_STOP | server | agent |
| `0xB024` | SERVER_ANGLE_CHANGED | server | agent |
| `0xB025` | SERVER_CHAT_RESPONSE | server | agent |
| `0xB045` | SERVER_SELECT_OBJECT_RESPONSE | server | agent |
| `0xB450` | SERVER_CHAR_RENAME_RESPONSE | server | agent |

From the team behind [SRO Filter](https://srofilter.com/en/).

The same table in nine languages: [vSRO opcodes](https://srofilter.com/en/guides/vsro-opcodes/).
