# Bestiary

Status: **proposal, awaiting review**. Nothing here is implemented. It comes from
the owner's "Expanded Monster Bestiary" brief of 2026-12-15.

133 standard creature classes, 19 families, 38 evolutionary paths, four tiers.
59 are meant to come from Brigandine, 74 are Forsena additions.

| Document | Contents |
|---|---|
| `branches.tsv` | The one source of truth for names and paths |
| [evolutionary-hierarchy.md](evolutionary-hierarchy.md) | All 38 paths |
| [creature-families.md](creature-families.md) | Counts per family |
| [mythology-references.md](mythology-references.md) | Origins of the 74 additions and concerns |
| [combat-roles.md](combat-roles.md) | Front line, damage, support |
| [elemental-affinities.md](elemental-affinities.md) | Elements and damage types |
| [kingdom-distribution.md](kingdom-distribution.md) | Regions and difficulty by conquest |
| [../monsters.md](../monsters.md) | The owner's sheet for base models and colors |
| [../../technical/bestiary/](../../technical/bestiary/) | Schema, templates, balance, sprites, roadmap |

After editing `branches.tsv`, `mythology.tsv` or `sprite-map.tsv`, run
`bash tools/bestiary/build.sh`. It checks the counts and rebuilds the tables.

## Rules

- Every Tier 1 has at least one full path; a Tier 1 may have several Tier 2 branches.
- Each Tier 2 has exactly one Tier 3, and each Tier 3 exactly one Tier 4.
- Paths never merge; a creature has one path and one tier; there is no Tier 5.
- Additions use names from mythology, folklore or legend, not "Greater X".
- The hierarchy ranks creatures. Companions do not level or evolve.
- Ouroboros and Bulnoil are unique bosses outside the 133. So are Doppelganger
  and Leviathan until decided.

## Validation results (2026-12-15)

Counts, uniqueness and path shape match the brief. The script proves that; it
says nothing about whether names are accurate.

### Original Brigandine roster

Source: Gourry and Evil R, *Brigandine: The Legend of Forsena Character FAQ*
v2.00, a fan guide that also has a Grand Edition section
([copy used](https://www.video-games-museum.com/en/faqs/Playstation/25819-Brigandine-The-Legend-of-Forsena.pdf)).
It is one secondary source. The Grand Edition pages on GameFAQs and Fandom
refused access, and the game itself was not checked.

- **58 of 59** names appear in it, and the listed promotion paths match the brief.
- **Shaitan does not appear.** The guide gives Jinn four promotions: Dao, Marid,
  Djinni and Efreeti. Proposal: confirm in the game; otherwise relabel Shaitan as
  a Forsena addition (58 original, 75 new).
- **Lizard King is Grand Edition only**, promoted from Lizard Guard with a Golden
  Crown. The original game stops at Lizard Guard.
- **Giant paths:** the guide's text and a Fandom table seen in search results say
  Titan → Thor and Gigas → Loki, as the brief does. The guide's own tree diagram
  says the reverse. Worth confirming in the game.
- Spellings there: HolyGriff, ArchAngel, ArchDemon, Hellhound.
- Grand Edition also has a **Doppelganger** (a ghoul-like creature that copies its
  victim) and an unnamed flying jellyfish, both in the final battle. No
  **Leviathan** was found.

### Problems in the proposed additions

Nothing has been renamed or moved. Each needs a yes or no.

| Problem | Proposed correction (replacement names not yet checked) |
|---|---|
| Alraune is the German word for mandrake, so the Botanical line repeats its Tier 1 | Replace it, for example with Ghillie Dhu |
| Daeva and Div are the same word in two periods | Replace Div, for example with Nasnas |
| "Wyrm" and "Automaton" are generic words, which the brief rules out | Wyrm → Zmey; Automaton → Brazen Head |
| Lich as an undead sorcerer is modern fantasy | Keep by exception, or use Koschei |
| Ymir (ancestor of the Jotunn) and Jotunn (the race) sit in separate branches, each oddly | Replace Jotunn with a named giant, for example Surtr |
| Polyphemus, Brontes, Briareus, Chiron and others are single individuals used as classes | Accept, or decide Tier 4 (and these) are unique beings |
| Basilisk and Cockatrice are traditionally near-identical | Accept as two creatures, or replace one |
| Manticore is mostly lion; it barely belongs with scorpions | Accept, or choose another scorpion creature |
| Garuda, Agni, Kagutsuchi, Thunderbird belong to living traditions | Decide whether to use them as killable monsters |

## Contradictions with existing documents

No hard contradiction was found. These need attention:

- `gameplay.md` leaves "fixed tiers versus conquest order" open. Four tiers and the
  distribution table answer part of it, but not what happens to a companion
  recruited early.
- About 30 knight recruits are planned (`gameplay.md`); which of the 133 they are
  is undecided.
- The current prototype has roles but no elements or tiers
  (`scripts/lib/forsena/10_companions.lua`).
- The island's farm animals are ordinary wildlife outside this bestiary.

## Unresolved decisions

1. Shaitan's classification, and the Giant paths.
2. The corrections in the table above.
3. Are Tier 4 creatures unique, or rare species?
4. Doppelganger and Leviathan.
5. Role and element for each creature.
6. Which creatures can be recruited, and by what rule.
7. Sprites: accept substitutes, recolor, or allow custom client art.
8. Public repository: the list uses names from a commercial game.
