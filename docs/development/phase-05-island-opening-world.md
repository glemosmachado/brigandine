# Phase 5 | Neutral island, opening quest and world map pipeline

Status: planned. Dependencies: tested map/asset pipeline (Phase 1), campaign/quest framework and player systems (2–4). Goal: playable introduction, reliable travel and map standards; paper design can start earlier.

## Map and geography
- [ ] Obtain verified original Forsena map/castle references; preserve shape, borders, capitals and major geography. Select only relevant strategic castles. Establish compact map scale, walkable routes, transport nodes and safe arenas/corridors (four tiles wide where possible). Do not build full continental geography before proving slice.
- [ ] Design original offshore island, settlement, farm, family home, scholar, blacksmith, merchant, tavern, dock, sanctuary and buried ruin. Name/location/dialogue choices are not yet canon. Use stock sprites/outfits; keep distinct palette per kingdom.
- [ ] Confirm real map town/spawn XMLs and load behavior; backup map, use editor compatible with actual assets. Preserve blank fixture map for tests if feasible.

## Opening quest authoring and implementation
- [ ] Write short actual dialogue/quest script from `../design/lore.md`. Start with farm chores, existing class-specific companion friendship, spouse/child and normal life. No formal combat training or prophecy.
- [ ] Offer free choice of first kingdom visit; build shared intro framework with six compact kingdom-specific civilian objectives/dialogue sets. Before curse all six civilian areas can be visited with limited conversations. Gate advanced quests, secrets and military areas. First visited does not force first conquest. In early vertical slice, use labeled placeholders for incomplete regions rather than claiming all six are finished.
- [ ] After qualifying first visit/objective and return home, Ruborooso appears seeking shelter; suggest buried ruins; interact with relic and trigger curse via effects/messages; traveler disappears. Never reveal Bulnoil/Ouroboros upfront. Ensure return trigger cannot skip story or repeat curse.
- [ ] Retired island scholar privately examines protagonist and offers false cure from manipulated scriptures. Family remains unaware. Activate main quest and access to six kingdoms; quest log guides without revealing hidden encounters. Starter companion follows voluntarily; unlock at appropriate scripted moment without duplication.
- [ ] Add shared family/scholar/merchant dialogue state by fall count. Plan scholar's required reveal at five falls independently of optional lore. No penalty timer or forced visions.

## Transportation and state
- [ ] Design shared transport routes and wilderness connections, ship from island to continent; prices/destinations and pre-curse access checks. Implement replacement transport to fallen regions via independent travelers/refugee routes. Never strand the player or prevent return to home/sanctuaries.
- [ ] Define island deterioration profiles per fall count: limited refugees, dialogue, selective environmental changes and continued core services. Prefer data-driven NPC/spawn variants rather than duplicating entire maps.

## Exit gate
Fresh campaign enters farm, can choose any available civilian introduction and return, experiences curse and scholar diagnosis once, retains access to any kingdom after tutorial. Test alternative start choices as they become available; full six verified in Phase 7. Map saves/loads, transport works, family and companion state persists. Main quests are guided without spoiling secrets. No mandatory Leonia visit, fixed conquest order or pre-curse advanced progress.
