# SparkFrost

[Română](README.ro.md)

A desktop shell of ice, gold and starlight for Wayland, written in
[Quickshell](https://quickshell.org). Inspired by the menus of Wuthering Waves,
with its own art. It runs on its own, or as a shell inside
[Ryoku](https://ryoku.dev).

[![The lock screen breaks into ice and the name appears; then the Ryoku edition, cut open by a katana](docs/images/hero.webp)](docs/SparkFrost.mp4)

**The film, 2 minutes, with sound** ([open the file](docs/SparkFrost.mp4) if it does not play here):

https://github.com/user-attachments/assets/86872891-12ed-40e9-bd19-794c0c196dda

## What it does

**A lock screen that makes an entrance.** The right password shatters the ice, and
your name appears in it. In the Ryoku edition a katana cuts the screen open.

| | |
| --- | --- |
| ![The ice lock screen](docs/images/lock.webp) | ![It breaks when the password is right](docs/images/shatter.webp) |
| ![The Ryoku lock screen](docs/images/ryoku-lock.webp) | ![Cut open](docs/images/ryoku-cut.webp) |

**A bar with a world in it.** Between its groups lives a landscape that follows the
real hour, the season, the weather and tonight's moon, with fireworks on New Year's
Eve. Or let waves follow your music. Four styles: a line of stars, a band, crystal
shards and an engraved sea.

| | |
| --- | --- |
| ![Spring, summer, autumn and winter, drawn in the bar](docs/images/seasons.webp) | ![The four bar styles, moving to music](docs/images/bars.webp) |

**A launcher that drips down like ink.** Programs, games from your launchers with
their covers, open windows, actions, sums and web search.

![The launcher](docs/images/launcher.webp)

| | |
| --- | --- |
| ![Windows](docs/images/windows.webp) **Windows.** Every open window on one page, by workspace. | ![Power menu](docs/images/power.webp) **Power.** The desktop freezes over while you choose. |
| ![Equalizer](docs/images/equalizer.webp) **Equalizer.** Ten bands through PipeWire, with presets for music and for kinds of games, all equally loud. | ![Mixer](docs/images/mixer.webp) **Mixer.** Each program has its own volume, a live meter, what it plays and the output it plays on. |
| ![Lyrics](docs/images/lyrics.webp) **Lyrics.** One line on the desktop, in time with the song. Off until you turn it on. | ![Control center](docs/images/control-center.webp) **Control center.** Music, switches, volumes and notifications in one place. |
| ![Terminal](docs/images/terminal.webp) **Terminal.** Your profile, with frames, tags and a banner you design, plus shortcuts and power. | ![Calendar](docs/images/calendar.webp) **Calendar.** The days, the weather, sunrise, sunset and the moon. |

**Every colour is yours.** Pick them, or take them from your wallpaper. Settings
apply at once, have a search, and show in pictures what a choice looks like. In
English, Romanian and Japanese.

![The settings page in three colours](docs/images/colours.webp)

**The Ryoku edition.** One click: bone lines on black and a red sun. Another click
brings your own look back.

| | |
| --- | --- |
| ![The Ryoku edition](docs/images/ryoku.webp) | ![Its launcher](docs/images/ryoku-launcher.webp) |

There are also network, storage, graphics and temperature panels, alarms, and a
[game mode](docs/mod-joc.md) (in Romanian) that stops the effects while you play. Everything it does is
listed in [docs/functii.md](docs/functii.md) (in Romanian).

*The pictures were made in a test bench, with invented names, songs and games.*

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
with workspaces only on Hyprland, niri, Sway and KDE; so does openSUSE's
`noctalia-qs`. The whole install and removal was run as a new user on Arch, Fedora,
Debian, openSUSE, Void and NixOS 26.11, under Sway without a graphics card. Inside Ryoku it was also
used on whole systems in a virtual machine, from Ryoku's own images for Void and NixOS, under niri:
login, every panel, the equalizer, the lock screen, restart, removal and shutdown.

## How you use it

### On its own

```sh
git clone https://github.com/BRSDaniel2/SparkFrost ~/sparkfrost
cd ~/sparkfrost
./run.sh               # only try it, beside your current bar; Ctrl+C ends it
./install.sh --check   # what is missing, and what an install would do
./install.sh           # install it for your account; it starts at every login
./install.sh --remove  # take it out again
```

Without `git` (Ryoku on NixOS comes without it), this in place of the first line; the
installer then borrows it from Nix for that one run:

```sh
mkdir -p ~/sparkfrost && curl -L https://github.com/BRSDaniel2/SparkFrost/archive/main.tar.gz | tar xz --strip-components=1 -C ~/sparkfrost
```

It never asks for root. Where the session has services (KDE Plasma, COSMIC, niri,
Hyprland with uwsm) it starts as one; elsewhere `--autostart` adds one marked line
to the compositor's file. `--replace` puts aside a bar or a notification program
that runs as a service. `--remove` undoes each of these and starts again what was
put aside. Your SparkFrost settings stay, unless you add `--purge`.

The packages, with every optional one:

```sh
# Arch
sudo pacman -S --needed quickshell pipewire pipewire-pulse wireplumber cava lm_sensors networkmanager curl libnotify qt6-imageformats noto-fonts noto-fonts-cjk
# Fedora 45
sudo dnf install quickshell pipewire-pulseaudio wireplumber pipewire-utils pulseaudio-utils cava lm_sensors NetworkManager curl iproute libnotify qt6-qtimageformats google-noto-sans-fonts google-noto-sans-mono-fonts google-noto-sans-cjk-fonts
# Debian unstable
sudo apt install quickshell qml6-module-qtquick-effects qml6-module-qt-labs-folderlistmodel qt6-image-formats-plugins pipewire-pulse wireplumber pipewire-bin pulseaudio-utils cava lm-sensors network-manager curl iproute2 libnotify-bin fonts-noto-core fonts-noto-mono fonts-noto-cjk
# Void
sudo xbps-install -S quickshell pipewire wireplumber cava lm_sensors NetworkManager curl iproute2 pulseaudio-utils libnotify qt6-imageformats qt6-svg noto-fonts-ttf noto-fonts-cjk
# openSUSE Tumbleweed
sudo zypper install noctalia-qs pipewire-pulseaudio wireplumber pipewire-tools pulseaudio-utils cava sensors NetworkManager curl iproute2 util-linux libnotify-tools qt6-imageformats google-noto-sans-fonts google-noto-sans-mono-fonts google-noto-sans-jp-fonts
```

On NixOS, in your configuration (with PipeWire and its `pulse` turned on), and then
`./install.sh` as above:

```nix
environment.systemPackages = with pkgs; [
  cava lm_sensors pulseaudio libnotify curl
  # Quickshell, with WebP pictures
  (symlinkJoin {
    name = "quickshell-webp";
    paths = [ quickshell ];
    nativeBuildInputs = [ makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/quickshell --prefix QT_PLUGIN_PATH : ${qt6.qtimageformats}/${qt6.qtbase.qtPluginPrefix}
      ln -sf quickshell $out/bin/qs
    '';
  })
];
fonts.packages = with pkgs; [ noto-fonts noto-fonts-cjk-sans ];
```

`./install.sh --check` prints the line for your system, except on NixOS. Without the optional ones it
starts all the same and leaves out only what they do; without a Japanese font it
leaves out the Japanese signs.

`run.sh` keeps the shell running: if Quickshell falls it is started again, and
after three falls in a row it comes back in a safe mode without effects.

### Inside Ryoku

```sh
./install.sh           # installs or updates it, and wears all of it
./install.sh --remove  # takes it out; the desktop you had before comes back
```

All of it is the bar, the launcher, the notifications, the lock screen, the power
menu, the page of windows (SUPER + Tab) and the settings (SUPER + .). From the store, *Use* in Ryoku
Settings → Desktop → Subshells does the same, and picking another desktop there
gives each part back to Ryoku. Nothing of Ryoku's is edited: only your choice of
what to wear. When SparkFrost leaves, its equalizer and the game mode it turned on
leave too.

### Keys

Bind these in your compositor. Inside Ryoku the path is
`~/.config/quickshell/shell`.

| Command | Opens |
| --- | --- |
| `qs -p ~/sparkfrost ipc call sparkfrost launcher` | the launcher |
| `… sparkfrost toggle terminal` | a panel: `terminal`, `cc`, `media`, `network`, `thermals`, `storage`, `gpu`, `calendar`, `tray` |
| `… sparkfrost sound mix` | the sound panel at `play`, `mix` or `eq` |
| `… sparkfrost power` | the power menu |
| `… sparkfrost guide` | the first-run guide, again |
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
| you turn on the lyrics (they are off) | the words, by the song's title and artist | LRCLIB |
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

- **Your settings have a way back.** A copy is made each day something changed, and
  before every import, restore and reset (Settings → System). *To give away* writes
  a file without your name, city, pictures and commands.
- **It rests.** After a minute without keyboard and mouse (and without music), or
  behind a full-screen window, the animations stop. Settings → Motion holds the
  frame rate and every effect.
- **After a Qt update** Quickshell has to be rebuilt for it. SparkFrost tells you;
  on Arch and CachyOS `tools/rebuild-quickshell.sh` does it.
- **The equalizer** runs a PipeWire filter named "SparkFrost EQ" and gives your
  old output back when you turn it off.
- **Something is wrong?** When SparkFrost runs on its own, `qs -p ~/sparkfrost ipc call sparkfrost report` prints
  the compositor, the screens and the versions it found, with no window titles,
  networks, files or places. Put it in your issue. Inside Ryoku, write the version
  of Ryoku and of SparkFrost instead.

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
