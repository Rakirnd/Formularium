# Releasing on CurseForge

Checked against CurseForge's help pages on 2027-01-01. Things marked *(unverified)* were not found there: correct them here after doing them once.

## Every release

1. **Test in game** with `TESTING.md` and the `TESTING.md` of each profession that changed (see [the overview](professions/README.md)), and bring those files up to date.
2. **Set the version** in `Formularium/Formularium.toc` (rules: "Versioning" in `CLAUDE.md`) and describe it in `CHANGELOG.md`: first `### All professions`, then `### <Profession>` for what concerns only some, written under each of them. Then run `python tools/write-professions.py`, which copies the changes to the professions.
3. **Run the checks:**
   ```bash
   bash tools/test.sh
   ```
4. **Commit, tag and push,** for example for 1.0.0:
   ```bash
   git tag -a v1.0.0 -m "Formularium 1.0.0"
   git push origin main v1.0.0
   ```
   Pushing the tag also creates the [GitHub release](https://github.com/Rakirnd/Formularium/releases), with the zip and the changelog entry (`.github/workflows/release.yml`). If it is missing after a few minutes, look under Actions.
5. **Make the zip.** It is written to `dist/`, which is not in git:
   ```bash
   python tools/package.py
   ```
   The zip must contain the folder `Formularium`, not its files directly. The script does this.
6. **Upload it:** [authors.curseforge.com](https://authors.curseforge.com) > Projects > Edit (on Formularium) > Files > Upload file.

   | Field | Value |
   |---|---|
   | File | `dist/Formularium-<version>.zip` |
   | Display name | `Formularium <version>` |
   | Release type | Release. Beta and Alpha only reach players who chose to get them. |
   | Changelog | The entry of this version in `CHANGELOG.md`, as Markdown. Required. |
   | Supported version | World of Warcraft: Forever, 1.60.1. **No other version:** the addon only works there. |
   | Related projects | None |

7. **Submit and wait.** CurseForge checks each file, which takes from minutes to three working days. If something is rejected, edit it and submit again: do not delete the project or the file.
8. **Check it:** install it with the CurseForge app, without the link to the development folder (see below), and open a profession.

## The first time: create the project

1. Sign in on [authors.curseforge.com](https://authors.curseforge.com) and choose **Create a project**, then the game **World of Warcraft**.
2. Fill in the page:

   | Field | Value |
   |---|---|
   | Name | `Formularium`. Must be unique, without a version or the name of the game. |
   | Summary | `Shows the recipes you have not learned yet, and where to get them, inside the professions window.` |
   | Logo | `curseforge/logo.png` (400 x 400, PNG, our own drawing. CurseForge does not accept game logos.) |
   | Class | Addons *(unverified)* |
   | Main category | Professions *(unverified)* |
   | Description | The text of `curseforge/description.md`, with the editor set to Markdown |
   | License | GNU General Public License version 3 (GPLv3) |
   | Source | `https://github.com/Rakirnd/Formularium` |

3. Add one to three screenshots: an unlearned recipe with its source, the Unlearned list, and a map with a pin. Hide character names and chat.
4. Create the project, then upload the first file as described above. The project is reviewed together with it.
5. Write the project ID, shown on the project page, into `Formularium.toc` as `## X-Curse-Project-ID: <number>` for the next version.

The GPL requires that people who get the addon can get its source. The zip itself contains all the Lua code, and the repository is public.

## The link to the development folder

The game folder holds a link (`Interface\AddOns\Formularium`) to this project. Before installing from the CurseForge app, remove that **link**, or the app may write into or delete the project's files. Close the game first. This removes only the link:

```powershell
(Get-Item 'D:\Games\World of Warcraft\_forever_\Interface\AddOns\Formularium').Delete()
```

To put it back, delete the installed folder in the CurseForge app first, then:

```powershell
New-Item -ItemType Junction -Path 'D:\Games\World of Warcraft\_forever_\Interface\AddOns\Formularium' -Target 'D:\Dev\Formularium\Formularium'
```

## Later: automatic uploads

The [BigWigs packager](https://github.com/BigWigsMods/packager) can upload from GitHub when a tag is pushed. It supports Forever since 2.6.0, so do not use its older `v2` tag *(unverified)*. It needs a CurseForge API token, stored as a GitHub secret and never in a file.
