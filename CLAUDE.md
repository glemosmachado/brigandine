# Project Forsena | Claude Code instructions

Project Forsena is a single-player, non-linear, milestone-driven RPG inspired by Brigandine: The Legend of Forsena / Grand Edition, running on this fork of Canary 3.x with the existing Tibia client. The player is a farmer cursed into destroying six kingdoms, then defeating Bulnoil and Ouroboros.

## Read first

1. `docs/development/README.md` for the phase order and current status.
2. `docs/design/lore.md` and `docs/design/gameplay.md` for the approved design.
3. `docs/technical/canary-baseline.md` and `docs/technical/contracts.md` before implementing systems.
4. The active phase file in `docs/development/`. Read `docs/development/open-decisions.md` if a task depends on an unresolved decision.
5. Preserve the existing `docs/phase-0-foundation.md` as the record of completed foundation work.

These new design documents supersede conflicting parts of the initial chat handoff. Phase documents describe work to do, not work already completed. The actual checked-out source and local runtime are authoritative for technical behavior. Approved narrative and gameplay decisions are authoritative for product intent.

## Work protocol

- Work on one phase and one small verifiable change at a time. Do not skip phase gates or implement the entire roadmap in one pass.
- Begin by inspecting `git status`, current branch, relevant source, current config and existing docs. Never overwrite unrelated changes.
- Use Canary's own implementation, not TFS assumptions. Verify Lua signatures, callback registration, load order and actual C++ call sites. Do not invent config keys, API functions, file paths, item IDs, storage IDs or canonical Brigandine rosters.
- Prefer existing Lua APIs, native client UI, existing outfits and assets. No C++ rebuild, protocol/client modification or custom sprite pipeline unless a documented blocker and explicit user approval justify it.
- Preserve the Phase 0 safety net. Back up DB and mutable map data before migrations/reset testing. Do not commit secrets, DB dumps, binaries, private keys or large proprietary asset files. Review already tracked config/key files without silently rewriting history.
- One change, one restart, one verified commit. Run appropriate tests; distinguish source verification from local runtime evidence. If unable to run Windows Canary, MyAAC, client or RME, report the exact user-side test required; never mark it passed.
- Every phase closeout: changed files, tests and results, outstanding risks, commit SHA if committed, and updated status. Keep a failed spike documented instead of hiding it.
- No destructive reset of a real campaign, production DB, Git history or user data without explicit confirmation and a backup. Test on disposable data.
- If a material product decision is unresolved, give exactly two labeled options with trade-offs and ask one focused question. Do not silently lock a new feature. Work on unblocked items first.
- Write reusable data-driven Lua systems, separate design data from mechanics, and avoid bespoke per-knight scripts when a shared framework works. Store durable progress consistently; handle restart, retry and duplicate callbacks.
- Do not claim facts from the Brigandine wiki unless checked; the full class tree, rosters and map assignments need verification. Project Forsena's alternate mythology is original fiction, not canon.

## Current instruction

Phase 0 is complete per the existing repository documentation and user handoff. Start Phase 1 only. Do not replace the Knight placeholder, build all kingdoms or change client protocol before the relevant gates. Maintain `docs/development/README.md` as the progress ledger. Do not treat this document as authorization to commit/push without following the user's current instructions.
