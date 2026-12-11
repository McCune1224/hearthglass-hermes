# hearthglass-hermes

Eighteen [hearthglass](https://github.com/McCune1224/hearthglass.nvim) skins
and a desktop picker plugin for [Hermes](https://hermes-agent.nousresearch.com):
nine glass families, each in a dark and a light face, for Hermes Desktop, the
CLI and the TUI. One clone, one command, and every family shows up in the
desktop Appearance picker and on the terminal status line.

**Preview:** open [`preview.html`](preview.html) in a browser to see all
eighteen palettes side by side (download the repo and open the file — it is a
single self-contained page, no server needed).

| Family | Dark skin | Light skin |
| --- | --- | --- |
| Hearthglass | `hearthglass` | `hearthglass-light` |
| Stained Glass | `stainedglass` | `stainedglass-light` |
| Flame Glass | `flameglass` | `flameglass-light` |
| Cranberry Glass | `cranberryglass` | `cranberryglass-light` |
| Sea Glass | `seaglass` | `seaglass-light` |
| Smoked Glass | `smokedglass` | `smokedglass-light` |
| Frosted Glass | `frostedglass` | `frostedglass-light` |
| Cathedral Glass | `cathedralglass` | `cathedralglass-light` |
| Leaded Glass | `leadedglass` | `leadedglass-light` |

## Install (one command)

POSIX (macOS / Linux):

```bash
git clone https://github.com/McCune1224/hearthglass-hermes.git && cd hearthglass-hermes && ./install.sh
```

Windows (PowerShell, from the clone):

```powershell
.\install.ps1
```

Both installers are idempotent, need no admin/sudo, and print exactly where
everything landed. They resolve the Hermes home the way the desktop app does
(`$HERMES_HOME` if set, with a trailing `profiles/<name>` stripped back to the
app-level root; otherwise `~/.hermes` on POSIX, `%LOCALAPPDATA%\hermes` on
Windows), copy the plugin to
`<home>/desktop-plugins/hearthglass-themes/plugin.js`, and copy the 18 skins
to `<home>/skins/` plus every existing `profiles/*/skins/` — adding files
only, never touching a differently-named active skin.

**Next step:** open Hermes Desktop and pick a hearthglass family in
Settings → Appearance, or with `Cmd-K`. If a family does not appear, run
`Cmd-K` → **Reload desktop plugins** (the app also hot-reloads plugins within
seconds).

Then set the CLI/TUI skin if you want it there too:

```bash
hermes config set display.skin hearthglass
```

## Manual install (fallback)

```bash
# POSIX
mkdir -p ~/.hermes/desktop-plugins/hearthglass-themes ~/.hermes/skins
cp desktop-plugin/hearthglass-themes/plugin.js ~/.hermes/desktop-plugins/hearthglass-themes/
cp skins/*.yaml ~/.hermes/skins/
```

```powershell
# Windows
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\hermes\desktop-plugins\hearthglass-themes"
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\hermes\skins"
Copy-Item desktop-plugin\hearthglass-themes\plugin.js "$env:LOCALAPPDATA\hermes\desktop-plugins\hearthglass-themes\"
Copy-Item skins\*.yaml "$env:LOCALAPPDATA\hermes\skins\"
```

Use `$HERMES_HOME` instead of `~/.hermes` / `%LOCALAPPDATA%\hermes` when you
run Hermes from a custom home. The plugin must go in the **app-level**
`desktop-plugins/` root — a copy under `profiles/<name>/desktop-plugins/` is
invisible to the loader.

## Uninstall

```bash
# POSIX (Windows: same paths under %LOCALAPPDATA%\hermes)
rm -rf ~/.hermes/desktop-plugins/hearthglass-themes
rm -f ~/.hermes/skins/*glass*.yaml        # hearthglass, stainedglass, ... (18 files)
for d in ~/.hermes/profiles/*/skins; do rm -f "$d"/*glass*.yaml; done
hermes config set display.skin default    # back to the stock look
```

The `*glass*.yaml` glob matches exactly the 18 files this repo installs and
leaves any other skins you added untouched.

## What is in here

- `skins/*.yaml` — the 18 Hermes skins (9 families × dark/light). These paint
  the CLI/TUI (`display.skin`) and are the palette source of truth.
- `desktop-plugin/hearthglass-themes/plugin.js` — the desktop picker plugin.
  It registers one dual-face theme per family in the picker's `themes` area
  (`colors` = light face, `darkColors` = dark face), so every family lists in
  Appearance / `Cmd-K` / `/skin` whether or not its YAML skin is active.
  Registering only lists a theme; picking one happens in Appearance or
  `Cmd-K`. No imports — the area is the literal `'themes'`, so nothing
  depends on the running client's SDK shim.
- `install.sh` / `install.ps1` — the one-command installers above.
- `preview.html` — all eighteen palettes, side by side.
- `LICENSE` — MIT, same as [hearthglass.nvim](https://github.com/McCune1224/hearthglass.nvim).

## Palette mapping

Both artifacts derive from the same expanded hearthglass palettes (the
Neovim scheme's tables, via the editor's ramp). The desktop seeds its whole
palette from `background`, `ui_text`, `ui_accent`, `ui_border`, `banner_dim`
and `ui_error`, so those carry the family's character; everything else is the
same deepwhite contract the editor paints.

| Hermes skin key | Palette slot |
| --- | --- |
| `background` | `base7` |
| `ui_text`, `banner_text`, `prompt` | `base0` |
| `banner_dim`, `syntax_comment` | `base3` (comments) |
| `ui_border` / `banner_border` | `base4` / `base5` |
| `banner_title`, `ui_accent`, `ui_tool`, `input_rule`, `response_border` | `orange` (the family hero) |
| `ui_ok`, `ui_error`, `ui_warn` | `green`, `red`, `warning` |
| `ui_label`, `session_label` | `yellow` |
| `syntax_string` / `syntax_number` / `syntax_keyword` | `syntax_string` / `syntax_constant` / `syntax_statement` |
| `diff_added*` / `diff_removed*` | `green` / `red` |
| `status_bar_bg`, `selection_bg`, menus | `base6`, lifted toward the ink |

`red` is never the hero: a family whose accent is green or ice blue still
shows errors in red. Smoked Glass and Sea Glass keep their own warm hero, as
in the editor.

Desktop plugin slots derive the same way (`background` ← `base7`,
`foreground` ← `base0`, `primary`/`accent`/`ring`/`midground`/`composerRing`
← the family hero, `card`/`muted`/`popover`/`secondary` ← `base6`,
`destructive` ← `red`, borders ← `base4`, terminal ANSI from `base0`/`base7`
and the hue slabs). `customCSS` sets two tokens only — the text-selection
wash and the tool-diff tints — so selection and diffs pick up the family hue.
No `typography` key is emitted, so desktop defaults apply.

## Provenance

Generated artifacts, byte-copied from
[hearthglass.nvim](https://github.com/McCune1224/hearthglass.nvim) branch
`feat/hermes-desktop-skins` (the generator there is `hermes/build.py`, which
reads `lua/hearthglass/themes.lua` through `lua/hearthglass/colors.lua` and
cross-checks `kde/palettes.json`). The skin names never collide with desktop
built-ins, and every text role clears WCAG AA 4.5:1 (status words 3:1) —
that audit lives upstream; this repo ships the audited output.

## License

MIT — see [LICENSE](LICENSE).
