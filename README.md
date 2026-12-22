# Cat-Conky

A full-screen HUD-style Conky theme for the Linux desktop, in
[Catppuccin](https://catppuccin.com) Mocha. Big clock, clock rings, network,
storage and the top CPU/RAM processes, laid over a hand-drawn HUD artwork.

![preview](preview.png)

The layout is tuned for **1366x768**; every element is placed with absolute
coordinates (`goto` + `voffset`), so it is easy to move things around for other
resolutions (see `conky.conf`).

## Features

- Catppuccin Mocha palette, single consistent type scale (monofur)
- Clock with animated rings (Lua + Cairo)
- CPU / RAM / disk / free-space summary
- Network address, download and upload speed
- Top 5 processes by CPU and by RAM
- Click-through full-screen overlay: the desktop stays fully usable
- No window chrome, no taskbar entry, sits on the desktop

## Requirements

- conky 1.24 or newer, built with Imlib2 and Lua/Cairo
- an X11 desktop session
- Python 3 and `xdotool` (used by the click-through helper)

## Install

```bash
git clone git@github.com:touficmamdouh/cat-conky.git
cd cat-conky
./setup.sh            # auto-detects your network interface
./setup.sh wlan0      # ...or pass one explicitly
~/.conky/start-conky.sh
```

`setup.sh` installs the monofur font, copies the theme to `~/.conkyrc`,
`~/.lua/scripts/` and `~/.conky/`, and creates the launcher
`~/.conky/start-conky.sh`. An existing `~/.conkyrc` is backed up first.

To start it automatically, add `~/.conky/start-conky.sh` to your desktop's
autostart.

### If the clock rings do not appear

Conky's Lua `cairo` module ships separately from the main binary. If you run
conky from its AppImage and see `module 'cairo' not found`, extract the bundled
libraries once:

```bash
./conky.AppImage --appimage-extract
mkdir -p ~/.local/lib/conky
cp squashfs-root/usr/lib/conky/*.so ~/.local/lib/conky/
```

## Configuration

Everything lives in `conky.conf`:

- `__IFACE__` is replaced by `setup.sh` with your network interface
- colours are the Catppuccin Mocha hex values at the top of the text block
  (`f5c2e7` pink, `cdd6f4` text, `a6adc8` subtext, `cba6f7` mauve,
  `94e2d5` teal, `a6e3a1` green, `89b4fa` blue, `f9e2af` yellow)
- `disable_auto_reload yes` is intentional: edit the file, then restart conky

## Credits

- [Infinity Dark Conky Theme](https://www.deviantart.com/harshit1990/art/Infinity-Dark-Conky-Theme-422988337)
  by Harshit Yadav ([harshit1990](https://github.com/icanbeacoderdotcom)) -
  original HUD layout, artwork and rings script
- [Catppuccin](https://github.com/catppuccin/catppuccin) for the palette
- monofur typeface by Tobias Benjamin Köhler (freeware, see `fonts/monof_tt.txt`)

## License

MIT - see [LICENSE](LICENSE).
