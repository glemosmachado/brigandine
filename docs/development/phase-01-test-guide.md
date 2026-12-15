# Phase 1 in-game tests

Restart `canary.exe`, then use a **normal** character (Amelia), not GOD: GOD takes no damage and skips checks. Say the commands in the default chat. `!forsena help` lists them. Fill in the Result column.

| # | Steps | Expected | Result |
|---|---|---|---|
| 1 | `!forsena squad front damage support` | Three creatures appear and follow you | |
| 2 | Walk far away, then `!forsena recall` | They keep up or teleport to you; no duplicates | |
| 3 | `!forsena dummy`, attack it | All three attack it; the support one heals the hurt | |
| 4 | `!forsena dummy 8` and let a companion die, then `!forsena status` and, after 10 s, `squad` again | It shows `down` and does not come back | |
| 5 | Wait 10 seconds after combat, then `!forsena revive` | The downed companion returns | |
| 6 | Log out and in | The squad returns once; a downed one stays down | |
| 7 | `!forsena checkpoint on`, then `!forsena dummy 8` (repeat) and let them kill you | Teleport to temple, full health and mana, no death screen, no XP or item loss | |
| 8 | Repeat 7 with `!forsena checkpoint here` set elsewhere | You return to that tile | |
| 9 | `!forsena knight`, kill it with companions helping | It says "I yield.", a friendly knight stays, no corpse; reward message once ever | |
| 10 | `!forsena bond`, hit the ruler first | No damage until both guards die | |
| 11 | `!forsena modal`, choose a squad | Window opens and the squad is summoned | |
| 12 | `!forsena quest` three times, restart the server between | Quest log shows the step; it survives restart | |
| 13 | Note your weapon skill %, `!forsena xp off`, attack a dummy for a minute | Skill % does not move. Test enemies give no experience, so XP cannot be checked yet | |
| 14 | `!forsena outfit 94 0 114 132` | Note which of head, body, legs and feet change colour | |
| 15 | `!forsena corridor`, walk in with three companions and a dummy at the far end | Companions get through and do not block you | |

`!forsena clear` removes test creatures. `!forsena dismiss`, `checkpoint off` and `xp on` undo the switches.

## Extra tests

| # | Steps | Expected | Result |
|---|---|---|---|
| 16 | With checkpoint on, `!forsena bond`, kill one guard, then let the rest defeat you | You recover; ruler and both guards are back at full health | |
| 17 | After test 9, restart the server | The surrendered knight is standing where it yielded (`!forsena clear` removes it) | |
| 18 | `!forsena item`, look at the sword, then use it on a dummy | Name, attack 61 and description show in the client | |
| 19 | Watch the server console during tests 1-5 | Note how often `task context cannot be empty` appears | |

## Campaign state (GOD character, with Amelia online)

Back up first: `powershell -File tools\campaign-save.ps1 backup before-tests` (restore steps: `../technical/campaign.md`).

| # | Command (say as GOD) | Expected | Result |
|---|---|---|---|
| 20 | `/campaign Amelia, start` | Status shows started, 0 fallen; Amelia's quest log has "Project Forsena" | |
| 21 | `/campaign Amelia, stone, 1` | Refused: ruler still holds the stone | |
| 22 | `/campaign Amelia, knight, 1, 1` (then 2 and 3), `ruler, 1`, `stone, 1` | Fallen 1, tier 1; quest text says five remain | |
| 23 | Restart the server, `/campaign Amelia, status` | Same state | |
| 24 | `/campaign Amelia, reset, confirm` | Back to not started; quest gone; character and items untouched | |

## Test arena (optional, replaces test 15's temporary walls)

| # | Steps | Expected | Result |
|---|---|---|---|
| 25 | In `config.lua` set `mapName = "arena"`, restart, summon the squad and walk east into the corridor | Two enemies at the far end; companions get through. Set `mapName = "blank"` again afterwards | |

## Progression and dungeon (as Amelia, after test 20's `/campaign Amelia, start`)

Test 14 now spawns a monster and an NPC side by side; a fifth number picks the looktype, e.g. `!forsena outfit 94 0 114 132 129`.

| # | Steps | Expected | Result |
|---|---|---|---|
| 26 | `!forsena dungeon`, kill both elites to the east | A knight appears only after the second elite dies | |
| 27 | Enter again after killing one elite | That elite does not return; the ordinary enemy does | |
| 28 | Beat the knight, then `!forsena dungeon` again and kill both elites; beat the second knight, then repeat | Knight 2 fights to the death, knight 3 surrenders; `/campaign Amelia, status` counts 3 in kingdom1 and no knight returns | |
| 29 | `!forsena element fire`, then `element wind`, then `element respec` with 100+ gold | Rank rises with a free point; second branch refused; respec refunds and takes gold | |
| 30 | `!forsena sanctuary gate`, checkpoint on, let enemies defeat you | You wake at 32106,32106 | |

## Element bonus and XP (checked headlessly only in part)

| # | Steps | Expected | Result |
|---|---|---|---|
| 31 | With a free point, `!forsena element fire`, `!forsena dummy`, then hit it with a fire attack before and after learning a rank | Fire damage about 5% higher per rank; other damage unchanged | |
| 32 | After `/campaign Amelia, start`, kill a test enemy with a sword | No XP and no skill gain | |

## Boss door and difficulty (as Amelia)

| # | Steps | Expected | Result |
|---|---|---|---|
| 33 | Stand in the open with 8 free tiles to the east, `!forsena dungeon` | A walled room to the east; its door opens when both elites die; `!forsena dungeon leave` removes the walls | |
| 34 | Fell a kingdom (`/campaign`), enter again | Dungeon enemies have 10% more health per fallen kingdom | |

| # | Steps | Expected | Result |
|---|---|---|---|
| 35 | `!forsena dungeon`, log out, log back in near the same spot | No leftover walls or dungeon enemies | |
| 36 | After test 28, `!forsena dungeon` again and kill both elites; say `hi`, then `fight` to the ruler | The ruler waits peacefully until you say fight, then turns hostile with two guards; after the kill, `/campaign Amelia, status` shows the ruler defeated and they do not return | |
| 37 | First time you beat the dungeon knight (test 28) | You receive 100 gold; never again for that character until a campaign reset | |
| 38 | Compare hits taken from a dungeon enemy before and after a kingdom falls | About 10% more damage per fallen kingdom | |
| 39 | After killing the ruler in test 36, use the lever in the boss room | Message says the stone breaks; `/campaign Amelia, status` shows kingdom1 destroyed; the dungeon then refuses entry | |
| 40 | `!forsena tree`, pick a branch, press Select; open it again and pick respec | Window shows branch, rank and free points; the choice applies; respec takes 100 gold | |
| 41 | `!forsena merchant`, say `hi`, `trade`, buy a potion; then try to buy more than your gold allows | Purchase takes the listed gold; the second is refused | |
| 42 | In test 36, attack the ruler before killing the two guards by the door | The ruler takes no damage until both guards are dead | |
| 43 | In test 39, use the lever with knights still unbeaten | A warning gives the number; Cancel keeps the stone, Break fells the kingdom | |
| 44 | After kingdom1 falls (test 39 or 43), `/campaign Amelia, status` | Unbeaten knights 4 and 5 show a fate | |
| 45 | `!forsena dungeon 2` (up to 6), play it through | Same as the first dungeon, recorded under that kingdom | |
| 46 | `!forsena finale` with fewer than six stones; then fell all six with `/campaign` and run it, kill the boss, run it again | Refused, then Bulnoil, then Ouroboros, then "the story is finished" | |
| 47 | Make two dungeon knights surrender in different places, restart the server | Both surrendered knights are standing where they yielded | |
| 48 | `!forsena shrine`, let a companion die, wait out combat, use the shrine; later let enemies defeat you with checkpoint on | The companion returns and you wake where you stood when you used the shrine | |
| 49 | While being attacked, try `!forsena sanctuary home`, `!forsena dungeon` and the shrine | All three are refused; downed companions stay down | |
| 50 | Watch a challenged ruler, then kill the guards | A blue shimmer while the guards live; "The bond is broken!" after the last one dies | |
| 51 | Fell one or two kingdoms, then challenge another ruler | One extra guard per fallen kingdom, at most two | |
| 52 | After a campaign reset, say `!forsena intro` six times | Five placeholder story lines in order, then "The opening is finished."; the campaign is started | |
| 53 | Fell five kingdoms with `/campaign` or by playing them, then log out and in | The scholar line appears when the fifth falls, and not again after login | |
| 54 | With `mapName = "island"` (line 395 of `config.lua`), restart the server and log in. Walk to the farmhouse (northwest) | The front door opens; the kitchen is on the east side; the roof disappears once you are inside | |
| 55 | Use the stairs in the house, up and then down | Two beds in one room and one in the child's room upstairs; you come back down without getting stuck | |
| 56 | Visit the animal pen, wheat field, vegetable patch, orchard, ruin and beach | Animals wander and never attack; fences block; gates are open; the sea cannot be walked on | |
| 57 | Make the first dungeon knight surrender, then visit the dungeon again | The yielded knight stands just south of the boss room, and the next knight or ruler has the room to itself | |
| 58 | Say `hi` to Wren and Tomi at home, then ask each about `news` | Both answer; each highlighted word gets its own reply | |
| 59 | Walk east to Saltmeadow: tavern, shop, smithy, scholar's house, square and dock | Every door opens and every sign can be read | |
| 60 | Say `hi` to Hobb, Brann, Oren, Ada and the merchant; with the merchant say `trade` | Everyone answers and the merchant's shop window opens | |
| 61 | Fell one kingdom, then ask Wren, Oren and Hobb about `news` | Their answer changes; none of them says the farmer did it | |
| 62 | Restart the server, then "look" at things around the farm and village (the stew pan, the fence planks, the crates in the shop) | Each has its own description; the sheep pen has a gap in its south side | |
| 63 | In the village square, "look" at the shrine stone, the shells and flowers at its foot, the well and the memorial bench; ask Wren, Tomi and Oren about `shrine` and `harvest`, and Oren about `gods` | Each object has its own description and each word gets a reply | |

The island's names (Saltmeadow, the Salt Cask, Wren, Tomi, Oren, Brann, Hobb,
Ada) and all their lines are placeholders awaiting your approval.
