# Phase 1 | Technical risk spikes

Status: ready. Dependency: Phase 0. Goal: prove the difficult Canary-specific mechanics on the blank/test map before building content. Use temporary fixtures and record reproducible results; no final class or kingdom roster needed.

## 1.1 Baseline and registry
- [x] Inspect clean checkout, foundation doc, actual loaded packs, current config and current boot logs. Verify backups and local runtime access. Audit tracked config and key provenance; do not change credentials or repository visibility without permission.
- [x] Audit existing storage IDs, actions and names; create actual `docs/technical/storage-keys.md` with allocated ranges only after checking conflicts. Document chosen file placement and load order. Record current commit.

### 1.1 evidence (2026-12-13, at `e1fa455`): pass, one item for the owner

- Boot of an isolated copy (ports 17171/17172, scratch database): online, 84 problem lines, all listed in `../technical/canary-baseline.md`. The owner also booted the live server.
- Backups present: `_reference/` (data, datapack, config), DB dumps including `otserv-before-phase1.sql`, original map (183164521 bytes).
- Registry: `../technical/storage-keys.md`.
- Open: the repository is public. `key.pem` provenance unverified.

### 1.3 to 1.5 evidence (2026-12-13): code done, awaiting local verification

Headless: `powershell -File tools\spikes\run.ps1` (scratch server and database; monsters stand in for players). In-game steps: `phase-01-test-guide.md`. Boxes stay unticked until those pass.

| Spike | Headless result | Still needs a player |
|---|---|---|
| Three companions, rank 100/75/50 health | pass | player-owned attacks, pathfinding, corridor, relog |
| Support healing, follow after teleport, cleanup | pass | |
| Downed state, sanctuary revive, no revive by swapping | pass | persistence through logout (player KV) |
| Lethal damage cancelled, recovered once, repeated hits | pass, monster stand-in, physical only | player death, elements, damage over time |
| Surrender resolved once, NPC left behind | pass | companion + player hits, reward once, no corpse |
| Royal bond immune until last guard dies | pass | all damage sources, encounter reset |
| Persistence across restart | `kv` and DB `global_storage` persist; `Game.setStorageValue` does **not** | player storage |
| Quest log, modal, XP/skill switch, outfit colours | loads without errors | all behaviour |

Source findings:

- The only one-summon limit found for players is in `Player:CreateFamiliarSpell` (`data/libs/functions/player.lua`). `Game.createMonster(..., master)` adds summons without one.
- A summon damages monsters only if its master is a player (`src/creatures/combat/combat.cpp`, `canDoCombat`).
- `onPrepareDeath(creature, killer, realDamage)` must return `true` to allow death. Returning nothing cancels it (`luascript.cpp`, `callFunction`).
- `onHealthChange` runs only when `damage.origin` is not `ORIGIN_NONE` (`game.cpp`).
- Summons with the `familiar` flag teleport back when more than 15 tiles away; others are removed beyond 30 (`creature.cpp`, `checkSummonMove`). All are removed with their owner.

Added later the same day (headless pass): fire, energy and death lethal hits and damage over time are cancelled; a surrendered NPC is restored after restart; an unfinished bond encounter resets on recovery and a finished one stays finished.

**Diagnosed, not fixed:** the intermittent `[Task::Task]: task context cannot be empty!` is a stock engine bug. `Creature::safeCall` (`creature.cpp`) reuses the current task name, which `Dispatcher::executeParallelEvents` never sets for parallel monster AI. The task still runs (`task.cpp`: the constructor only logs, `execute` does not check), so it is log noise. Silencing it needs a C++ change and rebuild, which needs owner approval.

Known limits: the combat timer only sees damage to the player and companions; only one surrendered fixture is remembered; combined primary and secondary damage untested.

## 1.2 Outfit and map pipeline spike
- [ ] Spawn a test creature with a standard outfit and four palette channels. Compare in client with a matching NPC appearance. Try distinct base outfits and report which channels visibly change.
- [ ] Verify client protocol/assets and RME (or a compatible editor) can load/save a small OTBM with town, spawn files and walkable test positions. Keep original blank map backup. If blocked, use generated test arena, but leave production map gate open.
- [ ] Defer custom sprites; only investigate if a later signature creature cannot be represented acceptably.

## 1.3 Three-companion squad (highest priority after baseline)
- [ ] Read actual familiar scripts, Lua monster definitions, C++ ownership/summon code. Identify all stock gates, one-summon check, duration/cooldown and baseid restrictions. Prove whether three player-owned summons can coexist.
- [ ] Spawn three temporary role fixtures, assign owner, test autonomous attack/support, duplicate roles, pathfinding in four-tile corridors, target changes, teleport, relog and cleanup. Check for stock expiry and duplicate summons.
- [ ] Test generating fixed-tier variants with 100/75/50 role multipliers; decide which stats/effects can be scaled safely. Do not declare final balance numbers yet.
- [ ] Prototype custom combat timer and downed state. In test dungeon, a downed companion cannot return simply because combat ends or slot changes. Test sanctuary, exit, logout and reentry; test surviving companions' recovery.
- [ ] If AI/body-blocking prevents reliable play, test one simple recall command. Document blockers and whether native familiar base can be adapted without source changes.

## 1.4 Lethal damage and transitions
- [ ] Register test prepare-death event against actual source signature. Verify `false` cancels lethal damage on player. Test physical, elemental, secondary, poison/field, nil-attacker and repeated hits; no actual death screen or loss.
- [ ] Teleport to known test sanctuary, heal, remove dangerous lingering effects as appropriate, restore squad and reset only unfinished test encounter. Confirm no reentrant callback, invalid userdata or reward duplication.
- [ ] Test monster surrender: intercept lethal hit, dialogue, remove safely; for persistent NPC outcome spawn same-look NPC. Test player + companion simultaneous attacks, no corpse/duplicate reward, relog/restart.
- [ ] Test hard royal bond by intercepting health damage with living guard count; test all damage sources, last guard death and encounter reset.

## 1.5 Persistence and UI probes
- [ ] Verify durable player/global state options across actual restart; do not assume global storage persists. Prototype quest-log registration/update and native modal/NPC interactions for squad/tree. Check item attributes/variants supported by stock client, no invented setters.
- [ ] Confirm disabling XP/skill gains and stock spells can be achieved using real hooks/config without affecting monster dependencies. Treat full progression as Phase 2/3 work.

## Exit gate
Document each spike as pass/fail/awaiting local verification with source lines, exact steps, logs and known limitations. Must demonstrate three companions, checkpoint interception, surrender transition, royal bond, durable flags and palette/map test or documented viable fallback. A blocked feature requires two options and user choice before replacing design. Keep placeholder vocation until Phase 3. Commit small passing increments; remove or isolate fixtures before production.

### 1.2 evidence (2026-12-13): partial

- Test arena: `powershell -File docs\make_blank_map.ps1 -Arena` writes `arena.otbm` (the island plus a four-tile corridor) with a spawn file. Headless pass: walls block, corridor open, 2 spawned monsters. `blank.otbm` is byte-identical.
- To use it: set `mapName = "arena"` in `config.lua`, restart; set it back to `"blank"` afterwards.
- Open, needs the owner: a map editor (none found on disk) loading and saving with the 14.02 assets; client check of outfit colours. The production map gate stays open.

Map editor candidate (downloaded 2026-12-14 with owner approval to `D:\otserv\map-editor`, outside the repo; hash matched; not yet run): [opentibiabr/remeres-map-editor v4.0](https://github.com/opentibiabr/remeres-map-editor/releases), `canary-map-editor-v4.0-windows.zip`, 124 MB. Its pages say it reads client assets from client 11 up and works with Canary, but do not name 14.x, so test with these client files before relying on it.
