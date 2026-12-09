---
name: package-mod
description: Validates a Balatro mod (metadata, docs, localization, 1x/2x assets, Lua syntax, unique prefix) and packages it as dist/<id>.zip. Use before a release, as the full test level, or when the person asks for the mod's zip.
---

# package-mod

```powershell
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
& $ps -File external/BalatroKit/skills/package-mod/scripts/package-mod.ps1 -ModPath . [-DryRun]
```

## Checks (a failure exits with code 1)

- Metadata: a top-level `.json` with `main_file`; `id`, `name`, `author` (a list),
  `description`, `prefix`, `main_file`, `version` present; reserved ids refused; prefix
  format; version `major.minor.patch[rev]`; `main_file` exists; prefix unique among the
  sibling mods of the workspace. Warnings: file name not matching the id, description
  over 250 characters, no Steamodded dependency.
- Docs: `README.md` (with `## Issues & Bug Reports`), `CHANGELOG.md`, `ARCHITECTURE.md`.
- Assets: every `assets/1x` file has an `assets/2x` twin; PNGs are exactly double size
  (on platforms with System.Drawing; elsewhere a warning).
- Lua syntax of every mod file with `luajit` or `luac` when present.

## Output

`dist/<id>.zip` holding one folder `<id>/` with the metadata, `main_file`, `src/`,
`localization/`, `assets/`, `lovely/`, `lovely.toml`, `config.lua`, `README.md`,
`CHANGELOG.md` and `LICENSE` (whichever exist). The name has no version on purpose:
`releases/latest/download/<id>.zip` is the stable download link the Mod Index uses.
