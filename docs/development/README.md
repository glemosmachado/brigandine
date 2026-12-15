# Development roadmap

Status as of 2026-12-13: Phase 0 complete per existing project record; Phases 1–9 planned, not implemented. This package is documentation only. Phase numbers after 0 are a new implementation sequence replacing the earlier spike roadmap; they retain its risk-first intent.

| Phase | Scope | Dependencies | Status |
|---|---|---|---|
| 0 | Clean Canary foundation | Existing repo | Complete (recorded) |
| 1 | Technical risk spikes and contracts | 0 | 1.1 done; 1.3–1.5 awaiting local verification; 1.2 map editor open |
| 2 | Campaign state, persistence, checkpoints, progression | 1 | Planned |
| 3 | Classes, combat, elements, companions, equipment/economy | 1–2; verified class tree for final classes | Planned |
| 4 | Dungeon, knight and royal encounter framework | 2–3 | Planned |
| 5 | Island, pre-curse visits, opening quest and map pipeline | 2–4; usable map editor/assets | Planned |
| 6 | First complete kingdom vertical slice | 2–5 | Planned |
| 7 | Remaining five kingdoms and adaptive world | 6 | Planned |
| 8 | Bulnoil, Ouroboros, ending and post-game | 7 | Planned |
| 9 | Full campaign QA, balancing and local release | 8 | Planned |

Early Phase 5 groundwork, made at the user's request and not a gate: `docs/make_island_map.ps1` builds the island (family farm and the village of Saltmeadow, placeholder names) with NPCs in `npc/forsena_villagers.lua` and farm animals in `monster/forsena/animals.lua`. Object descriptions are applied at startup by the generated `scripts/forsena/island_details.lua`, because Canary ignores them in the map file. Checked by `tools/spikes/island_probe.lua` (46 checks, including the town record) and in the map editor; dialogue is not yet tested in a client. Since 2026-12-15 the map is edited by hand in Canary's Map Editor 4.0 and the generator is retired. That editor writes OTBM version 4, which this Canary refuses, so run `tools/map/fix-otbm-version.ps1` after every save; keep Map Properties on 0.6.1, or the editor drops the waypoints section. Moving a described object breaks its description, and the probe reports it.

**Bestiary (proposal, 2026-12-15):** 133 creatures in four tiers, documented in [../design/bestiary/](../design/bestiary/README.md) and not implemented. Its steps A to F are mapped onto these phases in [../technical/bestiary/implementation-roadmap.md](../technical/bestiary/implementation-roadmap.md).

Phase 1 can use placeholder content. Do not make all narrative maps, final classes or 30 companion definitions before the vertical slice. Phase 5 can parallelize paper design with technical testing, but not bypass required gates. The first production kingdom is a development decision, not a forced player starting kingdom.

## Definition of done for every phase

- Scope and dependencies reviewed; no outstanding blocker disguised as complete.
- Source inspected; implementation and data documented; no unrelated regressions.
- Local boot with zero new errors and only documented benign warnings, plus client login and targeted play test where applicable.
- Persistence tested across logout/restart whenever state changes; replay/retry cannot duplicate rewards.
- Record local evidence, unresolved items, changes, and commit SHA if committed. Update the table above only when gates pass. If runtime access is missing, mark `awaiting local verification`.

## Canonical references

- `../design/lore.md`: storyline, setting and narrative rules.
- `../design/gameplay.md`: mechanics and gameplay constraints.
- `../technical/canary-baseline.md`: verified or reported engine facts and safety rules.
- `../technical/contracts.md`: proposed data/storage contracts, not allocated IDs or implemented APIs.
- `open-decisions.md`: decision gates; ask the user only when the active work actually depends on one.
- `../phase-0-foundation.md`: existing repo history; retain unchanged.

## Running Claude Code

Start from the repository root, with these files merged in. Ask Claude to read `CLAUDE.md`, the roadmap and the active phase. Require inspection and a concise plan first, then implement the smallest spike, test it and record evidence. If the local Windows client/runtime cannot be operated by Claude, carry out the manual test yourself and report the result before proceeding.
