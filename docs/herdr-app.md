# Herdr app

The Herdr desktop app (`herdr-app`) is a GPU-drawn window over herdr-core (`hc`), which runs every terminal and agent. The window redraws itself live from files in `~/.config/herdr-app`; changing a file there changes the app within a second. This doc covers how that config is managed in chezmoi and how to mod it. The app's own docs are the authority on the API.

## Sources of truth

Read these before configuring or modding. They are rewritten on every app start to match the installed version, so never edit them and never track them.

| Source | Covers |
| --- | --- |
| `~/.config/herdr-app/AGENTS.md` | The whole interface: files, layouts, keys, commands, settings, `programs.json`, mods, sharing |
| `~/.config/herdr-app/herdr.d.ts` | The `herdr` module mods import: data (`spaces()`, `panes()`, `agents()`), `run`, `exec`, `hc`, overlays, shared state |
| `~/.config/herdr-app/gpui-kit.d.ts` | UI elements (`div()`, flex, events, motion) |
| `herdr-app --skill`, `hc --skill` | Driving the window and the core from a shell |
| `herdr-app commands` | Every command and its arguments, as JSON |

## Three programs

| Program | Role | Config |
| --- | --- | --- |
| `herdr-app` | The window: spaces, tabs, layouts, panels (mods) | `~/.config/herdr-app/` |
| `hc` (herdr-core) | Runs terminals and agents; they survive the window closing | `~/.local/state/herdr-core/` (state only) |
| `herdr` | The TUI, a separate program with its own plugins | `~/.config/herdr/config.toml` |

The app never reads the TUI's config, and TUI plugins don't run in the app. App terminals get `HC_TERMINAL_ID` and `HC_TERMINAL_SOCKET`, not `HERDR_ENV=1`, so anything gated on `HERDR_ENV` (the TUI's `herdr` CLI, nvim's herdr-splits) stays off there.

## What chezmoi manages

Source lives in `private_dot_config/herdr-app/`, which is darwin-only in `.chezmoiignore`. Its directories have no `exact_` prefix, because the app ships its own mods, layouts and themes into the same folders and `exact_` would delete them.

| Target | How | Why |
| --- | --- | --- |
| `settings.json` | Symlink → `symsources/herdr-app/settings.json` | Settings and the zoom keys rewrite it in place, which follows the symlink |
| `keys.json` | Copy | The app never writes it |
| `themes/<name>.json` | Copy | Ours only; `catppuccin-frappe` follows the Kitty palette |
| `layouts/<name>.json` | Copy | Personal layouts only; toggles and resizes don't write the file |
| `mods/<name>/` | Copy | Kept mods only: `main.js`, `mod.json`, other modules, assets |
| `~/.config/herdr-space-folders.json` | Copy (`private_dot_config/herdr-space-folders.json`) | The space-folders mod saves with `mv`, which would replace a symlink |

Never track:

- Shipped mods and layouts, the ones listed in `installed.json`. To change one, clone it (`mod.clone`, `layout.clone`) under a new name and track the clone.
- `gpui-kit.d.ts` and `jsconfig.json` inside a mod folder, which the app writes.
- State and bookkeeping: `view.json`, `shared.json`, `data/`, `window.json`, `seen.json`, `installed.json`, `telemetry/`, `update-notes*`, `frame/`, `icons/`, `*.error`.

Set the theme in `settings.json` and leave `theme` off personal layouts. The theme picker writes the root `theme` into the shown layout file, so using it leaves a layout out of sync with chezmoi. The same goes for a mod that rewrites its own data file, like the folders file: after a UI change there, `chezmoi diff` shows the drift, and `chezmoi re-add <target>` keeps it.

## Mod workflow

Mods are JavaScript modules drawn natively through gpui-kit. They hot-reload on save, so iteration happens in the deployed folder, and chezmoi takes over once a mod is kept.

1. **Get the source.** Clone an external mod or layout into `~/dev/herdr/mods/<repo>` and start a new mod of our own there too, as its own git repo. Read the `RECIPE.md` and every file first, and tell Winnie if the mod reaches the network, runs programs (`exec`, `hc`) or reads files outside its folder.
2. **Copy it in to try it.** Copy `mods/<name>/` into `~/.config/herdr-app/mods/` and any `layouts/<name>.json` into `~/.config/herdr-app/layouts/`. Never overwrite: on a name clash, rename the folder, its `mods/<name>/` asset paths and the layout's `mod` references. Merge the mod's `keys.json` sections into the chezmoi `keys.json`, asking before replacing a key Winnie already uses.
3. **Iterate in place.** After every save, run `herdr-app check ~/.config/herdr-app/mods/<name>` and `herdr-app status`. Use `herdr-app shot $TMPDIR/shot.png` to look at the result. A mod isn't done until the check passes and it works in the window.
4. **Confirm it stays.** Ask Winnie whether to keep it before tracking anything.
5. **Copy it back into chezmoi.** Copy the kept files into `private_dot_config/herdr-app/mods/<name>/` (and `layouts/`), leaving out the app-written type files. Run `chezmoi --dry-run --no-pager apply ~/.config/herdr-app`, which should show no diff, then commit.
6. **Manage it from chezmoi.** Small edits go in the source, and Winnie applies them. For bigger rework, repeat steps 2–5 from the `~/dev/herdr/mods/` clone. To pull upstream changes, `git pull` the clone, diff its mod folder against the chezmoi copy, and carry over what we want.

Writes into `~/.config/herdr-app/` and the app's socket are outside the agent sandbox, so steps 2, 3 and every `herdr-app ls`, `status` or `do` run on the host.

## Keys

- **Sections:** `keys.json` has `global`, `terminal`, `layout:<name>` and `mod:<name>` sections, and the most specific one wins. A layout's own section (`layout:main-folders`) is where a layout's mod keys go.
- **Actions:** a binding runs one action: a command (`pane.go:left`, or `{ "command", "args" }`), `send:<text>`, `<mod>.<command>`, or `terminal` to pass the key to the program. Running two commands from one key needs a mod.
- **Chords:** the space-folders mod binds space-separated keys (`"ctrl-space shift-n"`), which would give the TUI's prefix style. The app's own docs don't mention chords, so test one before building on it.
- **Layout nodes:** commands like `layout.toggle` take a node id from the layout file. List the ids with `jq -c '.. | objects | select(has("id")) | {id, type}' ~/.config/herdr-app/layouts/<name>.json`. The right sidebar is `panel`; `files` and `changes` are children of its `panel-body` stack.
- **Escape hatch:** `ctrl-alt-shift-escape` sets the shown layout and `keys.json` aside and returns to the default `main` layout. Nothing can rebind it.

## Layouts and themes

- **Shipped layouts:** only look fields can change in `main`, `terminals` and `win98`. Clone one with `layout.clone` to change its structure, and switch layouts with `layout.switch`.
- **Themes:** a theme file sets `background`, `foreground`, `selection`, `cursor`, 16 `ansi` colors, and an optional `colors` map. The `colors` map sets the panel color names (`chrome`, `canvas`, `surface`, `accent`, `working`, `blocked`, …) listed above `theme()` in `herdr.d.ts`.
- **Errors:** an invalid file leaves the last good version running and writes the reason to `<name>.error` beside it. Check after every edit.

## herdr-core basics

`hc` manages terminals directly. Reach for it when a task is about a program rather than the window:

```sh
hc ls                     # live terminals
hc read <t>               # a terminal's screen and history
hc send <t> "text"        # paste text and press enter
hc keys <t> ctrl+c        # press keys
hc wait <t>               # until it stops working; use instead of sleep
hc run --keep --label herdr.space=<id> --label herdr.tab=<id> -- claude   # show up in an app tab
```

Terminal addresses (`t7`) are not pane IDs; `herdr-app ls` maps between them. Don't stop, signal or restart the app or the core.
