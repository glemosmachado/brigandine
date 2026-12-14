# Phase 4 | Dungeon, Rune Knight and royal encounter framework

Status: planned. Dependencies: Phases 2–3 (tested squad/combat and persistence). Goal: generic encounter pipeline on test map, not 36 bespoke boss scripts.

## Dungeons
- [ ] Build data-driven room/elite gating: regular respawns independent of permanent mandatory elite IDs; optional rooms and secret hooks; boss access only after mandatory elite conditions. Rune Knight normally fights after defenders, not soft-bond simultaneous adds.
- [ ] On entry reconcile persisted clears and current fall-count difficulty. Structural variants: new/stronger compositions, additional elites, moderate stat adjustments. Preserve completed IDs and unlocked gates; never require a newly introduced elite behind an already unlocked gate without explicit design resolution. Never change active fight difficulty.
- [ ] Provide encounter lifecycle and reset: clean unfinished temporary entities on failure, preserve completed elites, restore checkpoint/squad, handle relog and server restart. Ensure leave/reenter cannot lock lowest tier or farm rewards.

## Named knights
- [ ] Implement death and surrender outcomes using tested events. Surrender may depart or leave same-look NPC; all count as defeat, grant designated companion and configured milestone once. Ensure creature loot/reward duplication cannot occur. Five knights per kingdom, any three unlock ruler.
- [ ] Implement per-knight post-fall fate: permanently missed, corrupted variant, or authored survivor. Preserve defeated state, handle surrendered NPCs and avoid resurrecting major missed knights. Show pre-conquest warning for irreversible losses.
- [ ] Use reusable archetype mechanics mapped from verified class roles; named variants via data. Define source/roster fields and validate references.

## Royals
- [ ] Implement peaceful ruler NPC and pre-fight negotiation transition; spawn hostile boss and bound guard squad. Fixed core plus at most two adaptive reinforcements. Distinct aura/feedback while invulnerable, clear message at bond break; ensure every living designated guard counted.
- [ ] Royal fight resets fully if unfinished; no damage bypass from summons/conditions/combined attacks. Once defeated, ruler remains dead and stone becomes interactable. Stone finalization uses Phase 2 system. No ruler surrender.
- [ ] Test tier 0–5 compositions, guard death in simultaneous hits, missing/orphan guard, boss kill before guard prohibited, interruption between ruler death and stone interaction. Test extreme and mixed squad roles and dungeon endurance.

## Exit gate
One complete fixture dungeon and one royal fixture work with persistent mandatory clears, ordinary respawns, all knight defeat outcomes, three-of-five gate, hard-bond boss, irreversible fall and corruption/miss hooks. Save/restart, retry and altered conquest tier all pass; no one-time rewards duplicate. Document map/arena requirements and content authoring checklist for Phase 6.

## Early prototype, 2026-12-13 (ahead of the gate, nothing above is ticked)

`scripts/lib/forsena/50_dungeon.lua`: one data-driven test dungeon. Elite kills persist, ordinary enemies respawn, the knight appears after all elites and never repeats, defeat resets unfinished enemies. Headless pass with a monster stand-in; in-game tests 26-28 in `phase-01-test-guide.md`. Not built: dungeon doors, difficulty by fall count, rewards, ruler integration, restart while inside.

Added 2026-12-14: boss room with a door that opens when the elites are cleared, and +10% enemy health per fallen kingdom (placeholder). Headless pass; in-game tests 33-34. Damage does not scale yet.
The test ruler takes the boss room once three knights are beaten and its death records the ruler (headless pass; test 36).
Enemy damage also scales +10% per fallen kingdom, and the first knight defeat grants 100 gold once. Both are placeholders. The maths and the one-time claim pass headlessly; the damage events and the item grant are untested (tests 37-38).
After the ruler dies a lever stands in for the Rune Stone; using it destroys the stone (headless pass; the use action itself is untested, test 39).
The ruler has two bound guards, and using the stone warns how many knights would be lost. Guard immunity passes headlessly; the warning window is untested (tests 42-43).
The dungeon now offers three knights, one per visit (surrender, death, surrender), and unbeaten knights get a fate after their kingdom falls. All placeholders, headless pass; in-game tests 28, 36, 44.
Kingdoms 2-6 reuse the test dungeon under their own IDs, and `!forsena finale` runs stand-in Bulnoil and Ouroboros fights in order (headless pass; tests 45-46). This is mechanical scaffolding, not content.
The ruler now waits as a peaceful NPC; saying `hi`, then `fight`, starts the guarded fight. Dialogue is a placeholder. The transition passes headlessly; the conversation is untested (test 36).
The protected ruler has an aura and announces the broken bond; fallen kingdoms add up to two guards; burning does not get past the bond (headless pass; tests 50-51).
