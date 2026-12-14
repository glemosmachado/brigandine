# Campaign state, reset and recovery

As built on 2026-12-13. Code: `data-otservbr-global/scripts/lib/forsena/`. Storage choice is provisional (see `../development/open-decisions.md`).

## Schema (version 1), player KV scope `forsena`

| Key | Meaning | Unset |
|---|---|---|
| `schema`, `intro` | Schema version; campaign started | not started |
| `knight.<kingdom>.<1-5>` | `death`, `surrender` or `stayed` | undefeated |
| `ruler.<kingdom>` | Ruler defeated | alive |
| `stone.<kingdom>` | Stone destroyed; the one record of a fallen kingdom | intact |
| `elite.<id>`, `eliteList` | Elite killed; list used by reset | alive |
| `bulnoil`, `ouroboros` | Final bosses defeated | alive |
| `reward.<id>`, `rewardList` | One-time grants, milestones (`milestone.`), unlocks (`companion.`) | not granted |
| `element.branch`, `element.rank` | Element tree | none, 0 |
| `squad`, `down1`-`down3` | Companion roles and downed slots | none, up |
| `sanctuary`, `checkpoint`, `noGain` | Recovery point and spike switches | town temple, off, off |

`kingdom1` to `kingdom6` are placeholder IDs. Fall count and class tier are derived from the `stone.` keys, never stored. Player storage `900000` mirrors 1 + fall count for the quest log.

A surrendered test NPC is remembered server-wide in KV `forsena.surrendered`. Cleared encounter runtime (spawned monsters) is never stored.

## Reset

`/campaign Name, reset, confirm` (GOD, player online) clears the keys above for that character, dismisses the squad and removes the quest entry. Characters, items, accounts and other players are not touched. It does not revert the map, because nothing changes the map yet. `!forsena clear` removes test creatures and the surrendered NPC.

Back up first:

```powershell
powershell -File tools\campaign-save.ps1 backup before-reset
```

## Recovery

Player KV is written on server save, so a crash can lose progress since the last save. To go back to a saved state, stop `canary.exe`, then:

```powershell
powershell -File tools\campaign-save.ps1 restore before-reset -Yes
```

This replaces the **whole** database (accounts and website data included) and first saves what it replaces. `tools\campaign-save.ps1 list` shows saves. They are kept in `D:\otserv\saves`, outside Git, because they contain account data.

`destroyStone` is a single write. Its follow-up hooks can be replayed safely with `Forsena.Campaign.reconcile`.

## Story order (placeholder)

`scripts/lib/forsena/60_story.lua` holds the opening quest order (visit, return, traveler, relic, scholar), the scholar reveal when the fifth kingdom falls, and an ending message after Ouroboros. All text is a placeholder. Nothing gates the kingdoms on the opening yet, so the test commands keep working. Storage keys: `opening`, `reveal`.
