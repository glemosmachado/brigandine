# Monsters: base models and colors

The owner's sheet for choosing how each creature looks. Names and paths come from
`bestiary/branches.tsv`; `*` marks a Forsena addition.

For each creature write:

- **Base model:** a Tibia creature or outfit by name, or a `lookType` number.
- **Head, Body, Legs, Feet:** a color number (0 to 132) or words like `dark red`.
  Write `-` to keep the original colors.
- **Notes:** anything else.

Colors only work on sprites with a color layer. See
[the sprite mapping](../technical/bestiary/tibia-sprite-mapping.md) for suggested
models and which of them can be recolored.

## Aquatic

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Merman | 1 | - | | | | | | |
| Triton | 2 | Merman | | | | | | |
| Poseidon | 3 | Triton | | | | | | |
| Dagon* | 4 | Poseidon | | | | | | |
| Vodyanoy* | 2 | Merman | | | | | | |
| Nix* | 3 | Vodyanoy | | | | | | |
| Proteus* | 4 | Nix | | | | | | |

## Avian

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Roc | 1 | - | | | | | | |
| Phoenix | 2 | Roc | | | | | | |
| Bennu* | 3 | Phoenix | | | | | | |
| Simurgh* | 4 | Bennu | | | | | | |
| Thunderbird* | 2 | Roc | | | | | | |
| Anzu* | 3 | Thunderbird | | | | | | |
| Garuda* | 4 | Anzu | | | | | | |

## Botanical

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Mandrake | 1 | - | | | | | | |
| Man-Eater | 2 | Mandrake | | | | | | |
| Alraune* | 3 | Man-Eater | | | | | | |
| Dryad* | 4 | Alraune | | | | | | |

## Canine

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Hell Hound | 1 | - | | | | | | |
| Fenrir | 2 | Hell Hound | | | | | | |
| Garmr* | 3 | Fenrir | | | | | | |
| Cerberus* | 4 | Garmr | | | | | | |
| Barghest* | 2 | Hell Hound | | | | | | |
| Black Shuck* | 3 | Barghest | | | | | | |
| Cadejo* | 4 | Black Shuck | | | | | | |

## Celestial

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Angel | 1 | - | | | | | | |
| Archangel | 2 | Angel | | | | | | |
| Seraph | 3 | Archangel | | | | | | |
| Lucifer | 4 | Seraph | | | | | | |
| Virtue* | 2 | Angel | | | | | | |
| Cherub* | 3 | Virtue | | | | | | |
| Ophanim* | 4 | Cherub | | | | | | |

## Centaur

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Centaur | 1 | - | | | | | | |
| High Centaur | 2 | Centaur | | | | | | |
| Ichthyocentaur* | 3 | High Centaur | | | | | | |
| Chiron* | 4 | Ichthyocentaur | | | | | | |

## Construct

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Clay Golem | 1 | - | | | | | | |
| Stone Golem | 2 | Clay Golem | | | | | | |
| Bronze Golem | 3 | Stone Golem | | | | | | |
| Talos | 4 | Bronze Golem | | | | | | |
| Homunculus* | 2 | Clay Golem | | | | | | |
| Automaton* | 3 | Homunculus | | | | | | |
| Galatea* | 4 | Automaton | | | | | | |

## Demonic

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Demon | 1 | - | | | | | | |
| Archdemon | 2 | Demon | | | | | | |
| Satan | 3 | Archdemon | | | | | | |
| Lilith | 4 | Satan | | | | | | |
| Incubus* | 2 | Demon | | | | | | |
| Cambion* | 3 | Incubus | | | | | | |
| Asmodeus* | 4 | Cambion | | | | | | |
| Succubus* | 2 | Demon | | | | | | |
| Lamia* | 3 | Succubus | | | | | | |
| Abyzou* | 4 | Lamia | | | | | | |

## Dragon

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Dragon | 1 | - | | | | | | |
| Red Dragon | 2 | Dragon | | | | | | |
| Salamander | 3 | Red Dragon | | | | | | |
| Tarasque* | 4 | Salamander | | | | | | |
| White Dragon | 2 | Dragon | | | | | | |
| Fafnir | 3 | White Dragon | | | | | | |
| Nidhogg* | 4 | Fafnir | | | | | | |
| Lindworm* | 2 | Dragon | | | | | | |
| Wyrm* | 3 | Lindworm | | | | | | |
| Jormungandr* | 4 | Wyrm | | | | | | |

## Equine

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Unicorn | 1 | - | | | | | | |
| Pegasus | 2 | Unicorn | | | | | | |
| Sleipnir* | 3 | Pegasus | | | | | | |
| Qilin* | 4 | Sleipnir | | | | | | |
| Nightmare | 2 | Unicorn | | | | | | |
| Kelpie* | 3 | Nightmare | | | | | | |
| Each-Uisge* | 4 | Kelpie | | | | | | |

## Giant

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Giant | 1 | - | | | | | | |
| Titan | 2 | Giant | | | | | | |
| Thor | 3 | Titan | | | | | | |
| Ymir* | 4 | Thor | | | | | | |
| Gigas | 2 | Giant | | | | | | |
| Loki | 3 | Gigas | | | | | | |
| Jotunn* | 4 | Loki | | | | | | |
| Cyclops* | 2 | Giant | | | | | | |
| Polyphemus* | 3 | Cyclops | | | | | | |
| Brontes* | 4 | Polyphemus | | | | | | |
| Ettin* | 2 | Giant | | | | | | |
| Hecatoncheir* | 3 | Ettin | | | | | | |
| Briareus* | 4 | Hecatoncheir | | | | | | |

## Gryphon

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Gryphon | 1 | - | | | | | | |
| Holygriff | 2 | Gryphon | | | | | | |
| Hippogriff* | 3 | Holygriff | | | | | | |
| Sphinx* | 4 | Hippogriff | | | | | | |

## Hydra

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Hydra | 1 | - | | | | | | |
| Tiamat | 2 | Hydra | | | | | | |
| Orochi* | 3 | Tiamat | | | | | | |
| Typhon* | 4 | Orochi | | | | | | |

## Jinn

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Jinn | 1 | - | | | | | | |
| Djinni | 2 | Jinn | | | | | | |
| Peri* | 3 | Djinni | | | | | | |
| Aeolus* | 4 | Peri | | | | | | |
| Efreeti | 2 | Jinn | | | | | | |
| Kagutsuchi* | 3 | Efreeti | | | | | | |
| Agni* | 4 | Kagutsuchi | | | | | | |
| Marid | 2 | Jinn | | | | | | |
| Undine* | 3 | Marid | | | | | | |
| Aegir* | 4 | Undine | | | | | | |
| Dao | 2 | Jinn | | | | | | |
| Gnome* | 3 | Dao | | | | | | |
| Geb* | 4 | Gnome | | | | | | |
| Shaitan | 2 | Jinn | | | | | | |
| Daeva* | 3 | Shaitan | | | | | | |
| Div* | 4 | Daeva | | | | | | |

## Reptilian

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Lizard Man | 1 | - | | | | | | |
| Lizard Guard | 2 | Lizard Man | | | | | | |
| Lizard King | 3 | Lizard Guard | | | | | | |
| Basilisk* | 4 | Lizard King | | | | | | |

## Scorpion

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| G-Scorpion | 1 | - | | | | | | |
| Death Needle | 2 | G-Scorpion | | | | | | |
| Manticore* | 3 | Death Needle | | | | | | |
| Aqrabuamelu* | 4 | Manticore | | | | | | |

## Spirit

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Pixie | 1 | - | | | | | | |
| Fairy | 2 | Pixie | | | | | | |
| Sylph* | 3 | Fairy | | | | | | |
| Banshee* | 4 | Sylph | | | | | | |

## Undead

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Ghoul | 1 | - | | | | | | |
| Vampire | 2 | Ghoul | | | | | | |
| Vampire Lord | 3 | Vampire | | | | | | |
| Strigoi* | 4 | Vampire Lord | | | | | | |
| Draugr* | 2 | Ghoul | | | | | | |
| Revenant* | 3 | Draugr | | | | | | |
| Lich* | 4 | Revenant | | | | | | |

## Wyvern

| Creature | Tier | Comes after | Base model | Head | Body | Legs | Feet | Notes |
|---|---|---|---|---|---|---|---|---|
| Wyvern | 1 | - | | | | | | |
| Couatl | 2 | Wyvern | | | | | | |
| Bahamut | 3 | Couatl | | | | | | |
| Zilant* | 4 | Bahamut | | | | | | |
| Cockatrice* | 2 | Wyvern | | | | | | |
| Amphisbaena* | 3 | Cockatrice | | | | | | |
| Apep* | 4 | Amphisbaena | | | | | | |
