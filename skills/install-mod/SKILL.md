---
name: install-mod
description: Installs a Balatro mod into the game's Mods folder for local testing (symlink, or a packaged copy), removes it, or shows the newest Lovely log. Use when the person wants to try a mod in the game, says the mod does not load, or reports a crash.
---

# install-mod

The PAWS `local` environment of a Balatro mod. The Mods folder comes from
`BALATRO_MODS_DIR` or the platform default (methodology section 9).

```powershell
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
$script = 'external/BalatroKit/skills/install-mod/scripts/install-mod.ps1'
& $ps -File $script -ModPath .          # link the working copy (edits apply on next game start)
& $ps -File $script -ModPath . -Copy    # install the packaged zip instead (what players get)
& $ps -File $script -ModPath . -Remove  # uninstall
& $ps -File $script -Log                # newest Lovely log, last 200 lines
```

- If the Mods folder does not exist, the person has to install Lovely and Steamodded and
  start the game once; say so in plain words with the links from the mod's README.
- Use `-Copy` for the final check before a release: it proves the zip is complete.
- When the person reports a problem, read the log first and quote only the relevant lines.
