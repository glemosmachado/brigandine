# Phase 0: Foundation (Canary 3.x, disable-first) — repo-verified

**Goal:** turn this specific running Canary global into an empty, stable world
without ever losing a bootable server.

**Build facts this doc is written against:**
- Canary 3.x (opentibiabr), prebuilt `canary.exe` + full `src/` present.
- `dataPackDirectory = "data-otservbr-global"`, `coreDirectory = "data"`.
- TWO datapacks load at once: `data/` and `data-otservbr-global/`.
- `data-canary/` (20 MB) is NOT loaded while dataPackDirectory points at the
  global pack. Ignore it entirely.
- DB creds already set: `config.lua:417` — otserv / root / blank. XAMPP is
  installed at `C:\xampp` (needed for the AAC website + DB).
- To boot: start Apache and MySQL in XAMPP, then run `canary.exe` from the
  server folder. The client in `Cliente 14.02` logs in through 127.0.0.1.

**Prime rule:** one change, one restart, one commit. Boots clean, commit.

**Terminology correction up front:** "zero errors" is NOT achievable. With no
monsters, `loadBoostedCreature` and `loadBoostedBoss` log warnings every boot.
They return cleanly and break nothing. The real bar is **"zero errors,
known-benign warnings only."**

---

## 0.0 Safety net

- [x] `git init` and commit vanilla: `4d6a9cb`, pushed to the private repo
      `glemosmachado/brigandine`.
- [x] `.gitignore` excludes `build/` (5.7 GB), `*.pdb`, `*.exe`. The vanilla
      commit is 5,920 files, about 59 MB.
- [x] `config.lua` is listed in `.gitignore:374` but was force-added, so it is
      tracked. Any password or webhook added to it will be committed.
- [x] The map `otservbr.otbm` stays ignored: at 183 MB it is over GitHub's
      100 MB file limit, so do not un-ignore it. Verified copy:
      `D:\otserv\otservbr-vanilla.otbm`.
- [x] `data/`, `data-otservbr-global/` and `config.lua` copied to `_reference/`
      outside the repo. Lookup copy.
- [x] Database dumped before booting: `_reference/db/otserv-before-boot.sql`.
      It holds account data, so keep it out of Git.
- [x] Vanilla boots: server online, 0 errors, 1 benign warning ("MySQL host,
      user, password, database or port not provided", caused by the blank DB
      password). The login service answers at `http://127.0.0.1/login.php`.
- [x] Log in with the client and enter the world. Baseline proven: the server
      log shows "GOD has logged in. (Protocol: 1405)" on 2026-11-30 at 23:21.

**Commit:** `chore: vanilla baseline` (done)

---

## 0.1 Disable interlocked systems (config.lua) — CORRECTED KEY LIST

Verified against `src/config/config_enums.hpp`. Only these keys actually exist:

- [x] Prey: `preySystemEnabled = false` (config.lua:121)
- [x] Hazard: `toogleHazardSystem = false` (SIC — misspelled in Canary itself,
      config.lua:197). Copy the typo exactly.
- [x] Rewards: `rewardChestCollectEnabled = false`, `toggleReceiveReward = false`
- [x] Legacy raids: `disableLegacyRaids = true` (config.lua:469). This switches
      off the XML raids only. The Lua raids are handled in 0.2.

**Systems with NO config toggle (do not invent keys):**

- [x] Forge: no `toggleForge`. Engine-level. Starve it instead (no dust/sliver
      loot once monsters are gone). Real off-switch only via `src/` patch.
- [x] Market: no toggle. Starve it (no depot access) or patch `src/`.
- [x] Bestiary/Bosstiary: no toggle. Self-neutralizes once monsters are gone.
- [x] Charms: no config key. Logic lives in
      `data/scripts/systems/bestiary_charms.lua` (disable the file in 0.4).
- [x] Imbuements: no master toggle. The real off switch is reducing
      `data/XML/imbuements.xml` to an empty root element:
      `<?xml version="1.0" encoding="UTF-8"?>` then `<imbuements/>`.
      **Never leave it 0 bytes** — that fails to parse and
      `canary_server.cpp:392` stops the boot.

**Familiars: LEAVE ON** (possible companion base later). See the 0.5 caveat.

**Commit:** `chore: disable available side-systems`

> Forge and Market have no clean off switch. Accept starving them for now.
> `src/` and `build/` are both present, so a recompile is available later if
> starving proves insufficient. Not now.

---

## 0.2 Empty the world (spawns)

- [x] Reduce `world/otservbr-monster.xml` to a valid empty root:
      `<?xml version="1.0"?>` then `<monsters/>`. A 0-byte file does not stop
      the boot, but logs an error every time and fails the 0.7 bar.
- [x] `toggleMapCustom = true`, so custom spawns load too.
      `world/custom/otservbr-custom-monster.xml` is already `<monsters />` in
      this repo: confirm, no edit needed.
- [x] `disableLegacyRaids = true` already set in 0.1 (XML raids only).
- [x] **Lua raids:** move `data-otservbr-global/scripts/raids/` (21 files) out
      of `scripts/`. `data/scripts/globalevents/raids.lua` rolls them on a
      timer, so they can spawn monsters even with empty spawn XMLs. Renaming
      the folder in place does nothing: the loader is recursive.
- [x] Rename `data-otservbr-global/scripts/world_changes/grimvale_respawn_event.lua`
      with a leading `#`. It spawns monsters from code on startup.
- [x] **Keep the `monster/` folder itself.** `canary_server.cpp:413` throws
      FailedToInitializeCanary on a missing folder. Empty is fine, deleted is a
      hard boot failure.
- [x] Boot. Map should be lifeless. (10 quest-spawned monsters remained until
      0.4 disabled the quests; the count is now 0.)

**Commit:** `chore: empty spawns`

---

## 0.3 Neutralize NPCs

- [x] Reduce BOTH `world/otservbr-npc.xml` and
      `world/custom/otservbr-custom-npc.xml` (this one has real NPCs in it) to
      `<?xml version="1.0"?>` then `<npcs/>`. Not 0 bytes.
- [x] Rename with a leading `#` the scripts that spawn NPCs from code, under
      `data-otservbr-global/scripts/`: `globalevents/spawn/rashid.lua`,
      `world_changes/oriental_trader.lua` and
      `world_changes/spawns_npc_by_time.lua`. The vanilla boot log shows Rashid
      and Valindara arriving this way.
- [x] **Keep the `npc/` folder** (`canary_server.cpp:414`, same missing-folder
      boot failure rule).
- [x] Boot. No NPCs.

**Commit:** `chore: remove npc spawns`

---

## 0.4 Strip scripts — use Canary's built-in disable

- [x] Canary skips any file whose name starts with `#` and logs it as
      `[disabled]` (`scripts.cpp:107-116`). Rename in place. Reversible, and the
      file stays next to its siblings.
- [x] **Per-file only.** `file.front()` is checked, so renaming a FOLDER to
      `#quests` does nothing. Folders still have to be moved out.
- [x] Disable the 971 quest scripts (move the folder; `#` won't work on it).
- [x] Disable stock spells (174 in `data/`). You are building milestone-driven
      abilities, so stock spells go, with the one exception below.
- [x] **KEEP `data/scripts/spells/familiar/`** (4 summon spells). Without them
      familiars cannot be summoned. Also keep
      `data-otservbr-global/monster/familiars/`, which defines the creatures
      they summon. Casting needs level 200 and a premium account.
- [x] Disable `data/scripts/systems/bestiary_charms.lua` (the charms off-switch).
- [x] **DO NOT blanket-strip talkactions.** `/reload` and `/goto` live there and
      you need them. Disable selectively.
- [x] Boot in batches, read the console after each.

**Done on this repo.** Disabled content lives in `data/_disabled/` and
`data-otservbr-global/_disabled/` (neither folder is loaded). Some monsters,
including familiars, cast stock or quest spells, so those files are kept in
`scripts/spells/monster_dependencies/` in both packs. The player spells there
are set to `needLearn(true)` so ordinary characters cannot cast them.
The boot log shows 44 `registerWheelSpellTable` warnings (the skill wheel
refers to removed spells). They are expected, as is the blank-DB-password
warning.

**Commit:** `chore: disable stock quests spells and charms`

---

## 0.5 Vocations reset

- [x] Collapse to a single placeholder vocation. **Keep id 0 "None."** Loader is
      tolerant.
- [x] **Familiars:** give the placeholder one of the ids that
      `data/XML/familiars.xml` already references (1–8, e.g. 4) and leave that
      file untouched. Its entries for that id remain as the companion base.
      Entries for removed ids are inert: the loader only checks that the id is
      in range, not that the vocation exists.
- [x] **Keep the placeholder's stock name and `baseid`** (e.g. id 4, baseid 4,
      "Knight"). The summon spell matches vocations by name, and the familiar is
      picked by base id (`data/libs/systems/familiar.lua`). If you rename it,
      update `spell:vocation(...)` in the matching familiar spell.
- [ ] **Character creation is OUTSIDE this repo.** Canary has no in-server
      creation path; it's the AAC on XAMPP plus the `players` table. So the
      placeholder vocation must exist in BOTH the vocation XML and the website/DB.
- [ ] Confirm a character on the placeholder vocation logs in.

**Done on this repo.** `vocations.xml` now holds only id 0 "None" and id 4
"Knight" (the placeholder). The three existing characters were moved from
their old vocations to id 4 in the database: Dryst 8, Amelia 5 and Vincent 7
(old ids, for reference). The pre-change dump is
`_reference/db/otserv-before-0.5.sql`.

**Still open (needs you):**

- [ ] Log in with one of the moved characters and confirm it loads.
- [ ] Website character creation: MyAAC copies new characters from a sample
      character (`character_samples` in the website's `config.php`, e.g.
      `4 => 'Knight Sample'`), and the database has no "Sample" characters, so
      creation does not work today. Needs a decision before 0.7.

**Commit:** `chore: placeholder vocation`

> Never touch items.xml. Loaded fatally at `canary_server.cpp:395`. (This build
> has no items.otb.)

---

## 0.6 Blank map — REWRITTEN (the original step was wrong)

There is NO temple/spawn key in config.lua. The enum only has `MAP_NAME`,
`MAP_AUTHOR`, `MAP_DOWNLOAD_URL`, `TOGGLE_MAP_CUSTOM`, `TOGGLE_DOWNLOAD_MAP`.

- [x] **CRITICAL FIRST:** set `toggleDownloadMap = false`. Per `map.cpp:35`, if
      the OTBM named by `mapName` is missing and this toggle is on, Canary
      curl-downloads the 183 MB `otservbr.otbm` from GitHub at boot. Delete the
      map with this on and it silently returns.
- [x] Set `toggleMapCustom = false` (config.lua:405). Otherwise every `.otbm` in
      `world/custom/` (currently the 1.3 MB `otservbr-custom.otbm`) still loads
      alongside your blank map (`canary_server.cpp:204`).
- [x] Temple/spawn position lives in the **OTBM town list**, set in RME, not in
      config. Each player's `town_id` lives in the **DB**.
- [x] Build a small test map in RME (see gate below), set a town on a tile,
      point `mapName` at it, set player town accordingly in the DB.
- [x] **Companion XMLs:** the OTBM header names its own monster, npc, house and
      zone files, resolved in the same folder as the `.otbm`
      (`iomap.cpp:92-108`). The stock map names `otservbr-*.xml`; a new map
      names whatever RME wrote into it, so check what appears on save. Keep
      those files in `world/` beside the new map, each with a valid empty root
      (`<monsters/>`, `<npcs/>`, `<houses/>`, `<zones/>`). A missing file logs
      an error on every boot.
- [x] If the header omits a name, Canary falls back to `<mapName>-monster.xml`
      (etc.) with NO folder prefix, so it looks in the server's working
      directory, not `world/` (`iomap.hpp:32-90`).
- [x] Boot. Fresh character spawns on your tile. (Verified in game: the GOD character logs in onto the dirt island.)

> **Effort gate:** 0.6 depends on getting RME running against Canary 14.02
> assets. That's its own chore, outside this repo, and it's the slow part of
> Phase 0. Everything above (0.0–0.5) is one to two evenings. Budget 0.6
> separately.

**Done on this repo without RME.** `docs/make_blank_map.ps1` generates `world/blank.otbm`
(a 32x32 dirt island at 32096,32096,7 with town 1 "Test Island", temple
32112,32112,7) plus the four `blank-*.xml` companions. `mapName = "blank"`, and the
four existing characters were moved to town 1 at the temple position in the DB
(pre-change dump: `_reference/db/otserv-before-0.6.sql`). Boot test: the town and
temple tile load, the old map is gone, 0 monsters, 0 NPCs, 0 errors. Expected
warnings: 44 skill-wheel, 37 `loadLuaMapBookDocument` (scripted books pointing at
old-map tiles) and the blank-password one. The 183 MB `otservbr.otbm` is still on
disk, unused and git-ignored. Replace the island with an RME-built map whenever you
want; the steps above still apply.

**Commit:** `feat: blank test map`

---

## 0.7 Pass criteria (reworded to be achievable)

- [x] Server boots with **zero errors, known-benign warnings only** (the boosted
      creature/boss warnings are expected with no monsters and are fine).
- [x] You log in onto a blank map.
- [x] No monsters, no NPCs, quests/spells/charms disabled.
- [x] Placeholder vocation works (Amelia, a Knight, logs in and plays on the island).
- [ ] Character creation works via AAC. Setup done, form not yet tested: a hidden
      "Knight Sample" player (id 11, vocation 4) exists and `config.local.php` has
      `character_samples = array(0 => 'Knight Sample')`. The sample itself logs in fine.
      Tick this once a character made through the website form logs in.
- [x] Every step is a commit.

**Final commit:** `feat: clean slate (phase 0 complete)`

---

## 0.8 Delete pass (done) — audit confirmed correct

Only after the world is empty and stable, physically delete the dormant files.
Boot after each batch. Disabled state already proved the content inert, so any
break is a stale reference, easy to find.

- [x] Batch 1: `data-otservbr-global/_disabled/` and `data/_disabled/` (raids, quests, stock spells).
- [x] Batch 2: the five `#`-renamed scripts (rashid, grimvale respawn, oriental trader,
      spawns npc by time, bestiary charms). Stock `#extended_opcode.lua` and `#example.lua` kept.
- [x] Batch 3: stock `otservbr.otbm` (183 MB, git-ignored). Byte-identical backup at
      `D:\otserv\otservbr-vanilla.otbm`.
- Boot after each batch: same 82 benign warnings, `monsters=0 npcs=0`, temple tile present.
- Kept on purpose: `world/otservbr-*.xml` (empty companions of the stock map, harmless).
- Anything deleted can come back from git history (`4d6a9cb` is the vanilla baseline).

---

## Do NOT touch (audit confirmed fatal if removed)

- `items.xml` — `canary_server.cpp:395`, fatal. (No `items.otb` in this build.)
- `appearances.dat` (client assets) — `canary_server.cpp:385`, fatal.
- `data/scripts/lib` — loads before everything else.
- `monster/` and `npc/` FOLDERS — must exist even when empty
  (`canary_server.cpp:413-414`).
- `imbuements.xml` / `familiars.xml` as FILES — must exist and parse. An empty
  root element is valid; a 0-byte file stops the boot.
- The compiled `canary.exe`. It works. Do not recompile unless Forge/Market
  starving proves insufficient.

---

## Known unresolved (decide as you go)

1. **Forge + Market** have no clean off switch. Default plan: starve them.
   Escalation path: patch `src/` and recompile (both are present).
2. **RME against 14.02 assets** for 0.6 is an external setup chore. Not blocking
   0.0–0.5.
