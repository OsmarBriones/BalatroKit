# BalatroKit — Claude Code instructions (same as AGENTS.md)

This repository is the shared guidance for Balatro mods, not a mod.

- Read `BALATRO_MODS_WORKSPACE.md` and `BALATRO_MODS_METHODOLOGY.md` before changing anything.
- Files, code, comments and commits are in English. Conversation with the user is in Spanish.
- Never duplicate a rule across files; link to the one place that holds it. PAWS rules are never copied here.
- A change is a guidance release: add a `CHANGELOG.md` entry and bump `VERSION.md`.
- Keep `template/` passing `luacheck . && busted` (run from `template/`).
