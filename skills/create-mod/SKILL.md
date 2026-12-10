---
name: create-mod
description: Creates a new Balatro mod as an independent repository and PAWS project - refines the concept, runs PAWS setup with the desktop-app profile, applies the BalatroKit template, links BalatroKit as a submodule and verifies the tests. Use when the person wants to start a new Balatro mod ("nuevo mod de Balatro", "create a Balatro mod").
---

# create-mod

Read `BALATRO_MODS_WORKSPACE.md` first. Run from the `Balatro_Mods/` folder.

## Steps

1. **Concept.** If the idea is not yet a Mod Concept Specification, run `refine-mod-concept`.
   It gives `ModName`, `id`, `prefix` and the description.
2. **PAWS project.** Run PAWS `paws-setup` for the folder `Balatro_Mods/Balatro-<ModName>`:
   - profile: `desktop-app` (PAWS has no `mod` profile; BalatroKit adapts it, methodology section 2);
   - repository name `Balatro-<ModName>`, owner `OsmarBriones`; visibility is asked by `paws-setup` (recommend public, like the other mods);
   - `paws-setup` asks the explicit yes before creating the GitHub repository. Do not create it yourself.
3. **Template.** Apply the template to the same folder:

   ```powershell
   $ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
   & $ps -File BalatroKit/skills/create-mod/scripts/create-mod.ps1 -ModPath Balatro-<ModName> `
       -ModName <ModName> -Prefix <prefix> -Description "<description>"
   ```

   It never overwrites files PAWS created, renames the metadata to `<id>.json`, fills the
   placeholders, adds `external/BalatroKit` as a submodule and, when the r2modman `Debug`
   profile exists, links the mod into it (`install-mod -Profile Debug`; methodology section 9).
4. **Repository settings** (after the remote exists): add the topic
   `gh repo edit OsmarBriones/Balatro-<ModName> --add-topic balatro-mod`. If the mod will be on
   Thunderstore and `THUNDERSTORE_TOKEN` is set, `gh secret set THUNDERSTORE_TOKEN` (never print it).
5. **Verify.** `luacheck . && busted` and `package-mod -DryRun` pass.
6. **PAWS commands.** Record in the PAWS project the test commands of methodology section 2
   (`quickTest`, `fullTest`) and the deviations from `desktop-app` it lists, through the PAWS
   design phase or `paws setup --change`, as PAWS defines.
7. **Commit** the template and the submodule as PAWS rules allow, then continue with
   `paws-define`, giving it the Mod Concept Specification.
