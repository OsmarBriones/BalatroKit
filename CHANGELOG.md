# Changelog

All notable changes to BalatroKit are recorded here. Versions follow SemVer.

## [Unreleased]

### Added

- Initial workspace context and methodology for Balatro mods (Steamodded + Lovely) managed with PAWS.
- Skills: `refine-mod-concept`, `create-mod`, `develop-mod`, `install-mod`, `package-mod`, `publish-mod`, `generate-test-battery`.
- Mod template with metadata, entry point, localization, busted tests with a Steamodded stub, luacheck config and CI.
- References: Steamodded cheat sheet, known pitfalls.

### Fixed

- CI installs busted and luacheck from Ubuntu packages (luarocks under LuaJIT cannot load the manifest).
