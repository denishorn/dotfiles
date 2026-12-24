# AGENTS.md — Aurora NixOS rice

This repo (`/home/denishorn/dotfiles`) is the full NixOS + Home Manager config for
`denishorn@aurora` (Apple Silicon aarch64 Mac, Aurora NixOS, channel-testing).
Read this before exploring; it should save a lot of token spend.

## Scope — write permission (STRICT)

**Only modify files inside this directory: `/home/denishorn/dotfiles`.**

- You may read/inspect anything (read-only commands, `ls`, `cat`, `nix eval`, etc.).
- Do **not** create, edit, delete, move, chmod, or redirect output into files outside
  `/home/denishorn/dotfiles` — including `~/.config`, `~/.local/state`, `~/Pictures`,
  `/etc`, other home files, or repos — **unless the user explicitly grants permission
  in the current conversation**.
- Actions that write outside the repo (e.g. `theme-apply`, restarting
  `hyprpaper`/`kitty`, copying files to `~/Pictures`, changing git remotes,
  running `nixos-rebuild switch`) require asking the user first.
- Read-only checks (`hyprctl getoption`, `hyprctl clients -j`, screenshots into a
  temp path only when asked, `nix build`/`nix eval` which write only to the Nix
  store) are allowed as part of normal debugging.
- If a task seems to require touching another directory, stop and ask the user
  for permission, stating exactly which path and why.

## Quick commands

```sh
# Apply system changes (needs sudo/fingerprint; agents usually cannot run this)
sudo nixos-rebuild switch --flake ~/dotfiles#aurora

# Verify the system builds without switching
nix build --no-link .#nixosConfigurations.aurora.config.system.build.toplevel

# Re-apply/switch wallpaper palette (runtime, no rebuild needed)
theme-apply /path/to/wallpaper.png   # generates palette + reloads apps
theme-apply --restore               # use saved wallpaper (used on Hyprland start)
theme-apply --seed                  # generate files only, no app reloads (HM activation)

# Validate Hyprland config (uses ~/.config/hypr; temp XDG_CONFIG_HOME also works)
hyprland --verify-config
hyprctl configerrors
hyprctl clients -j | jq ...
hyprctl binds -j | jq ...
```

Tooling notes: `python3`, ImageMagick, grim, etc. are not globally installed;
use `nix shell nixpkgs#<pkg> -c <cmd>` or `nix run nixpkgs#<pkg> -- ...`.
Screenshots: `nix shell nixpkgs#grim -c grim /tmp/opencode/x.png` then read the PNG.

## Architecture (Dendritic pattern)

- `flake.nix` is only an entry point: flake-parts imports all `.nix` files under
  `modules/` via `import-tree`. **Any new file in `modules/` is auto-imported.**
- Every module under `modules/` is a top-level flake-parts module. Lower-level
  config lives inside `nixos.modules = { ... }: { ... };` or
  `home.modules = { ... }: { ... };` (both declared in `modules/options.nix` as
  `deferredModule`s). Never write `imports = [ ./foo.nix ]` for feature modules.
- `packages/` holds `callPackage` derivations and is outside the import tree.
- `config/` holds native app configs, deployed as out-of-store symlinks
  (`mkOutOfStoreSymlink`) from dotfiles, so edits apply live/across rebuilds.
- `modules/host.nix` builds `nixosConfigurations.aurora` (+ hostname alias) from
  Aurora inputs + `config.nixos.modules`.
- `modules/home-manager.nix` wires HM into NixOS for user `denishorn`.
- `hardware-configuration.nix` is generated and imported by `modules/hardware.nix`.

### Module map

| File | Purpose |
|---|---|
| `modules/options.nix` | Declares `nixos.modules` / `home.modules` deferred options |
| `modules/host.nix` | NixOS system output (`aurora` + hostname alias) |
| `modules/machine.nix` | `aurora.desktop = "kde"`, edge, image UUIDs, stateVersion |
| `modules/owner.nix` | `aurora.firstboot.passwordHooks = false` |
| `modules/hardware.nix` | Imports `hardware-configuration.nix` |
| `modules/system.nix` | Hostname, timezone, getty autologin, nix settings |
| `modules/users.nix` | `denishorn` user / groups |
| `modules/network.nix` | NetworkManager + OpenVPN |
| `modules/keyboard.nix` | XKB `us,ru` + keyd (Caps→Ctrl, Apple Cmd layer, F-row media keys, **Fn→compose/layout**) |
| `modules/shell.nix` | bash aliases, zoxide (`cd`), fzf, ripgrep, eza, Hyprland VT autostart guard |
| `modules/desktop.nix` | `programs.hyprland` (UWSM entry enabled), `NIXOS_OZONE_WL=1` |
| `modules/packages.nix` | System packages incl. browsers, quickshell, matugen, quickshell |
| `modules/browsers.nix` | `/etc/chromium/policies/managed/helium-theme.json` symlink to state |
| `modules/stylix.nix` | Stylix NixOS + HM target disables |
| `modules/home/*.nix` | Out-of-store config links, matugen/theme-apply, browser setup, bash bootstrap |
| `packages/waterfox.nix` | Waterfox 6.7.10 wrapper (forces fixed profile) |
| `packages/helium.nix` | Helium 0.23.4.1 wrapper (Wayland/Ozone, patched libs) |

## Theming pipeline (important)

Two layers coexist:

1. **Build-time Stylix**: static system theme from `wallpapers/default.png` +
   `config/theme/base16.yaml` (matugen-derived MD3→base16 mapping). Fonts
   (Inter / JetBrainsMono Nerd Font), GTK, Qt, cursors, icons, KDE activation.
   Stylix HM targets for kitty/wezterm/hyprland/hyprpaper/firefox/browsers are
   disabled so they don't fight matugen.
   - Switching runtime wallpaper does **not** update Stylix automatically. To
     sync: `cp ~/.local/state/matugen/base16.yaml config/theme/base16.yaml` and rebuild.

2. **Runtime matugen** (`modules/home/matugen.nix`, `config/matugen/`):
   - `config/matugen/config.toml` templates write to `~/.local/state/matugen/`:
     - `hypr/colors.lua` (required by `config/hypr/hyprland.lua`, watched → Hyprland auto-reloads)
     - `hyprpaper.conf` (hyprpaper restarted by `theme-apply`)
     - `kitty/colors.conf` (included by `config/kitty/kitty.conf`)
     - `wezterm/colors.lua` (loaded + watched by `config/wezterm/wezterm.lua`)
     - `browser/colors.css` (imported by Waterfox `chrome/matugen.css`)
     - `opencode/theme.json` (OpenCode v2 custom theme "matugen")
     - `helium-theme.json` (`BrowserThemeColor` policy)
     - `base16.yaml`
   - Terminal background = MD3 `surface` role from the current wallpaper
     (current merged-fade: `#121318`); plus opacity 0.82 + Hyprland blur.
     Not hardcoded black. Konsole is NOT matugen-themed (KDE/Breeze only).
   - `theme-apply` (in `modules/home/matugen.nix`) saves state to
     `~/.local/state/theme/wallpaper`, runs matugen, reloads Hyprland, restarts
     hyprpaper, signals kitty (`SIGUSR1`). HM activation runs `theme-apply --seed`.

## Hyprland (`config/hypr/hyprland.lua`)

- Hyprland 0.57 Lua-native config. `hl.config`, `hl.bind`, `hl.window_rule`,
  `hl.gesture`, `hl.workspace_rule`. `hyprctl eval` can test dispatchers.
- Layout: `general.layout = "scrolling"` (niri-like columns, 0.5 width,
  `no_focus_fallback = true`, no wrap), not dwindle.
- Workspaces: exactly 9 persistent workspaces `1..9` (`slidevert` animation); no
  10th, no special scratchpad; swipe/create-new disabled.
- Keybinds (`SUPER` = Super/Cmd):
  - `SUPER+Return` kitty, `SUPER+B` waterfox, `SUPER+E` dolphin
  - `SUPER+Q` close, `SUPER+V` float toggle, `SUPER+P` pseudo,
    `SUPER+SHIFT+M` full-size column toggle (resizes the scrolling column to
    `1.0` and restores its previous width; deliberately **not** Hyprland
    fullscreen/maximized state, which fades/hides other windows)
  - `SUPER+h/l` focus column; `SUPER+j/k` move within column else switch
    workspace (cycles 1..9)
  - `SUPER+SHIFT+h/l` swap/move column left/right (`layout("swapcol l/r")`)
  - `SUPER+CTRL+h/l` resize focused column by 5% steps (`layout("colresize ±0.05")`)
  - `SUPER+SHIFT+j/k` move focused window to next/prev workspace (follows focus)
  - `SUPER+1..9` switch workspace; `SUPER+SHIFT+1..9` move window to workspace
  - `SUPER+mouse_down/up` cyclic workspace switch; `SUPER+mouse:272/273` drag/resize
  - Audio `XF86Audio*` via wpctl; brightness `XF86MonBrightnessUp/Down` via
    `config/hypr/scripts/brightness` (logind `Session.SetBrightness`, 5% steps).
    **No `SUPER+M` exit bind.**
- Touchpad: `clickfinger_behavior = true` (1=LMB, 2=RMB, 3=MMB),
  `tap_to_click = false`, natural scroll. 3-finger vertical gesture = workspace
  swipe (`workspace_swipe_use_r = false` to avoid boundary cancel at ws1);
  3-finger horizontal = `scroll_move` (scroll columns in workspace) with
  `gestures:scrolling:move_snap_cursor = false` (keeps snap-to-grid enabled so
  swiping works in both directions; no cursor warp after swipe).
- Window rules: Waterfox opacity `0.88` and `scrolling_width = 0.67` (Qwant NTP
  clips at 0.5); Helium `0.66/0.58`. Scrolling columns can mix arbitrary widths
  (per-app `scrolling_width` rule or `colresize ±0.05`), and overflow scrolls
  horizontally. Keep `misc:size_limits_tiled` off: in scrolling layout it
  clamps window positions to the monitor workarea, causing off-screen columns
  to overlap on-screen ones.
  Helium opacity must be low (~0.66) because Chromium has no chrome-only
  transparency on Linux; whole window is translucent.
- Hyprland cannot remove client-side (CSD) window buttons; `decorate=false` only
  disables Hyprland border/shadow. Waterfox buttons are hidden via userChrome CSS.

## Browsers

- **Waterfox** (`config/waterfox/`): wrapper forces profile
  `~/.local/share/waterfox/profile`; HM links `user.js`, `chrome/userChrome.css`,
  `chrome/matugen.css` (→ state browser/colors.css). user.js enables vertical tabs
  (`sidebar.revamp`, `sidebar.verticalTabs`, `sidebar.visibility=always-show`),
  tree tabs, dark theme. **userChrome.css is read only at browser start** —
  restart Waterfox to apply CSS changes. CSS keeps `#browser`/`#tabbrowser-tabpanels`/
  `#appcontent`/`.browserContainer` transparent (rounded `.browserContainer`
  clipped by radius, glass shows in corners); buttons hidden via CSS.
- **Helium** (`packages/helium.nix`, `modules/home/browsers.nix`): prefs
  (`helium.browser.layout=2` vertical tabs, dark neutral theme) merged into
  `~/.config/net.imput.helium/Default/Preferences` on HM activation with jq.
  `BrowserThemeColor` from `~/.local/state/matugen/helium-theme.json` symlinked
  to `/etc/chromium/policies/managed/helium-theme.json`; refreshed live with
  `helium --refresh-platform-policy --no-startup-window`. No userChrome.css on
  Chromium; only compositor opacity/blur.
- Both taken from upstream tarballs; no `wrapFirefox` password/extension setup.

## OpenCode

- v2.2.5. Uses its own theme system (`~/.config/opencode/cli.json`, custom themes
  in `~/.config/opencode/themes/<name>.json`). Configured to use generated
  `matugen` theme (`config/opencode/cli.json`, `config/matugen/templates/opencode-theme.json`,
  HM links cli.json + themes/matugen.json). Restart OpenCode to pick theme changes.
- `GL_RENDERER "AGX G13G B1"` warnings are Gecko's WebGL `SanitizeRenderer`
  not knowing Asahi Mesa renderer strings; emitted per WebGL context creation,
  harmless. Not a GPU crash. No fix needed (or set `webgl.disabled` in user.js).

## Login / VTs / keyd gotchas

- KDE is installed via `aurora.desktop = "kde"` and **plasmalogin** is the display
  manager (greeter uses a Wayland session). `services.getty.autologinUser =
  "denishorn"` also makes an agetty autologin on tty2 (or next free VT).
- Hyprland autostart lives in `programs.bash.loginShellInit` (`modules/shell.nix`)
  and **must** guard against display-manager login shells (`wayland-session` runs
  `bash --login`, which previously hijacked plasmalogin's greeter with Hyprland!).
  Current guard: no `WAYLAND_DISPLAY`, `XDG_VTNR` in {1,0}, and `$PPID` comm is
  `login`. Do not loosen it.
- Because plasmalogin greeter uses VT1 and getty autologin uses VT2, a session
  launched from greeter lands on VT3. This is expected.
- keyd: Caps→Ctrl; Apple keyboard `05ac:*` Cmd shortcuts layer; Fn (KEY_FN) is
  mapped to `compose` (KEY_COMPOSE) for both default and apple configs. The Apple
  SPI keyboard reports the top row as F1..F12, so the apple config maps
  F1/F2→brightnessdown/up, F10→mute, F11/F12→volumedown/up. XKB option
  `grp:menu_toggle` (replaces alt_shift) switches us/ru on single Fn press.
  Also set in `config/hypr/hyprland.lua` (`kb_options`) and `modules/home/kde-keyboard.nix`.
- HM backups: `modules/home-manager.nix` sets `overwriteBackup = true` because
  KDE rewrites `~/.gtkrc-2.0` as a regular file every login, which otherwise
  collides with `.gtkrc-2.0.backup` and fails HM activation.

## Shell / tools

- NixOS `programs.bash.shellAliases`: `ls/ll/la/lt` → eza; `cd` → zoxide
  (`programs.zoxide.flags = ["--cmd" "cd"]`); fzf keybindings + completion;
  ripgrep package. `cat` is intentionally **not** aliased to eza.
- Quickshell installed only, no config. No Neovim config.

## Coding practices when changing this repo

- Keep changes minimal; no duplicated config between NixOS and HM.
- NixOS-level tool/config → `modules/*.nix` (`nixos.modules`); user-level
  config/symlinks/scripts → `modules/home/*.nix` (`home.modules`).
- Native config files go in `config/<app>/...`, linked out-of-store via HM; do
  not generate them from Nix strings unless necessary.
- When adding a new app feature: add one `modules/<feature>.nix`, update
  `config/<app>/` + matugen template if themed, run `nix build` and (for
  Hyprland) `hyprland --verify-config`, then update this file if architecture changes.
- Never run `nixos-rebuild switch` without user consent/sudo; build with `nix build`
  to verify. `theme-apply` mutates live wallpaper/palette, use a temp state/test
  profile for destructive tests; for Waterfox CSS use a temp profile copy of
  `user.js` + `chrome/`.
- Browsers/OpenCode read theme at startup; say "restart" when reporting changes.
- Current working tree may have uncommitted/staged changes; don't reset user work.
