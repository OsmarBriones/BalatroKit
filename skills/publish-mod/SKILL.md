---
name: publish-mod
description: Releases a Balatro mod - staging (GitHub pre-release vX.Y.Z-rc.N) or production (changelog promotion, version sync, tag vX.Y.Z, GitHub release) and its Balatro Mod Index entry. Use only when the person asks to release or publish a mod, inside PAWS paws-publish.
---

# publish-mod

The release adapter that PAWS `paws-publish` calls for a Balatro mod. PAWS gates
(tests, reviews, explicit confirmation for production) run first; this skill never
replaces them. A release is outward-facing: it needs the person's explicit yes.

## Staging

```powershell
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
& $ps -File external/BalatroKit/skills/publish-mod/scripts/publish-mod.ps1 -ModPath . -Version <X.Y.Z> -Candidate <N> -Push
```

Tags the current commit `vX.Y.Z-rc.N`; `release.yml` builds the zip and creates a GitHub
pre-release. Verify: the release exists with `<id>.zip`, and the person installs it with
`install-mod -Copy` (or from the release) and confirms it loads (a `human` item).

## Production

1. Prune README's `## What's new` to the last 7 days.
2. Run the script without `-Candidate` (add `-Push` after the yes). It moves `[Unreleased]`
   to `[X.Y.Z] - date`, sets `version` in the metadata, validates, commits `Release vX.Y.Z`
   and tags `vX.Y.Z`. CI creates the GitHub release with the changelog section as notes.
3. Verify with `gh release view vX.Y.Z` that `<id>.zip` is attached and the version matches.

## Balatro Mod Index (first production release only)

The index (`github.com/skyline69/balatro-mod-index`) lists the mod once; with
`automatic-version-check` it follows later releases by itself.

1. Fork the index, add `mods/OsmarBriones@<ModName>/`:
   - `meta.json`:
     ```json
     {
       "title": "<Display Name>",
       "requires-steamodded": true,
       "requires-talisman": false,
       "categories": ["Joker"],
       "author": "OsmarBriones",
       "repo": "https://github.com/OsmarBriones/Balatro-<ModName>",
       "downloadURL": "https://github.com/OsmarBriones/Balatro-<ModName>/releases/latest/download/<id>.zip",
       "folderName": "<id>",
       "version": "<X.Y.Z>",
       "automatic-version-check": true
     }
     ```
     Categories: Content, Joker, Quality of Life, Technical, Miscellaneous, Resource Packs, API.
   - `description.md`: the player-facing README text (features, installation).
   - `thumbnail.jpg` (optional, up to 1920x1080): a screenshot or the card art.
2. Show the person the files and ask before opening the PR "Add OsmarBriones@<ModName> mod".
   Check the index README first: its rules may have changed.

## Thunderstore (optional)

Only for mods where the person enabled it: needs `THUNDERSTORE_TOKEN` as a repository
secret and a `thunderstore.toml`; publish with `tcli` in the release workflow. Thunderstore
does not let a version be removed freely, so rollback is always a patch release.

## Rollback

`revert-commit`: revert the bad change, release `X.Y.(Z+1)`, and mark the bad GitHub release
as a pre-release so `latest` points to the fixed one.
