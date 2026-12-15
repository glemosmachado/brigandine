# Bestiary roadmap

| Step | Content | Fits project phase | Status |
|---|---|---|---|
| A | Verify roster, paths, mythology, names, counts | 1 (research) | Partly done; see the design README |
| B | Documentation | 1 | Written, awaiting review |
| C | Sprite audit, including viewing each candidate | 1–3 | Mapping drafted; nothing viewed |
| D | Schema, templates, tier balance, encounter contracts | 3–4 | Not started |
| E | Small prototype across families, roles and tiers | 3–4 | Not started |
| F | All creatures, armies, wildlife, guards, companions | 6–7, one kingdom first | Not started |

Do not build all 133 before E works, and do not change the client without approval.

## Technical risks

1. **Sprites.** Most candidates have no color layer, several tiers share one
   sprite, and some creatures (centaurs, several birds) have no good candidate.
2. **Volume.** 133 creatures need numbers, abilities and testing.
3. **Companion variants.** Type count grows with role ranks.
4. **Pathfinding** with three companions and large enemy groups is untested.
5. **Sources.** The roster rests on one fan guide.
