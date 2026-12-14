# Phase 2 | Campaign state, milestones and checkpoints

Status: planned. Dependency: Phase 1 risk gates for persistence/death. Goal: build durable shared systems before content. Use placeholder kingdom/knight IDs and clearly marked test rewards.

## Implementation
- [ ] Choose durable campaign storage, write actual key registry and schema/migration docs. One active character/campaign, all world flags survive restart. Enforce active campaign access; avoid unrelated player/account deletion. Derived fall count from six stone flags.
- [ ] Implement intro-state gate, six independent kingdom states, ruler defeated versus stone destroyed, persistent knight/elite IDs and one-time reward claims. Make a test state inspector for local GM debugging; restrict access. No real content yet.
- [ ] Implement one-time stone finalization: ruler must be defeated, persist fall, class tier increment, adaptive scaling event, regional state hooks. Test replay after interrupted transitions. No advancement before actual stone break. Lock Bulnoil at six stones and Ouroboros behind Bulnoil as flags.
- [ ] Resolve milestone budget with user before assigning points. Define minimum mandatory progression and maximum available optional points, missed rewards behavior and consistent point accounting. Build placeholder award hooks without final numbers until resolved.
- [ ] Neutralize XP and unintended stock progression based on Phase 1 evidence; preserve class/skill decisions for Phase 3. Verify kills do not produce XP progression.
- [ ] Build sanctuary registration/activation, durable last checkpoint ID, fallback home, lethal-hit recovery with no loss and current-encounter reset interface. Recover squad through tested lifecycle hook. Do not clear all dungeon progress; test dangerous conditions and no recursive recovery.
- [ ] Implement safe campaign reset plan/tool: explicit confirmation and verified backup first; reset only Forsena campaign state and intended character data, restore clean map/spawn state, retain server accounts/admin safely. Test only disposable campaign. Define how previous saves can be backed up/restored, without concurrent worlds.
- [ ] Native quest log: clear main objective/approximate direction and status; secret entries not disclosed before discovery. Verify actual client behavior.

## Exit gate
- [ ] Six stones can be finalized in arbitrary order with no duplicate class advancement or reward. Partial progress never changes fall count. Save/restart/recovery retains correct flags.
- [ ] Lethal hit restores checkpoint, inventory, money and progression; unfinished encounter reset callback works; previous elite flags intact.
- [ ] Reset a disposable campaign and confirm untouched world, no stale companion/quest flags, safe restoration from backup.
- [ ] Local login and boot pass; document schema, IDs and reset/recovery procedures.

## Early build, 2026-12-13 (at the owner's request, ahead of the Phase 1 gate)

Phase 2 is **not** started as a gated phase and no box above is ticked. A foundation exists in `scripts/lib/forsena/30_campaign.lua`, to be revisited if Phase 1 in-game tests fail.

- Headless pass (`tools/spikes/run.ps1`, real offline character in a scratch database): start gate, bad IDs, one-time knight/ruler/stone, partial progress, any stone order, class tier = fallen count, final boss order, reset, quest storage, survival across restart.
- GM inspector: `/campaign Name, status` (see `phase-01-test-guide.md`). Quest "Project Forsena", player storage 900000, mission 61001.
- **Provisional:** character-backed KV storage. Player KV is written on server save, so a crash can lose recent progress; a dedicated table is the other option in `open-decisions.md`.
- Not built: milestone points (budget undecided), sanctuary tiles (map needed), adaptive scaling and regional changes (hooks only, `Campaign.onFall`).

Added later: milestone awards (one per knight, no cap or budget), sanctuary IDs (`home`, `gate`, placeholder positions), all headless pass.
