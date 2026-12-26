# SparkFrost

[English](README.md)

Un shell de gheață, aur și lumina stelelor pentru Wayland, scris în
[Quickshell](https://quickshell.org). Inspirat de meniurile din Wuthering Waves,
cu artă proprie. Merge singur sau ca shell în [Ryoku](https://ryoku.dev).

[![Ecranul de blocare se sparge în gheață și apare numele; apoi ediția Ryoku, tăiată de o katana](docs/images/hero.webp)](docs/SparkFrost.mp4)

**Filmul, 2 minute, cu sunet, în engleză** ([deschide fișierul](docs/SparkFrost.mp4) dacă nu pornește aici):

https://github.com/user-attachments/assets/86872891-12ed-40e9-bd19-794c0c196dda

## Ce face

**Un ecran de blocare cu intrare spectaculoasă.** Parola corectă sparge gheața, iar
din ea apare numele tău. În ediția Ryoku, o katana taie ecranul.

| | |
| --- | --- |
| ![Ecranul de blocare de gheață](docs/images/lock.webp) | ![Se sparge când parola e bună](docs/images/shatter.webp) |
| ![Ecranul de blocare Ryoku](docs/images/ryoku-lock.webp) | ![Tăiat de katana](docs/images/ryoku-cut.webp) |

**O bară cu o lume în ea.** Între grupurile ei e un peisaj care urmează ora reală,
anotimpul, vremea și luna din seara asta, cu artificii de Revelion. Sau unde care
urmează muzica. Patru stiluri: o linie de stele, o bandă, cioburi de cristal și o
mare gravată.

| | |
| --- | --- |
| ![Primăvara, vara, toamna și iarna, desenate în bară](docs/images/seasons.webp) | ![Cele patru stiluri de bară, pe muzică](docs/images/bars.webp) |

**Un lansator care se scurge ca cerneala.** Programe, jocuri din lansatoarele tale
cu copertele lor, ferestre deschise, acțiuni, calcule și căutare pe web.

![Lansatorul](docs/images/launcher.webp)

| | |
| --- | --- |
| ![Ferestre](docs/images/windows.webp) **Ferestre.** Toate ferestrele deschise pe o pagină, pe spații de lucru. | ![Meniul de oprire](docs/images/power.webp) **Oprire.** Desktopul îngheață cât alegi. |
| ![Egalizator](docs/images/equalizer.webp) **Egalizator.** Zece benzi prin PipeWire, cu presetări pentru muzică și pentru feluri de jocuri, toate la fel de tari. | ![Mixaj](docs/images/mixer.webp) **Mixaj.** Fiecare program are volumul lui, un contor live, ce cântă și ieșirea pe care cântă. |
| ![Versuri](docs/images/lyrics.webp) **Versuri.** Un rând pe desktop, în ritmul melodiei. Oprite până le pornești tu. | ![Centru de control](docs/images/control-center.webp) **Centru de control.** Muzica, comutatoarele, volumele și notificările la un loc. |
| ![Terminal](docs/images/terminal.webp) **Terminal.** Profilul tău, cu rame, etichete și un banner făcute de tine, plus scurtături și butoanele de oprire. | ![Calendar](docs/images/calendar.webp) **Calendar.** Zilele, vremea, răsăritul, apusul și luna. |

**Fiecare culoare e a ta.** Le alegi tu sau le ia din wallpaper. Setările se aplică
imediat, au căutare și arată în imagini ce înseamnă fiecare alegere. În română,
engleză și japoneză.

![Pagina de setări în trei culori](docs/images/colours.webp)

**Ediția Ryoku.** Un click: linii albe ca osul pe negru și un soare roșu. Încă unul
și revine aspectul tău.

| | |
| --- | --- |
| ![Ediția Ryoku](docs/images/ryoku.webp) | ![Lansatorul ei](docs/images/ryoku-launcher.webp) |

Mai sunt panouri de rețea, stocare, placă video și temperaturi, alarme și un
[mod joc](docs/mod-joc.md) care oprește efectele cât joci. Totul, pe larg:
[docs/functii.md](docs/functii.md).

*Pozele sunt făcute într-un banc de probă, cu nume, melodii și jocuri inventate.*

## Unde merge

| Compozitor | Bară, panouri, lansator | Spații de lucru | Blur în spatele sticlei | Lumină caldă |
| --- | --- | --- | --- | --- |
| Hyprland | da | da | da | `hyprsunset` |
| niri | da | da, pe fiecare ecran | da, de la 26.04 | `wlsunset` sau `gammastep` |
| Sway | da | da | nu are | `wlsunset` sau `gammastep` |
| KDE Plasma | da | da (desktopurile virtuale) | da | a lui Plasma |
| COSMIC | da | da | da | – |
| labwc | da | da | nu are | `wlsunset` sau `gammastep` |
| Wayfire | da | nu le spune | nu are | `wlsunset` sau `gammastep` |
| river 0.5 | doar cu un manager de ferestre care acceptă layer-shell | – | – | – |
| GNOME, Cinnamon | nu (nu au layer-shell) | – | – | – |

Cum a fost încercat: Sway, niri, labwc, Wayfire, COSMIC și KWin pe Arch, iar Sway pe
Debian sid și Fedora 45, fiecare cu tot shell-ul pornit. KWin a fost verificat fără
poze. Pe Hyprland shell-ul e folosit zilnic în Ryoku; singur acolo au fost
verificate spațiile de lucru și regulile de blur (0.52, 0.54 și 0.57), nu încă o
sesiune întreagă.

Are nevoie de Quickshell 0.3 sau mai nou. Merge și 0.2.1 din Fedora, fără blur și cu
spații de lucru doar pe Hyprland, niri, Sway și KDE; la fel `noctalia-qs` din
openSUSE. Instalarea și scoaterea au fost rulate cap-coadă, cu un utilizator nou, pe
Arch, Fedora, Debian, openSUSE, Void și NixOS 26.11, în Sway, fără placă video. În Ryoku a fost
folosit și pe sisteme întregi în mașină virtuală, din imaginile Ryoku pentru Void și NixOS, în niri:
autentificare, toate panourile, egalizatorul, blocarea, repornirea, scoaterea și oprirea.

## Cum îl folosești

### Singur

```sh
git clone https://github.com/BRSDaniel2/SparkFrost ~/sparkfrost
cd ~/sparkfrost
./run.sh               # doar îl încerci, lângă bara ta; Ctrl+C îl oprește
./install.sh --check   # ce lipsește și ce ar face instalarea
./install.sh           # îl instalează pentru contul tău; pornește la fiecare autentificare
./install.sh --remove  # îl scoate
```

Fără `git` (Ryoku pe NixOS vine fără el), asta în locul primei linii; instalatorul
îl împrumută apoi de la Nix doar pentru rularea aceea:

```sh
mkdir -p ~/sparkfrost && curl -L https://github.com/BRSDaniel2/SparkFrost/archive/main.tar.gz | tar xz --strip-components=1 -C ~/sparkfrost
```

Nu cere niciodată root. Unde sesiunea are servicii (KDE Plasma, COSMIC, niri,
Hyprland cu uwsm) pornește ca serviciu; în rest, `--autostart` adaugă un singur rând
marcat în fișierul compozitorului. `--replace` pune deoparte bara sau programul de
notificări care rulează ca serviciu. `--remove` le desface pe toate și pornește la
loc ce a fost pus deoparte. Setările SparkFrost rămân, dacă nu adaugi `--purge`.

Pachetele, cu toate cele opționale:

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

Pe NixOS, în configurația ta (cu PipeWire și `pulse` pornite), apoi
`./install.sh` ca mai sus:

```nix
environment.systemPackages = with pkgs; [
  cava lm_sensors pulseaudio libnotify curl
  # Quickshell, cu poze WebP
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

`./install.sh --check` îți arată rândul pentru sistemul tău. Fără cele opționale
pornește la fel și lipsește doar ce fac ele; fără un font japonez lipsesc semnele
japoneze.

`run.sh` ține shell-ul pornit: dacă Quickshell cade, îl repornește, iar după trei
căderi la rând revine într-un mod sigur, fără efecte.

### În Ryoku

```sh
./install.sh           # îl instalează sau îl actualizează și îl poartă tot
./install.sh --remove  # îl scoate; revine desktopul de dinainte
```

Tot înseamnă bara, lansatorul, notificările, ecranul de blocare, meniul de oprire,
pagina cu ferestre (SUPER + Tab) și setările (SUPER + .). Din magazin, *Use* din
Ryoku Settings → Desktop → Subshells face același lucru, iar dacă alegi alt desktop
acolo, fiecare parte revine la Ryoku. Nimic din Ryoku nu e modificat, doar alegerea
ta despre ce poartă. Când pleacă SparkFrost, pleacă și egalizatorul lui, și modul joc
pornit de el.

### Taste

Le pui în compozitorul tău. În Ryoku calea e `~/.config/quickshell/shell`.

| Comandă | Deschide |
| --- | --- |
| `qs -p ~/sparkfrost ipc call sparkfrost launcher` | lansatorul |
| `… sparkfrost toggle terminal` | un panou: `terminal`, `cc`, `media`, `network`, `thermals`, `storage`, `gpu`, `calendar`, `tray` |
| `… sparkfrost sound mix` | panoul de sunet la `play`, `mix` sau `eq` |
| `… sparkfrost power` | meniul de oprire |
| `… sparkfrost guide` | ghidul de la prima pornire, din nou |
| `… sparkfrost settings` | setările |
| `… sparkfrost game toggle` | modul joc: `on`, `off` sau `toggle` |

De exemplu, în configurația Lua a lui Hyprland:

```lua
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -p ~/sparkfrost ipc call sparkfrost launcher"))
```

și în cea a lui niri:

```kdl
Mod+Space { spawn "sh" "-c" "qs -p ~/sparkfrost ipc call sparkfrost launcher"; }
```

## Datele tale rămân la tine

SparkFrost nu are cont și nici telemetrie. Setările și profilul sunt fișiere în
`~/.config/sparkfrost`. Asta e tot ce cere de pe internet:

| Când | Ce | De la |
| --- | --- | --- |
| e ales un oraș | vremea de acolo | Open-Meteo |
| cauți un oraș | numele lui | Open-Meteo |
| un player dă o adresă web pentru copertă, cum face Spotify | poza aceea | adresa dată |
| asculți pe YouTube sau SoundCloud | coperta a ceea ce cântă | YouTube, SoundCloud |
| un joc Steam nu are copertă pe disc | coperta lui | Steam |
| pornești versurile (sunt oprite) | cuvintele, după titlu și artist | LRCLIB |
| pornești testul de viteză | date de test | Cloudflare |
| cauți pe web din lansator | pagina, în browserul tău | motorul ales de tine |

Primul oraș e ghicit din fusul orar, pe calculatorul tău. Șterge-l din Setări → Vreme
și vremea nu mai e cerută.

Două lucruri rămân pe calculatorul tău și e bine să le știi:

- Contorul microfonului din mixaj citește nivelul lui cât e deschis panoul. Nu se
  înregistrează nimic.
- *Coperte clare din browser* (oprit până îl pornești din Setări → Sunet) caută doar
  titlul care cântă în istoricul browserului, ca să-i găsească pagina. Nimic din
  istoric nu e păstrat sau trimis.

## Bine de știut

- **Setările au cale de întoarcere.** Se face o copie în fiecare zi în care s-a
  schimbat ceva și înainte de orice import, restaurare sau resetare (Setări →
  Sistem). *De dat altora* scrie un fișier fără numele, orașul, pozele și comenzile tale.
- **Se odihnește.** După un minut fără tastatură și mouse (și fără muzică) sau în
  spatele unei ferestre pe tot ecranul, animațiile se opresc. Setări → Animații ține
  cadrele pe secundă și fiecare efect.
- **După o actualizare Qt**, Quickshell trebuie recompilat pentru ea. SparkFrost te
  anunță; pe Arch și CachyOS o face `tools/rebuild-quickshell.sh`.
- **Egalizatorul** rulează un filtru PipeWire numit „SparkFrost EQ” și îți dă înapoi
  ieșirea veche când îl oprești.
- **Ceva nu merge?** Când SparkFrost rulează singur, `qs -p ~/sparkfrost ipc call sparkfrost report` arată
  compozitorul, ecranele și versiunile găsite, fără titluri de ferestre, rețele,
  fișiere sau locuri. Pune-l în mesajul tău.

## Dezvoltare

- `services/wm/` are câte un fișier mic pentru fiecare compozitor.
- `shaders/` ține efectele; după ce schimbi un `.frag` rulează
  `tools/build-shaders.sh` (are nevoie de `qsb` din `qt6-shadertools`).
- `tools/lint.sh` verifică regulile care țin bara ușoară și stabilă.
- `python3 tools/pack-subshell.py --out <folder>` face pachetul pentru Ryoku.

## Licență

GPL-3.0. Vezi `LICENSE` și `PROVENANCE.txt`. Un proiect făcut de un fan, fără legătură
cu Kuro Games sau Ryoku și fără materiale din joc.
