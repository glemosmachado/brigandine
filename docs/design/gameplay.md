# Canonical gameplay design

## Campaign and world

- Single-player RPG; one active campaign. Starting a new campaign resets all progression and world state, with separate backups possible. No carryover/New Game Plus. Local reset mechanism must be explicitly safe and tested.
- Six kingdoms in any order. First conquered is manageable; later surviving kingdoms scale only after a Rune Stone is destroyed, not partial progress. Last kingdom hardest. Ouroboros hard-locked behind all six stones and Bulnoil.
- Faithful Brigandine continental geography, borders, capitals and major features; selectively recreate relevant castles, not the entire strategic map. Neutral offshore island. Compact regions with meaningful connecting routes plus boats/carriages/caravans. After a kingdom falls, replace official transport with refugee/independent routes; keep optional content reachable.
- Limited pre-curse civilian access across all six, no advanced content. Regional low-density wildlife, ordinary creatures respawn; no XP farming. Main quest log gives clear objectives and approximate directions. Hidden content remains undisclosed.
- Island hub: family, scholar, merchant, blacksmith, transport, companion/element services as implemented. Deteriorates with fall count, while remaining functional.

## Progression

- No traditional XP/level grind. Permanent class line selected at character creation from the verified Brigandine base class tree (gender-locked). Six class evolutions, one per destroyed royal stone, with tier stored independently of vocation ID. Canonical Brigandine three-tier lines adapted into six advancements, exact names and abilities TBD. No extra vocation IDs for each tier. Avoid stock skill grinding as an accidental substitute for XP; exact skill/stat handling is open.
- Non-leader milestones grant elemental tree points. Earlier target was roughly 20–30 total milestones (6 leader + roughly 14–24 other). Later decisions imply more rewards than this target if every knight and secret gives a distinct point. Reconcile budget before implementation; never silently change it. Keep mandatory path strong enough despite misses.
- Six elemental branches using existing Tibia combat types: Fire/fire, Water/ice, Wind/energy, Earth/earth, Light/holy, Dark/death (project mapping, not verified Brigandine taxonomy). One active branch, additive modifiers/passives/specialization; original class damage remains usable. Respec at island scholar outside combat for gold; refund all earned points. Tree interface and exact node list TBD; prefer stock modal/NPC UI, avoid Wheel of Destiny modifications unless approved.

## Companions

- Three free slots, fixed creature role (front line, damage, support) and element, any combination. First companion depends on class and complements weaknesses; existing friendship on farm. No auto-assigned later companions and no shared player-element requirement.
- Repeated roles have diminishing returns by slot order: provisional 100%, 75%, 50%. Define which stats/effects are scaled in testing; prefer generated Lua variants rather than changing C++ types. No fixed role cap beyond three slots. Autonomous behavior; recall if testing demands it.
- Companion replacement, not automatic scaling. Creatures have fixed power tiers; stronger unlocks from harder encounters replace earlier creatures. Earlier unlocks remain available. Resolve fixed tiers versus non-linear encounter order before content authoring.
- Each named Rune Knight defeat (death or surrender) unlocks one designated liberated creature voluntarily joining the player. Approximately 30 knight recruits; leaders as sources not decided. Rare wild companions associated with territories/dungeons were discussed, but count and exact recruitment method not confirmed. Hidden secrets may reward exclusive companions.
- Out-of-combat squad management only; within a dungeon a downed companion stays unavailable until leaving or reaching a sanctuary. Surviving companions recover between encounters. Swapping cannot bypass a downed companion's lockout. Use a short custom combat timer (about 10 seconds provisional), not global 60-second pzLocked. Exact outside-dungeon revival timing and recovery amount TBD.
- Arena/corridor width at least four walkable tiles where practical. Verify 3-summon pathfinding, targeting, recall, boss transitions and reconnect handling. Test extreme role stacks; mixed groups also need representative tests.

## Kingdom and dungeon loop

- Five named Rune Knights at separate strategic sites per kingdom, ruler in capital. Defeat any three of five to unlock ruler. Each knight commands a small dungeon with progressively stronger monsters. Mandatory elite encounters gate access; ordinary enemies and optional rooms can be avoided. Regular knights fight as final bosses after defenders, replacing earlier soft-bond buff mechanic. Elite kills persist, lesser creatures respawn. Defeated encounters never repeat rewards.
- Outcomes per knight: death; surrender and disappear; surrender and remain as matching non-hostile NPC. All count as defeat and grant designated reward; royal rulers must die. Knight fate when kingdom falls: selected undefeated major characters permanently disappear; others corrupt, resist or escape as authored. Warn before irreversible conquest. Preserve remaining content without granting access to permanently missed rewards.
- Royal castle culminates in simultaneous ruler + elite monster squad. Ruler invulnerable until all bound monsters die; visible aura/effect and explicit bond-break message. Fixed core guard plus up to two adaptive reinforcements from surviving/displaced forces. Negotiation first, with final-ruler alternate dialogue.
- Stone interaction after ruler defeat finalizes kingdom fall, corruption, class evolution and scaling. Treat ruler defeated and stone destroyed as separate persisted states so interruption/restart cannot skip or duplicate progression. The original shorthand 'leader kill evolves class' is now stone destruction after leader death.
- Structural scaling: stronger variants, more challenging elite compositions, moderate stat increases. Update on next entry, never in active encounter; preserve defeated elites and unlocked doors. Do not allow early visits to lock low difficulty. Fallen regions have distinct corruption, NPC/transport and spawn changes. No global diplomacy simulator.

## Rewards and economy

- Fixed reward sources for meaningful equipment (quests, elite monsters, knights, secrets); no random equipment grinding. Strength adapts to conquest tier at acquisition, exact curve and reward snapshot timing TBD. Equipment replaced by stronger items, not auto-evolved/upgraded. Keep class access and elemental build viability across conquest orders.
- Gold-based economy: ordinary monsters, quests and treasure provide gold; merchants sell consumables, ammunition, supplies, transport. Mandatory path pays enough to progress without repeated farming. No crafting system is approved; do not add one automatically. Respec costs gold but must not permanently soft-lock a player.
- One major hidden encounter per kingdom (puzzle, unique enemy or concealed dungeon); lore, elemental point and exclusive equipment or companion. No mandatory cult discovery gate.

## Failure, recovery, ending

- Checkpoint recovery instead of normal Tibia death: intercept lethal damage, return to last activated sanctuary (fallback home), restore health/mana/squad; no loss of money/items/milestones; unfinished encounter resets, completed elite kills remain. Actual implementation requires runtime spike, especially conditions/damage-over-time, event reentrancy and summon cleanup. Do not reset entire dungeon.
- Curse only narrative (no stats/movement/forced controls/timer). No gameplay timer for unstable last seal.
- Post-game: retain power and companions, explore ruins and available content; corruption stops spreading, missed content stays missed, Order dissolves. No post-game bosses or NG+ at launch.
