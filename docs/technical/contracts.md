# Technical contracts and registry plan

Status: proposed architecture, not implemented. Field names are project-level concepts, not existing Canary APIs. Claude must inspect existing IDs/storage, choose non-overlapping ranges and record actual allocations before writing code. Do not substitute these conceptual schemas for source verification.

## Persistent campaign state

One active campaign. Proposed durable model: a campaign ID/version, active character, intro state, six kingdom records, defeated elite/knight records, companion unlocks, equipped slot IDs/down state where appropriate, skill points/branch/nodes, reward claims, checkpoints, final story flags. Choose persistence mechanism after checking repo/DB and backup/reset implications. The global fall count must survive restart; process-global Lua variables alone are not authoritative. Derive fall count from six durable destroyed-stone flags or verify any cached value matches. A single active character can own durable campaign flags; reconcile global world spawns from those flags on boot/login. Do not assume native global storage is persistent.

Kingdom state: peaceful/active is derived from intro state and progression; ruler defeated and stone destroyed are independent durable flags. Stone destroyed is the authoritative fall event. Track each knight as available, defeated (death/surrender), permanently missed, or authored survivor state; corruption is a region-specific presentation/variant, not a new reward identity. Elite kill IDs are persistent and independent of variants. Keep encounter-local temporary state separate from durable claims. Store flags before applying repeatable visual side effects; use a recoverable, idempotent reward grant strategy so crashes cannot duplicate or lose unique rewards. Document transaction limitations and recovery steps.

## Storage registry (reserve before use)

Create `docs/technical/storage-keys.md` after auditing both loaded datapacks, existing storage libraries/enums and DB-backed features. This table describes blocks only; no numeric IDs assigned intentionally.

| Logical block | Suggested contents |
|---|---|
| Campaign | schema version, active campaign/character, intro steps, chosen class, class tier, derived fall count if needed |
| Kingdoms | ruler defeated, stone destroyed, infiltration/access flags, last-kingdom reveal |
| Knights and elites | stable IDs, encounter cleared, outcome, permanent miss, elite checkpoints |
| Companion unlocks | starter, ~30 knight recruits, optional recruits TBD, slot assignments, dungeon down flags if persisted |
| Element tree | total earned/spent or derived budget, active branch, node ranks, respec state |
| Rewards | one-time grants, selected item variant/snapshot, claim state and migration version |
| Exploration | secret encounter flags, discovered lore, quest log states |
| Recovery | sanctuary ID, active dungeon scope, pending recovery marker where required |
| Finale | scholar reveal/wounded, Bulnoil defeated, Ouroboros defeated, ending, post-game |

For every allocated range record owner system, ID/key, data type, default/unset semantics, persistence scope, reset behavior, and migration policy. Never use arbitrary sample IDs in production. Coordinate numeric action/unique IDs, monster type IDs/names, item IDs, map positions and quest IDs in a similar registry.

## Data rows (proposed logical schema)

Use stable identifiers (not display names). Validate foreign keys and missing references on boot/test. Keep mechanics generic and content data separate. Actual file locations follow the active pack conventions after audit.

| Entity | Required conceptual fields |
|---|---|
| Kingdom | ID, display name, ruler ID, capital, original map reference, 5 knight IDs, stone interaction, hidden secret, travel connections, corruption profile, story/rumor tiers, final-refuge variant |
| Class line | ID, base class, gender, verified original tiers/source, vocation ID, 6 evolution definitions, baseline damage/abilities, starter companion ID |
| Knight | ID, kingdom, original name/source, class archetype, location, dungeon ID, squad/defender roster, difficulty variants, boss abilities, defeat outcome, fate if kingdom falls, designated companion, reward IDs, Order membership/knowledge, dialogue references |
| Dungeon | ID, entry/exit/checkpoint, regular spawns, mandatory elite IDs, stage/door conditions, optional rooms, knight arena, tier-dependent variants, reset scope |
| Ruler | ID, kingdom, peaceful NPC and boss definitions, core royal guard, up to 2 reinforcement slots, hard-bond visual tell, negotiation variants, stone unlock, reward |
| Companion | ID, source/type, fixed tier, role, element, appearance, health/damage/abilities, penalty variants, recruitment condition |
| Equipment reward | ID, source, class eligibility, item/variant reference, tier-to-attributes mapping, one-time claim semantics |
| Element node | ID, branch, prerequisite, cost, modifier/effect, rank bounds |
| Secret | ID, kingdom, discovery conditions, encounter/puzzle, lore, skill-point and exclusive reward, post-fall availability |
| Checkpoint | ID, safe tile/location, unlock requirement, dungeon scope, recovery rules |
| Story beat | ID, prerequisite flags, dialogue/document, optional or mandatory, next objective, completion marker |

## Encounter lifecycle

Conceptual sequence: enter -> reconcile durable progress -> spawn only undefeated mandatory enemies at current difficulty -> engage -> resolve death or surrender once -> mark cleared and unlock gates/rewards -> leave. On failure clear only unfinished encounter runtime entities, restore at sanctuary, preserve completed elite flags. Separate ordinary respawn population from mandatory entities; don't let stock respawn recreate defeated bosses. Snapshot difficulty on entry or encounter start; do not change active combat. Recalculate on later entry after a stone falls.

Hard royal bond: determine living designated guard IDs, reject all damage while nonzero, display aura/message, break once all are dead. Check damage from player, summons, fields and simultaneous hits; guard against accidental orphaned summons or inaccessible enemies. Define encounter reset with guard list and boss health restored if unfinished.

Surrender: intercept lethal hit, resolve the knight once, prevent simultaneous attacks, remove combat monster safely, spawn optional NPC counterpart if configured, persist outcome. Same look/name, but separate creature type. Reward designated companion independent of actual monster deaths, with no corpse loot duplication. Validate respawn after restart.

## Companion lifecycle

Stable slot assignments and unlock state are separate from transient creature IDs. Only the player-owned squad counts toward the three slots. Roles sorted by slot order receive provisional 1.0/0.75/0.5 variants. Do not generate new monster types on every spawn; use validated definitions or bounded caching. Do not multiply healing or cooldowns blindly. Test what a fixed power tier means across kingdom orders before committing roster numbers. Downed state is separate from swapping; prevent death exploit via swapping/relog. Companion recovery at checkpoint or exit; preserve alive vs downed status correctly during active dungeon. No item drops on companion removal.

## Testing strategy

Build a small disposable arena with placeholder content; test one API at a time. Validate idempotent rewards, save/restart, death/retry, leave/reenter, simultaneous attacks, nil attacker, all six fall-count tiers 0–5 and post-game 6, varied order, missed content and final gates. Write reproducible manual steps with expected results when automated engine tests unavailable. Add tests suited to existing project harness only after inspecting it. Avoid claiming static checks prove gameplay.
