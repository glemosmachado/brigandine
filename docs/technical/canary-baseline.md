# Canary baseline and verified integration points

Repository: https://github.com/glemosmachado/brigandine (main). Phase 0 is recorded in [existing foundation doc](https://github.com/glemosmachado/brigandine/blob/main/docs/phase-0-foundation.md), which was fetched on 2026-12-13. Do not replace it. The initial handoff reports Phase 0 complete including AAC creation; this package does not run the Windows server or client.

## Runtime and safety

- Canary 3.x, prebuilt `canary.exe`, full `src/`, local build and assets. XAMPP Apache/MySQL and MyAAC character creation; database and website are outside Git. Start XAMPP services then server from its working directory. Local credentials are not needed in docs.
- Core `data/` and active `data-otservbr-global/` both load; `data-canary/` is inactive. Monsters are Lua, scripts auto-register. The `#` prefix skips individual script files, not folders (recursive loader).
- Blank map: `docs/make_blank_map.ps1`, `mapName = "blank"`, 32x32 dirt island, temple 32112,32112,7, town 1. `toggleDownloadMap = false`, `toggleMapCustom = false`. Map header determines associated XML names. Keep valid XML roots, never zero-byte placeholders. Actual temple position is in OTBM town data, not a config key.
- Preserve `items.xml`, `appearances.dat`, core script libraries, compiled binary, required `monster/` and `npc/` directories, valid imbuements/familiars XML. Preserve stock spells required by monsters in `scripts/spells/monster_dependencies/` (player casting restricted by `needLearn(true)`). Keep useful GM commands.
- Baseline boot reported zero errors, known skill-wheel (44), map-book (37) and blank DB password warnings. Confirm current logs, do not assume these counts are still valid after changes. Zero new unexpected errors is the gate.
- Placeholder vocation `Knight` ID/baseid 4, plus `None` 0. Stock familiar spell matches vocation by name; lookup uses baseid. MyAAC needs its hidden sample character and mapping (`Knight Sample`, local config). Do not rename until integration tested. Actual class creation and sex assignment are open.
- Client folder name `Cliente 14.02`; boot reported protocol 1405. Relationship unverified. RME/real OTBM asset compatibility not yet proven. Test before building production map.
- **Updated 2026-12-13 (task 1.1).** Stock monsters and bosses were deleted (`db12ff7`); only `monster/familiars/` and `monster/trainers/training_machine.lua` remain. Restore examples from `4d6a9cb`. Migration 50 (`player_deaths.participants`) is applied on the live database.
- Current boot baseline: 84 lines = 44 skill-wheel, 37 map-book, 1 blank DB password, 1 `loadBoostedCreature`, 1 `IOBosstiary::loadBoostedBoss` error. The last two follow from having no stock monsters. Anything beyond this is new.
- **The GitHub repository is public** (checked anonymously 2026-12-13), not private as first set up. Tracked `config.lua` has an empty DB password and empty webhook; `key.pem` is unchanged since the baseline and its provenance is unverified. Owner decision pending.
- Vanilla baseline `4d6a9cb`; `_reference/` outside repo, DB dumps, original map backup `D:\otserv\otservbr-vanilla.otbm` reported by handoff. Verify existence locally. Tracked `config.lua` may leak future credentials; `key.pem` may be stock but not verified. Check repo visibility and file provenance; do not publish secrets. No proprietary client asset redistribution without rights clearance.

## Config and loader traps

Verified in Phase 0 doc: `preySystemEnabled`, `toogleHazardSystem` (actual typo), `rewardChestCollectEnabled`, `toggleReceiveReward`, `disableLegacyRaids`. Legacy raid toggle does not disable Lua raids. No known master toggles for Forge, Market, Bestiary/Bosstiary, Charms, Imbuements. Starve unused systems rather than invent config keys; existing Phase 0 neutralization remains. Preserve disabled/deleted state; use Git baseline or external reference for examples instead of re-enabling stock content.

## Relevant source inspected during design discussion

| Source | Confirmed or reported capability | Must still verify |
|---|---|---|
| [Creature events](https://github.com/glemosmachado/brigandine/blob/main/src/lua/creature/creatureevent.cpp) | `onHealthChange` gets 7 args and returns 4 damage/type values; `onPrepareDeath` actually receives creature, killer, realDamage despite stale 2-arg comment | Register exact RevScriptSys syntax and test nil killer, combined damage, all sources |
| [Damage call site](https://github.com/glemosmachado/brigandine/blob/main/src/game/game.cpp#L7574-L7587) | Returning false from prepare-death callback aborts this lethal damage path | Test poison/fields/conditions, other death paths, scheduler/reentrancy and no ordinary loss |
| [Creature functions](https://github.com/glemosmachado/brigandine/blob/main/src/lua/functions/creatures/creature_functions.cpp) | `registerEvent`, `setHealth`, `addHealth`, `setDropLoot`, `say`, `remove`, `teleportTo`, `removeCondition` registered | Argument signatures, lifecycle and safe transition timing |
| [Player functions](https://github.com/glemosmachado/brigandine/blob/main/src/lua/functions/creatures/player/player_functions.cpp) | `getStorageValue`, `setStorageValue`, `addMana`, `setTown`, `showTextDialog`, `sendTextMessage` | Storage persistence, native quest log mechanism, UI and mana restore semantics |
| [Game functions](https://github.com/glemosmachado/brigandine/blob/main/src/lua/functions/core/game/game_functions.cpp) | `createMonster`, `createNpc`, `createMonsterType`, `createNpcType` | Spawn/replacement position, NPC loading, ownership, restart restoration |
| [Position functions](https://github.com/glemosmachado/brigandine/blob/main/src/lua/functions/map/position_functions.cpp) | `sendMagicEffect` registered | Valid effect IDs/client compatibility |
| [Item action example](https://github.com/glemosmachado/brigandine/blob/main/data/scripts/actions/items/ferumbras_mana_keg.lua) | `Action.onUse`, effect, messages and registration pattern | New Forsena actions and unique IDs |

The table confirms individual source capabilities, not complete game systems. `onPrepareDeath` is promising for non-death checkpoint recovery and surrender; do not assume every death path calls it. On lethal damage, mark a transition pending, prevent repeated lethal hits, schedule safe cleanup using verified APIs, restore state and release guard. Revalidate entity IDs when deferred; do not retain invalid userdata. Actual callback design must pass local tests.

## Familiar and companion starting point (from handoff audit)

Inspect `data/libs/functions/player.lua` (one-summon check), `data/libs/systems/familiar.lua`, `data/XML/familiars.xml`, `data/scripts/spells/familiar/`, and `data-otservbr-global/monster/familiars/`. Stock familiar gating includes premium, level 200, mana, duration ~15 minutes, cooldown ~30 minutes and vocation IDs 1–8. Replace these rules for Forsena, preserve necessary monster spell dependencies. Check C++ summon cap, owner removal, AI, pathfinding and transitions; no confirmed C++ cap yet. Do not globally raise cap without checking all summon entry points. Use three managed slots rather than assuming native familiar state can track three entities.

Stock pzLocked lasts 60 seconds; leave unrelated global combat locking intact. Use custom short disengage timer (provisional ~10s) based on actual player and squad combat actions; verify event coverage. Do not mistake out-of-combat for permission to revive a downed dungeon companion.

Damage types are fixed `CombatType_t` in `src/creatures/creatures_definitions.hpp` (handoff audit). Map themes to existing types; do not extend enum/client. Native visuals may show Wind as energy, Water as ice. Outfit palette recolor only affects masked channels; fixed sprites cannot generally be recolored the same way. True custom sprites deferred. No unverified damage text color changes.
