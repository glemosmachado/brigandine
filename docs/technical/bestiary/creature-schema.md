# Creature schema (proposed)

A project data contract, not Canary configuration fields. One Lua row per creature.

| Field | Notes |
|---|---|
| id | Stable identifier, never the display name |
| name | Display name |
| family, tier, branch | From `branches.tsv` |
| predecessor, successor | Classification only, not evolution |
| origin, mythology | Brigandine or Forsena; source tradition |
| role, element | See the design documents |
| health, speed | From the tier baseline plus modifiers |
| template | Shared combat template and its parameters |
| defenses, resistances, weaknesses | |
| abilities | References to shared abilities |
| appearance | lookType and colors, verified |
| regions | |
| recruit | Eligibility and source |
| loot | Gold only, per the economy rules |

Monster types are built from these rows with `Game.createMonsterType`, as the
current prototype does. Validate on boot: unique ids, valid references, tier rules.
