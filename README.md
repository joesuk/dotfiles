Adapted from [LARBS](https://larbs.xyz)/[voidrice](https://github.com/LukeSmithxyz/voidrice).

- Runs on Artix Linux (OpenRC) on a Framework 13 laptop, with dwm started
  through `startx`. Nothing depends on systemd, so it also works on Arch.
- The desktop has a Windows 95 look: the dwm bar uses icon buttons for tags,
  with a Start button on tag 1 and a Recycle Bin on tag 9. GTK and lf use
  Chicago95-style icons, and the `super-cheatsheet` key overlay matches.
- Scripts live in `~/.local/bin/`. Every subdirectory is on `PATH` except
  `archive/`, which holds retired scripts.

## Programs configured

- **Window manager and bar:** [my fork of dwm](https://github.com/joesuk/dwm) and
  [Luke Smith's dwmblocks](https://github.com/lukesmithxyz/dwmblocks), with
  status scripts in `~/.local/bin/statusbar/`.
- **Terminal:** [my fork of st](https://github.com/joesuk/st), including a light
  mode on Alt+Shift+L that nvim follows live. tmux has pane parking and
  scrolling that works inside full-screen TUIs. Kitty is used only for vimwiki
  (`vw`), because it can show inline images.
- **Launcher:** [Luke Smith's dmenu](https://github.com/lukesmithxyz/dmenu).
  The dmenu and dwmblocks `config.h` files live in `~/.config/headers/` and
  are symlinked into the source trees.
- **Editor:** nvim (and vim), with vimtex and colors taken from the terminal palette.
- **Shell:** zsh, with fzf keys (Ctrl-R, Ctrl-T, Alt-C) and zoxide as `j`.
- **File manager:** lf, through `lfub` for ueberzug image previews.
  `T` opens the current folder as a thumbnail grid (see below).
- **Image viewer:** nsxiv, built from source with my config in
  `~/.config/headers/nsxiv_config.h`. In the grid (`pics`):
  - hjkl move, and Alt+Shift+J/K resize thumbnails (up to 512 px)
  - `H` goes to the parent folder; `L` picks a subfolder with dmenu
  - Enter opens a photo; there, hjkl flip photos, Alt+Shift+J/K zoom,
    and `q` or Enter go back to the grid
  - `q` in the grid closes it, and lf follows to the folder you ended in
- **Email:** neomutt with mbsync and msmtp. `mailcheck` syncs mail and
  sends a notification with the result.
- **Feeds and video:**
  - newsboat for RSS. `substack-sync` adds new Substack subscriptions daily.
  - `ytsub` auto-downloads new uploads from YouTube subscriptions, with a
    disk cap.
  - mpv plays video; `webcam` shows the camera through mpv.
- **Music:** mpd/ncmpcpp. Audio runs through PipeWire/WirePlumber;
  `sinktoggle` switches outputs.
- **Browser:** Firefox, hardened with [arkenfox](https://github.com/arkenfox/user.js).
  A pacman hook keeps arkenfox updated.
- **Documents:** zathura for PDFs. LaTeX macros and preambles live in `texmf`.
- **Notifications and input:** dunst for notifications, fcitx5 as the input method.

## Scripts worth knowing

- **Research from the terminal:**
  - `ytr` reads YouTube as text: search, transcripts, comments.
  - `rdt` searches and reads Reddit through Arctic Shift.
  - `cxsearch` runs a web search.
  - `fxr` reads JS-heavy or login-walled pages in a separate Firefox profile
    (started with `agentfox`).
  - `research-mcp` exposes all of these as an MCP server.
- **iCloud:** `icphotos-sync` syncs iCloud Photos and Apple Notes (as Markdown)
  through [icloud-for-omarchy](https://github.com/ferdousbhai/icloud-for-omarchy),
  built for Artix by [`bootstrap/install_icloud.sh`](bootstrap/install_icloud.sh).
- **Phone sync:** `phonesync` syncs folders to a phone with Syncthing.
- **Bluetooth headphones:** `bt-headphones` pairs Bose and AirPods over
  classic Bluetooth.
- **Pomodoro:** `pomo` runs a timer with a log, `pomostats` summarizes it.
- **Bookmarks:** `snip` types, adds and opens dmenu bookmarks.
  - Directory bookmarks: `~/.config/shell/bm-dirs`
  - File bookmarks: `~/.config/shell/bm-files`
  - `shortcuts` turns both into shell aliases and lf keys.

## Keeping `~` clean

Every config that can live in `~/.config/` does. `~/.zprofile` sets the XDG
variables that move the rest (git, aws, ipython, jupyter, texlive, vim, Python
history, GTK themes) out of `~`.

## Install

[`bootstrap/install.sh`](bootstrap/install.sh) installs these dotfiles and every
program in [`bootstrap/progs.csv`](bootstrap/progs.csv):

```
curl -LO https://raw.githubusercontent.com/joesuk/dotfiles/main/bootstrap/install.sh
```

Other scripts in `bootstrap/`:

- `install_minimal.sh`: a smaller install
- `install_power.sh`: Framework power setup (TLP, battery charge limit, Wi-Fi power saving)
- `install_icloud.sh`: iCloud Notes and Photos
- `setup.sh`: links the dmenu and dwmblocks headers
- `rootfs/`: reference copies of every hand-edited file under `/etc`
  (pacman hooks, udev rules, modprobe options, and so on)

The suckless programs are built from source in `~/.local/src` and installed to
`/usr/local/bin`. nsxiv is built the same way, but `install.sh` doesn't do
that yet: clone it into `~/.local/src/nsxiv`, symlink
`~/.config/headers/nsxiv_config.h` to `config.h`, and run `sudo make install`.

## What it looks like

![neofetch](/.local/share/neofetch.png)
