# SparkFrost

[Română](README.ro.md)

A desktop shell of ice, gold and starlight for Wayland, written in
[Quickshell](https://quickshell.org). Inspired by the menus of Wuthering Waves,
with its own art. It runs on its own, or as a shell inside
[Ryoku](https://ryoku.dev).

![The control center over a polar night](tools/subshell/preview.webp)

## What it does

![The four bar styles, in winter, autumn, spring and in the Ryoku edition](docs/images/bars.webp)

**The bar** comes in four styles: a line of stars, a band, crystal shards and an
engraved sea. Between its groups lives a landscape that follows the real hour,
the season and the weather, or waves that follow your music.

| | |
| --- | --- |
| ![Launcher](tools/subshell/screenshots/launcher.webp) **Launcher.** Programs, games from your launchers with their covers, open windows, actions, sums and web search. | ![Terminal](tools/subshell/screenshots/terminal.webp) **Terminal.** Your profile, with frames, tags and a banner you design, plus shortcuts and power. |
| ![Mixer](docs/images/mixer.webp) **Mixer.** Each program has its own volume, a live meter, what it plays and the output it plays on. | ![Equalizer](tools/subshell/screenshots/equalizer.webp) **Equalizer.** Ten bands through PipeWire, with presets for music and for kinds of games, all equally loud. |
| ![Ryoku edition](tools/subshell/screenshots/ryoku-edition.webp) **Ryoku edition.** One click: bone lines on black and a red sun. Another click brings your own look back. | ![Settings](tools/subshell/screenshots/settings.webp) **Settings.** They apply at once, have a search, and show in pictures what a choice looks like. English, Romanian, Japanese. |

There are also a control center, network, storage, graphics, temperatures, a
calendar with the weather, and a [game mode](docs/mod-joc.md) (in Romanian) that
stops the effects while you play.

*The pictures were made in a test bench, with invented names and songs.*

## Where it runs

| Compositor | Bar, panels, launcher | Workspaces | Blur behind the glass | Warm light |
| --- | --- | --- | --- | --- |
| Hyprland | yes | yes | yes | `hyprsunset` |
| niri | yes | yes, per screen | yes, from 26.04 | `wlsunset` or `gammastep` |
| Sway | yes | yes | it has none | `wlsunset` or `gammastep` |
| KDE Plasma | yes | yes (virtual desktops) | yes | Plasma's own |
| COSMIC | yes | yes | yes | – |
| labwc | yes | yes | it has none | `wlsunset` or `gammastep` |
| Wayfire | yes | it does not tell them | it has none | `wlsunset` or `gammastep` |
| river 0.5 | only with a window manager that supports layer-shell | – | – | – |
| GNOME, Cinnamon | no: they have no layer-shell | – | – | – |

How it was tested: Sway, niri, labwc, Wayfire, COSMIC and KWin on Arch, and Sway
on Debian sid and Fedora 45, each running the whole shell. KWin was checked
without pictures. On Hyprland the shell is used every day inside Ryoku; on its
own there, the workspaces and the blur rules (0.52, 0.54 and 0.57) were checked,
not yet a whole session.

It needs Quickshell 0.3 or newer. Fedora's 0.2.1 works too, without the blur, and
with workspaces only on Hyprland, niri, Sway and KDE.

## How you use it

### On its own

```sh
git clone https://github.com/BRSDaniel2/SparkFrost ~/sparkfrost
cd ~/sparkfrost
./run.sh --check   # what is missing, and the name of its package
./run.sh           # start it beside your current bar
./run.sh --solo    # or stop your current bar first
```

On Arch:

```sh
sudo pacman -S --needed quickshell pipewire cava lm_sensors networkmanager curl noto-fonts
```

Without `cava`, `lm_sensors` or NetworkManager it starts all the same and leaves
out only what they do. `noto-fonts-cjk` draws the Japanese signs.

`run.sh` keeps the shell running: if Quickshell falls it is started again, and
after three falls in a row it comes back in a safe mode without effects.

### Inside Ryoku

```sh
tools/ryoku-install.sh --check   # only checks
tools/ryoku-install.sh --use     # installs or updates it, and picks its bar
```

To go back, pick another bar in Ryoku Settings → Appearance → Bar.

### Keys

Bind these in your compositor. Inside Ryoku the path is
`~/.config/quickshell/shell`.

| Command | Opens |
| --- | --- |
| `qs -p ~/sparkfrost ipc call sparkfrost launcher` | the launcher |
| `… sparkfrost toggle terminal` | a panel: `terminal`, `cc`, `media`, `network`, `thermals`, `storage`, `gpu`, `calendar`, `tray` |
| `… sparkfrost sound mix` | the sound panel at `play`, `mix` or `eq` |
| `… sparkfrost settings` | the settings |
| `… sparkfrost game toggle` | game mode: `on`, `off` or `toggle` |

For example, in Hyprland's Lua config:

```lua
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -p ~/sparkfrost ipc call sparkfrost launcher"))
```

and in niri's:

```kdl
Mod+Space { spawn "sh" "-c" "qs -p ~/sparkfrost ipc call sparkfrost launcher"; }
```

## Your data stays with you

SparkFrost has no account and no telemetry. Your settings and profile are files
in `~/.config/sparkfrost`. This is all it asks the network for:

| When | What | From |
| --- | --- | --- |
| a city is set | the weather there | Open-Meteo |
| you look for a city | its name | Open-Meteo |
| a player gives a web address for its cover, as Spotify does | that picture | the address it gave |
| you play YouTube or SoundCloud | the cover of what plays | YouTube, SoundCloud |
| a Steam game has no cover on disk | its cover | Steam |
| you start the speed test | test data | Cloudflare |
| you search the web in the launcher | the page, in your browser | the engine you chose |

The first city is guessed from your time zone, on your computer. Clear it in
Settings → Weather and the weather is not asked for.

Two things stay on your computer, and are worth knowing:

- The microphone's meter in the mixer reads its level while that panel is open.
  Nothing is recorded.
- *Sharp covers from the browser* (off until you turn it on in Settings → Sound)
  looks up the one title that plays in your browser's history, to find its page.
  Nothing of the history is kept or sent.

## Good to know

- **It rests.** After a minute without keyboard and mouse (and without music), or
  behind a full-screen window, the animations stop. Settings → Motion holds the
  frame rate and every effect.
- **After a Qt update** Quickshell has to be rebuilt for it. SparkFrost tells you;
  on Arch and CachyOS `tools/rebuild-quickshell.sh` does it.
- **The equalizer** runs a PipeWire filter named "SparkFrost EQ" and gives your
  old output back when you turn it off.
- **Something is wrong?** `qs -p ~/sparkfrost ipc call sparkfrost report` prints
  the compositor, the screens and the versions it found, with no window titles,
  networks, files or places. Put it in your issue.

## Working on it

- `services/wm/` holds one small file for each compositor.
- `shaders/` holds the effects; after changing a `.frag` run
  `tools/build-shaders.sh` (it needs `qsb` from `qt6-shadertools`).
- `tools/lint.sh` checks the rules that keep the bar cheap and steady.
- `python3 tools/pack-subshell.py --out <folder>` builds the package for Ryoku.

The longer notes in `docs/` are in Romanian.

## Licence

GPL-3.0. See `LICENSE` and `PROVENANCE.txt`. A fan-made project, not affiliated
with Kuro Games or Ryoku, and without any material from the game.
