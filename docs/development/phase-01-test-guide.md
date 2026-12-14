# Phase 1 in-game tests

Restart `canary.exe`, then use a **normal** character (Amelia), not GOD: GOD takes no damage and skips checks. Say the commands in the default chat. `!forsena help` lists them. Fill in the Result column.

| # | Steps | Expected | Result |
|---|---|---|---|
| 1 | `!forsena squad front damage support` | Three creatures appear and follow you | |
| 2 | Walk far away, then `!forsena recall` | They keep up or teleport to you; no duplicates | |
| 3 | `!forsena dummy`, attack it | All three attack it; the support one heals the hurt | |
| 4 | Let a companion die, then `!forsena status` and, after 10 s, `squad` again | It shows `down` and does not come back | |
| 5 | `!forsena revive` | The downed companion returns | |
| 6 | Log out and in | The squad returns once; a downed one stays down | |
| 7 | `!forsena checkpoint on`, then `dummy` several times and let them kill you | Teleport to temple, full health and mana, no death screen, no XP or item loss | |
| 8 | Repeat 7 with `!forsena checkpoint here` set elsewhere | You return to that tile | |
| 9 | `!forsena knight`, kill it with companions helping | It says "I yield.", a friendly knight stays, no corpse; reward message once ever | |
| 10 | `!forsena bond`, hit the ruler first | No damage until both guards die | |
| 11 | `!forsena modal`, choose a squad | Window opens and the squad is summoned | |
| 12 | `!forsena quest` three times, restart the server between | Quest log shows the step; it survives restart | |
| 13 | `!forsena xp off`, kill a dummy, hit things | No experience or skill progress | |
| 14 | `!forsena outfit 94 0 114 132` | Note which of head, body, legs and feet change colour | |
| 15 | `!forsena corridor`, walk in with three companions and a dummy at the far end | Companions get through and do not block you | |

`!forsena clear` removes test creatures. `!forsena dismiss`, `checkpoint off` and `xp on` undo the switches.
