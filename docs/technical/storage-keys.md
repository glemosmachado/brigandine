# Storage and ID registry

Audited 2026-12-13 against `e1fa455` (code identical to `db12ff7`). Reserve here before using a number.

## Player and global storage keys in use

| Range or key | Owner | Source |
|---|---|---|
| 100-120, 303, 1000+level, 1501-4023 | Actions, keys, level doors | header comment in `data-otservbr-global/lib/core/storages.lua` |
| up to ~65017, 150002-150003 | Stock datapack and core quest/system storages | `storages.lua`, `data/libs/core/global_storage.lua` |
| 43200, 112550 | Wheel cooldown, hazard | `src/utils/const.hpp` |
| 72326-840293, 857440-857448 | Literal keys in stock scripts | `get/setStorageValue` calls, `quest_system2.lua` |
| 1000000-2000000 | XML named storages | `data/XML/storages.xml` |
| 10000000-20000000 | Engine reserved (outfits, mounts, familiars). **Never use** | `src/utils/const.hpp` |
| 61305000+ | Bestiary kill counts (up to 2000 keys) | `src/utils/const.hpp` |

Database at audit time: `player_storage` 277 rows (keys 1501-61306147), `global_storage` 1 row (40000), none in 900000-999999.

## Forsena storage block: 900000-909999

Nothing found in either loaded pack, `src/` constants or the database uses it. Sub-blocks are allocations only; no individual key is assigned yet.

| Block | Owner |
|---|---|
| 900000-900099 | Campaign |
| 900100-900999 | Kingdoms |
| 901000-901999 | Knights and elites |
| 902000-902999 | Companion unlocks and slots |
| 903000-903099 | Element tree |
| 903100-903999 | Rewards |
| 904000-904999 | Exploration |
| 905000-905099 | Recovery |
| 905100-905199 | Finale |
| 908000-909999 | Temporary spike fixtures. Remove before production |

Each key, when assigned, records: type, unset meaning, scope, reset behaviour.

Assigned (spikes): player storage `908000` = test quest step (number, -1 unset); mission id `61000`.
Player KV scope `forsena`: `squad`, `down1`-`down3`, `reward.*`, `sanctuary`, `checkpoint`, `noGain`. Server KV: `forsena.probe` (scratch database only).

Persistence test: `kv` and DB `global_storage` survive a restart; `Game.setStorageValue` is an in-memory table and does not.

Whether storage values or the KV store (`player:kv()`, `kv.scoped()`, table `kv_store`) should hold campaign state is **not decided**. Task 1.5 tests restart persistence; prefix KV scopes with `forsena`.

## Action and unique IDs

Highest registered in scripts: `aid` 50998, `uid` 64003. Startup tables use numbers up to 60000.
Forsena block for both `aid` and `uid`: **61000-61999** (no registrations found).

## Names

Prefix temporary monster, NPC, action and event names with `Forsena`.

## Load order (`src/canary_server.cpp`, `loadModules`)

1. `appearances.dat`
2. XML: vocations, events, outfits, familiars, imbuements, storages
3. `items.xml`
4. `data/core.lua`, `data/scripts/lib`, `data/scripts`, npclib, events, modules
5. `data-otservbr-global/scripts/lib`, `scripts`, `monster`, `npc`

`data-otservbr-global/lib/lib.lua` is pulled in by `data/global.lua`.

## File placement for Forsena code

| Content | Location |
|---|---|
| Shared Lua libraries and data tables | `data-otservbr-global/scripts/lib/forsena/` |
| Events, actions, talkactions | `data-otservbr-global/scripts/forsena/` |
| Monster definitions | `data-otservbr-global/monster/forsena/` |
| NPC definitions | `data-otservbr-global/npc/forsena/` |

Libraries under `scripts/lib` load before the other datapack scripts. These folders are a plan; the first spike confirms the loader picks them up.

Assigned: `aid` `61002` = Rune Stone placeholder (lever) in the test dungeon.

Assigned: `aid` `61003` = sanctuary shrine placeholder.
