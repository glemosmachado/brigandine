# Phase 9 | Full campaign QA, balance and local release

Status: planned. Dependency: complete Phase 8. Goal: reproducible, stable local single-player campaign. No public distribution implied.

## Regression matrix
- [ ] Test new character creation for every final class/gender; old save migration and active campaign enforcement. Fresh reset, backup and restore on disposable data.
- [ ] Test each of six kingdoms as first and last, representative intermediate orders, minimum 18 required knight defeats (three per kingdom), optional five-per-kingdom path, irreversible missed content and all six secrets. Full 720 conquest permutations need not be manually played; use state-level validation where feasible, then targeted full runs.
- [ ] Verify all class evolutions, elemental branches/respec, equipment acquisition tier, fixed-tier companion replacements, slot penalty and AI, downed recovery and no swap/relog exploits. Include all-front-line/all-damage/all-support/mixed squads; ensure minimum path viable with reasonable composition.
- [ ] Test lethal recovery from normal hits, simultaneous hits, damage-over-time, fields, summons, reentry and logout. Inventory/gold/progress unchanged; only unfinished encounter resets. No stuck states or duplicate reward grants.
- [ ] Test every NPC/monster transition, ruler guard immunity and bond break, elite persistence, ordinary respawns, corruption variants, transport, final gates and post-game. Verify restarts at critical steps (ruler killed before stone, stone finalized, scholar reveal, final bosses, ending).
- [ ] Audit gold and consumable economy on minimal route; no XP or required repetitive hunting; avoid huge HP inflation and dead-end resistant enemies. Test quest clarity and optional secret discoverability with a fresh player.
- [ ] Review map collision, spawn placement, arena width, pathfinding, visual distinction, loading, logs and performance with three companions. Verify no leftover fixture/admin access leaks or stock quest/spell/raid behavior.

## Release hygiene
- [ ] Review Git visibility, tracked config and key provenance, ignore rules, DB dumps and local secrets; no private data or proprietary asset redistribution. Determine rights before any public distribution, including Tibia and Brigandine IP. Do not publish or change visibility without explicit authorization.
- [ ] Document setup for this Windows environment, XAMPP/MyAAC, server executable, assets/client and verified protocol, map files, campaign reset/restore, known benign warnings, troubleshooting, GM test tools and limitations. No fake portability claims.
- [ ] Record tested commit, dependencies, test matrix/results, known defects and user acceptance. Keep release local until explicit release decision. No scope creep into multiplayer, NG+ or additional post-game bosses.

## Exit gate
User-approved stable local build with documented setup and tested campaign reset, no known progression blockers, no unexpected boot errors, repeatable final ending, and no mandatory grinding. Mark remaining nonblocking issues honestly rather than claiming exhaustive coverage.
