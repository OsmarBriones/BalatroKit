# Changelog

All notable changes to BalatroKit are recorded here. Versions follow SemVer.

## [Unreleased]

## [0.1.1] - 2026-12-09

### Fixed

- `create-mod.ps1` and `package-mod.ps1` run on Windows PowerShell 5.1: they no longer call `[IO.Path]::GetRelativePath`, which .NET Framework lacks.
- Template `.luacheckrc` knows the game's `DynaText` global (used by UI elements such as title screen text).

## [0.1.0] - 2026-12-09

### Added

- Initial workspace context and methodology for Balatro mods (Steamodded + Lovely) managed with PAWS.
- Skills: `refine-mod-concept`, `create-mod`, `develop-mod`, `install-mod`, `package-mod`, `publish-mod`, `generate-test-battery`.
- Mod template with metadata, entry point, localization, busted tests with a Steamodded stub, luacheck config and CI.
- References: Steamodded cheat sheet, known pitfalls.

### Fixed

- CI installs busted and luacheck from Ubuntu packages (luarocks under LuaJIT cannot load the manifest).
