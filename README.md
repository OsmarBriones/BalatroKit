# BalatroKit

Shared guidance, skills and templates for building **Balatro** mods with
[Steamodded](https://github.com/Steamodded/smods) and
[Lovely](https://github.com/ethangreen-dev/lovely-injector), where each mod is
its own repository managed with the **PAWS** methodology.

BalatroKit plays the same role for Balatro that RepoKit plays for R.E.P.O.: it is
the single source of the workspace conventions. Every mod consumes it as the git
submodule `external/BalatroKit` and never copies its rules.

## Contents

| Path | What it holds |
|---|---|
| [BALATRO_MODS_WORKSPACE.md](BALATRO_MODS_WORKSPACE.md) | Short workspace context for every agent: layout, decisions already taken, coordination rules |
| [BALATRO_MODS_METHODOLOGY.md](BALATRO_MODS_METHODOLOGY.md) | The full convention: repository layout, PAWS integration, Lua standards, tests, docs, release |
| [skills/](skills/) | Agent skills: refine a concept, create, develop, install, package and publish a mod, generate a test battery |
| [template/](template/) | The files a new mod starts from (`create-mod` copies them) |
| [references/](references/) | Steamodded cheat sheet and known pitfalls |
| [scripts/](scripts/) | Workspace checks (BalatroKit revision pinned by each mod) |

## Relationship with PAWS

PAWS manages each mod (phased plan, reviews, gates, pending items). PAWS has no
`mod` profile yet, so each mod is created with the closest built profile,
`desktop-app`, and BalatroKit supplies what is specific to Balatro: the
technical design seed, the test commands and the release adapters. PAWS rules win
where the two overlap; BalatroKit only fills in what PAWS leaves to the project.
See [BALATRO_MODS_METHODOLOGY.md](BALATRO_MODS_METHODOLOGY.md), section 2.

## Version

See [VERSION.md](VERSION.md) and [CHANGELOG.md](CHANGELOG.md).
