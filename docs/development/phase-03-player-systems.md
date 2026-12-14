# Phase 3 | Classes, elements, companions, equipment and economy

Status: planned. Dependencies: Phases 1–2; verified class tree before final vocation work. Goal: reusable player systems, tested on small fixture content. No mass authoring.

## Classes and abilities
- [ ] Verify complete Brigandine base class/tier/gender tree using reliable source or user-supplied reference. Earlier Enchantress/Sorceress/Witch and partial male caster/priest lines are not enough. Map to a manageable set of shared combat archetypes without inventing canon.
- [ ] Define each permanent class line and six advancement rows, baseline damage, stats and abilities. Use one vocation ID per line, stored evolution tier. Confirm exact spell registration, class restrictions and stock skill handling.
- [ ] Coordinate actual MyAAC character sample/config and gender rules; test each class creation, login and persisted identity. Website changes outside repo require local instructions; never claim verified without test. Retire stock Knight placeholder only after migration and familiar dependencies are resolved.

## Elements
- [ ] Confirm actual six existing damage types and compatible client effects. Keep original class damage usable. Define additive modifiers/abilities, node cost and prerequisites with user-approved budget. Avoid new C++ damage types or client skill-wheel rewrite.
- [ ] Implement tree UI through tested native modal or NPC. Enforce one active branch at a time; scholar respec only out of combat for gold, refund all points. Validate no duplicate points, negative balances or invalid cross-branch nodes.
- [ ] Test resistant enemies with all branches; no mandatory boss becomes impossible because of element choice.

## Companions
- [ ] Promote Phase 1 squad prototype to reusable three-slot manager. Unlock stable IDs, slot selection, ownership, autonomous AI, fixed role/element/tier, provisional role stacking penalty. Replace familiar premium/level/mana/duration/cooldown and stock vocation constraints only where applicable.
- [ ] Define starter assignments complementing each class; establish family farm friendship in Phase 5. Decide fixed tier availability across conquest orders and wild/leader recruitment before final roster. No auto-scaling earlier companions.
- [ ] Implement out-of-combat management, dungeon downed lockout, recovery at exit/sanctuary, surviving companion recovery and death checkpoint recovery. Prevent slot swap, relog and teleport exploits. Add recall only if spike supports need.
- [ ] Reuse role abilities across creatures, with validated variant generation. Test all-front-line, all-damage, all-support and mixed squads, with one or more downed.

## Equipment and economy
- [ ] Verify item attribute/variant support and client tooltips. Create fixed reward definitions keyed by tier at acquisition, class eligibility and unique claim IDs; finalize tier snapshot rule. No automatic upgrades, blacksmith upgrade system or random equipment grinding.
- [ ] Implement gold rewards, merchant consumables/ammunition/supplies, transport pricing and respec payment. No crafting unless approved. Simulate minimum mandatory route resource budget and optional misses; enough gold to finish without farming. Test insufficient funds, duplicate claims and recovery after failure.

## Exit gate
At least representative melee/ranged/support archetypes plus final verified class creation path tested; no XP grind; one evolution per stone; element respec refunds correctly; squad management and recovery stable; equipment tier and gold rewards repeat-safe. Final class roster must be approved/verified before production content depends on it. Document all source-backed APIs, data contracts and local test results.

## Early placeholders, 2026-12-13 (ahead of the gate, nothing above is ticked)

`scripts/lib/forsena/40_progression.lua`: element tree structure (one branch, 3 ranks, respec for 100 gold, **no combat effect**) and companion unlock IDs (no creature mapping). All numbers are placeholders. Headless pass; in-game tests 29 in `phase-01-test-guide.md`.

Added 2026-12-14: placeholder element bonus (+5% per rank, own element only), active only against `Forsena Test Enemy`. The maths passes headlessly; the damage event is untested (test 31). Class tree research: `../design/class-tree-research.md` (unverified, one source).
`!forsena tree` opens the element tree as a native window (untested, test 40).
`!forsena merchant` spawns a test supply merchant (potions, arrows, bolts) with placeholder prices. It spawns headlessly; buying is untested (test 41).
All-front, all-damage, all-support, mixed and downed squads pass headlessly. Sanctuaries, dungeon entry/exit and finale are refused during combat so they cannot be used to revive mid-fight. A shrine object sets the return point (tests 47-49).
