---
name: install-mod
description: Installs a Balatro mod for local testing into the game's Mods folder or an r2modman profile such as Debug (link, or a packaged copy), removes it, or shows the newest Lovely log. Use when the person wants to try a mod in the game, says the mod does not load, or reports a crash.
---

# install-mod

The PAWS `local` environment of a Balatro mod. The target is the game's Mods folder
(`BALATRO_MODS_DIR` or the platform default) or, with `-Profile`, an r2modman profile
(methodology section 9).

```powershell
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
$script = 'external/BalatroKit/skills/install-mod/scripts/install-mod.ps1'
& $ps -File $script -ModPath .          # link the working copy (edits apply on next game start)
& $ps -File $script -ModPath . -Copy    # install the packaged zip instead (what players get)
& $ps -File $script -ModPath . -Remove  # uninstall
& $ps -File $script -Log                # newest Lovely log, last 200 lines
& $ps -File $script -ModPath . -Profile Debug   # link into the r2modman Debug profile
& $ps -File $script -ModPath . -Profile Debug -Remove
& $ps -File $script -Log -Profile Debug         # that profile's Lovely log
```

- If the Mods folder does not exist, the person has to install Lovely and Steamodded and
  start the game once; say so in plain words with the links from the mod's README.
- `-Profile` works with every other switch. A missing profile is a warning with the steps to
  create it in r2modman; `create-mod` links each new mod into the `Debug` profile when it exists.
- The game reads a profile only when launched from r2modman with that profile; a launch from
  Steam reads the game's own Mods folder.
- Use `-Copy` for the final check before a release: it proves the zip is complete.
- When the person reports a problem, read the log first and quote only the relevant lines.
