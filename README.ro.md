# SparkFrost

[English](README.md)

Un shell pentru Hyprland, scris în Quickshell, în limbajul vizual al meniurilor
din Wuthering Waves: plăci de ardezie teal-negru, text fildeș, un singur auriu,
linii fine care se termină în puncte, insigne în formă de romb și stele cu patru
colțuri. Gheața și lumina trăiesc pe muchii și în mișcare: brumă care crește din
colțuri, sclipiri rare, praf de stele care urmează muzica.

Merge ca stil de bară în [Ryoku](https://github.com/ryoku-dev) (îl alegi din
Ryoku Settings → Appearance → Bar) sau singur, cu `qs -p`:

- **În Ryoku:** pe toate compozitoarele lui (Hyprland, niri, Wayfire), prin
  serviciul neutru `Wm` al lui Ryoku.
- **Singur:** pe compozitoarele din tabelul de mai jos, cu `./run.sh`.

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

Rulat pe Arch (Quickshell 0.3.2, Qt 6.12), Debian sid (0.3.2, Qt 6.11) și
Fedora 45 (0.2.1, Qt 6.11: fără blur, iar spațiile de lucru doar pe Hyprland,
niri, Sway și KDE). Fără NetworkManager, `lm_sensors` sau `cava` pornește
normal; lipsește doar ce fac ele. `./run.sh --check` spune ce lipsește și cum
se numește pachetul.

Când ceva nu merge, `qs -p ~/sparkfrost ipc call sparkfrost report` arată ce a
găsit shell-ul (compozitor, ecrane, versiuni), fără nume de ferestre, rețele,
fișiere sau locuri.

Tot ce ține de compozitor stă în `services/Compositor.qml`, cu câte un modul
pentru fiecare în `services/wm/`.

## Ce conține

| Zonă | Ce face |
| --- | --- |
| **Bară, în patru stiluri** | **Linie** (o linie de rezonanță cu spațiile de lucru ca stele și ceasul ca emblemă între două semilune), **Bandă** (banda din Terminal, cu taburi și capsule), **Cioburi** (plăci de gheață unghiulare cu ramă luminoasă, fațete și sclipiri) sau **Gravură** (o mare tăiată în linii, cu soarele ziua și luna noaptea). Toate arată fereastra activă, ceasul, data și vremea, CPU, temperatura, RAM, GPU, traficul, redarea, volumul, rețeaua și notificările. Între grupuri, sunetul curge ca o undă tematică (gheață, auroră, jar sau astral) ori în alte 7 moduri; cerul din spate, firele de lumină și semilunele ceasului sunt vii. |
| **Butonul-stea și Terminalul** | O stea aurie cu o semilună care se rotește într-un inel punctat. La click se deschide Terminalul, ca meniul ESC din joc: portretul tău într-un arc, peste un banner ales de tine, cu rama clasică subțire de aur sau cu una făcută de tine în atelierul de rame (șapte stiluri, cinci forme de banner, patru de portret, pietre, culori, pe muzică) și cu ninsoare, scântei, stele, ploaie, petale sau ceață peste banner; tag de titlu făcut în atelierul de etichete (opt forme, culorile tale, o iconiță și zece efecte pe straturi: gheață, lumină care trece, scântei, puls, degrade care curge, aurora, flăcări, lumini pe contur, text în val, glitch), până la patru etichete în plus, panglică, ID, bio, rânduri cu date reale, scurtături și butoanele de pornire. |
| **Centru de control** | Ca meniurile din joc: cine și de cât timp, cardul de redare (copertă în ramă cu colțuri, unda-semnătură ca linie de progres, cu cap de redare), comutatoare (Wi-Fi, Bluetooth, Nu deranja, Lumină caldă, Mod joc, Microfon), sunetul (volumul general cu nivelul live, dispozitivul de ieșire, programele care cântă, fiecare cu volumul lui), luminozitate, notificări noi marcate cu rombul roșu. |
| **Sunet** | Trei file. **Redare**: copertă mare, unda mare (click = salt, săgețile = ±5 s), amestecare, repetare, alegerea playerului. **Mixaj**: fiecare program cu volumul, un contor live al sunetului lui și dispozitivul pe care cântă (îl muți doar pe el sau îl lași pe „Implicit”); când în spatele sunetului e un player (un tab YouTube în browser, Spotify, mpv…), rândul arată ce cântă: miniatura clipului sau coperta albumului, titlul, canalul și site-ul, LIVE la transmisiuni, plus butoanele acelui player; ieșirile și microfoanele, cu cel implicit marcat. **Egalizator**: 10 benzi prin PipeWire ca niște canale de energie și curba reală a sumei lor, vie peste spectru (ce auzi, de la sub-bas la aer); 8 presetări de muzică, 11 de jocuri (cea potrivită jocului din față e marcată) și „Personalizat”. Fiecare presetare sună la fel de tare, iar o schimbare trece fără clic, în ~0,15 s; o corecție pentru ieșire (căști sau boxe, ținută pe fiecare dispozitiv), bas la volum mic și protecția auzului (doza OMS pe săptămână, volum maxim blocabil cu PIN) ([docs/egalizator-jocuri.md](docs/egalizator-jocuri.md)). |
| **Rețea** | Tip, interfață, IP, viteza legăturii, trafic, **test de viteză**, **server DNS**. |
| **Temperaturi, stocare, GPU** | CPU, GPU și NVMe față de limitele lor; memorie și discuri; încărcarea, VRAM-ul, frecvența și consumul plăcii video. |
| **Calendar și vreme** | Luna, ora mare, vremea (Open-Meteo, fără cheie) și graficul pe următoarele ore. |
| **Ediția Ryoku** | Setări → Aspect → Ediția. Un click îmbracă tot shell-ul după [ryoku.dev](https://ryoku.dev/): alb-os pe negru, linii de gravură, semnul 力. Pe bară e o mare gravată care se umflă pe muzică, iar soarele Hyperion o străbate după ora reală (noaptea, luna). Bannerul devine o gravură vie, cu un chenar care îi arată culorile adevărate. Înapoi la SparkFrost: revin exact setările tale. Ediție făcută de un fan, nu una oficială Ryoku. |
| **Setări** | Așezate ca Ryoku QS Bar Settings: navigare cu kanji, bara live în previzualizare, secțiuni numerotate care se pliază. Pagini: Aspect, Bară (cu carduri de formă), Identitate (profilul din Terminal), Sunet, Limbă (**română, English, 日本語**), Animații, Vreme, Sistem. Totul se aplică imediat. |
| **Fundal** | Opțional, un fundal animat desenat de SparkFrost (GIF sau WebP animat, pe fiecare ecran, pe loc în modul joc și cât o fereastră e pe tot ecranul) și o imagine sau un GIF pe sticla panourilor, sub conținut. |
| **Mod joc** | Pornește singur cu un joc: oprește efectele, analiza sunetului și citirile dese, ține notificările urgente, iar bara poate dispărea ([docs/mod-joc.md](docs/mod-joc.md)). |
| **Stabilitate** | Setări → Sistem → Stabilitate: dacă Quickshell e compilat pentru alt Qt sau nu mai pornește, dacă o actualizare a schimbat Qt sub shell-ul pornit (cu buton de repornire) și căderile din ultimele 14 zile. Se verifică la pornire și după fiecare actualizare de pachete, nu pe ceas. |

Fiecare panou se deschide ca în joc: o stea-flare în punctul de unde coboară,
bruma care crește din colțuri în 1,4 s, două lumini care aleargă pe contur și o
steluță care coboară pe linia punctată; conținutul intră pe rând, liniile
secțiunilor se trag din etichetă, iar diamantele se rotesc la locul lor. La
hover, rândurile primesc selecția din joc (ramă kaki și marcajul -|•|-) și o
rază de lumină; fiecare apăsare lasă o undă, un comutator pornit aruncă o
scânteie, o piesă nouă vine cu un flare peste copertă. Bara de progres e un rând
de glife ca semnul Tacet din joc: ace care urmează basul, mediile, înaltele și
volumul, un cap de redare făcut doar din lumină, istoria piesei păstrată în
glifele redate și unde care pornesc din capul de redare la fiecare bătaie și
aprind tot rândul. Același rând de glife e unda din bară. Efectele sunt shadere
și animatoare pe firul de randare; ce rulează singur (unda, scanarea copertei,
contoarele) se oprește când panoul e închis.

## În Ryoku

Ryoku ține shell-urile ca „subshells”. Instalarea trece prin verificatorul
magazinului lui și nu atinge fișierele Ryoku:

```sh
./install.sh --check   # doar verifică
./install.sh           # instalează sau actualizează și pune tot
./install.sh --remove  # scoate tot; revine desktopul de dinainte
```

Tot înseamnă bara, lansatorul, notificările, ecranul de blocare, pagina cu
ferestre (SUPER + Tab) și setările (SUPER + .). La fel face și „Use” din Ryoku
Settings → Desktop → Subshells; dacă alegi alt desktop acolo, fiecare parte revine
la Ryoku, iar egalizatorul și modul de joc pornite de SparkFrost se opresc.

## Singur, fără Ryoku

```fish
cd ~/sparkfrost
./run.sh --check      # ce lipsește
./run.sh              # pornește lângă shell-ul actual
./run.sh --solo       # sau: oprește întâi bara actuală
./run.sh --safe       # fără efecte continue, dacă ceva nu merge
```

Ca să rămână, pornind la fiecare login:

```sh
./install.sh              # instalează pentru contul tău, fără root
./install.sh --autostart  # Sway, labwc, Hyprland fără uwsm: adaugă și linia de pornire
./install.sh --replace    # pune deoparte bara și notificările pornite ca servicii
./install.sh --remove     # desface tot ce a făcut; --purge șterge și setările
```

`run.sh` ține shell-ul pornit: dacă Quickshell cade, îl pornește din nou; după
trei căderi la rând îl pornește în modul sigur, iar dacă pică și așa, se oprește
și spune unde e jurnalul. GNOME nu are layer-shell, deci SparkFrost nu poate
merge acolo; `--check` o spune.

Ce trebuie instalat pe Arch, dacă lipsește:

```fish
sudo pacman -S --needed quickshell pipewire cava lm_sensors networkmanager curl noto-fonts btop
```

Opțional: `noto-fonts-cjk` (interfața în japoneză), `zenity` sau `kdialog`
(butonul „Alege…” pentru avatar și banner), `matugen` (accent din wallpaper),
`hyprsunset` (lumină caldă). Pentru temperaturi, rulează o dată
`sudo sensors-detect`.

### Scurtături (Hyprland cu config Lua)

```lua
-- Singur: qs -p ~/sparkfrost. În Ryoku: qs -p ~/.config/quickshell/shell.
local sparkfrost = "qs -p ~/sparkfrost ipc call sparkfrost"
hl.bind("SUPER + T", hl.dsp.exec_cmd(sparkfrost .. " toggle terminal"), { description = "SparkFrost: Terminal" })
hl.bind("SUPER + N", hl.dsp.exec_cmd(sparkfrost .. " toggle cc"), { description = "SparkFrost: centru de control" })
hl.bind("SUPER + M", hl.dsp.exec_cmd(sparkfrost .. " toggle media"), { description = "SparkFrost: sunet" })
hl.bind("SUPER + V", hl.dsp.exec_cmd(sparkfrost .. " sound mix"), { description = "SparkFrost: mixaj" })
hl.bind("SUPER + I", hl.dsp.exec_cmd(sparkfrost .. " settings"), { description = "SparkFrost: setări" })
hl.bind("SUPER + G", hl.dsp.exec_cmd(sparkfrost .. " game toggle"), { description = "SparkFrost: mod joc" })
```

Panouri pentru `toggle`: `terminal`, `cc`, `media`, `network`, `thermals`,
`storage`, `gpu`, `calendar`. `sound` deschide panoul Sunet direct pe o filă:
`play`, `mix` sau `eq`. `game` pornește sau oprește modul joc: `on`, `off` sau
`toggle`.

## Mod joc

Cât joci, SparkFrost lasă calculatorul jocului: fără animații și efecte proprii,
fără analiza sunetului pentru bară, cu GIF-urile pe loc, cu citirile la 10 s în
loc de 1–2 s, doar cu notificările urgente și, dacă vrei, fără bară; Hyprland
rămâne fără animații, blur și umbre până la sfârșitul jocului. Pornește singur
cât e deschisă fereastra unui joc. Bara desenează 0 cadre pe secundă în modul
joc, iar în repaus, în afara lui, toate ornamentele lente se mișcă pe același
ceas de 30 fps, nu la fiecare cadru al unui ecran de 240 Hz. Detalii și cum
măsori pe calculatorul tău: [docs/mod-joc.md](docs/mod-joc.md).

## Bine de știut

- **Blur-ul îl face Hyprland.** SparkFrost adaugă reguli de layer doar pentru
  propriile suprafețe (`sparkfrost-*`), iar bara folosește `xray`, așa că
  Hyprland nu refăce blur-ul ei la fiecare cadru. Regulile se pun la loc după
  orice reîncărcare a configurației.
- **Debian, Ubuntu, openSUSE:** modulele QML ale lui Qt sunt pachete separate
  (`qml6-module-…`). `./run.sh --check` spune exact care lipsește.
- **Fără placă grafică** (desenare doar pe procesor): shell-ul pornește cu
  plăci simple și text lizibil, fără efecte.
- **Setările** sunt în `~/.config/sparkfrost/settings.json`. Profilul din
  Terminal (nume, avatar, banner, tag-uri, bio) se completează din Setări →
  Identitate și rămâne doar pe calculatorul tău.
- **Mixajul** mută un program pe alt dispozitiv prin metadata PipeWire
  (`pw-metadata`, cum face și pavucontrol); WirePlumber îl reconectează pe loc.
  „Implicit” îl lasă din nou să urmeze ieșirea sistemului. Pe bară, click dreapta
  pe volum deschide Mixajul, iar click pe rotiță pune sunetul pe mut.
- **Ce cânți pe web** vine de la browser prin MPRIS (Firefox, Chrome, Brave și
  celelalte), pentru orice site cu player media: YouTube, YouTube Music,
  SoundCloud, Twitch, Spotify Web și altele. Dacă browserul nu trimite poza,
  pentru YouTube se ia miniatura clipului de la `i.ytimg.com`, după adresa lui.
  Pozele animate (GIF, WebP animat) se mișcă, dar numai cât e panoul deschis.
- **Imaginea ta pentru un program**: un joc sau Discord nu trimit nicio poză.
  În Mixaj, un click pe miniatura lor îți alege o imagine sau un GIF; click
  dreapta o șterge. Se păstrează în setări (`programArt`), după numele
  programului.
- **Egalizatorul** pornește o instanță PipeWire cu un filter-chain („SparkFrost
  EQ”) și mută ieșirea pe el; când îl oprești, revine ieșirea veche. Un program
  mutat din Mixaj direct pe difuzoare ocolește egalizatorul. Filtrul are două
  lanțuri de benzi: cel tăcut primește noile câștiguri și apoi cele două se
  încrucișează, ca o schimbare să nu facă clic.
- **Wallpaper-ul** nu e desenat de SparkFrost.
- **Când se actualizează Qt**, Quickshell trebuie recompilat pentru el.
  SparkFrost te anunță; pe Arch și CachyOS, `tools/rebuild-quickshell.sh`
  recompilează și instalează pachetul dintr-o comandă, cu versiunea din
  depozit, așa că orice recompilare oficială de mai târziu îl înlocuiește.
- **Un raport de stabilitate** pentru calculatorul tău: `tools/stability-check.sh`
  adună versiunile, căderile de la o dată încoace, avertismentele din jurnal și
  consumul de procesor și memorie, fără să schimbe nimic.
- **Când nimeni nu se uită**, bara stă: după un minut fără tastatură și mouse
  (fără muzică) sau cât o fereastră e pe tot ecranul, animațiile se opresc, iar
  citirile se răresc. Cu muzică, bara desenează atâtea cadre câte sunt alese în
  Setări → Animații (30 implicit), nu cât frecvența monitorului.

## Dezvoltare

- `shaders/`: efectele animate. După ce schimbi un `.frag`, rulează
  `tools/build-shaders.sh` (are nevoie de `qsb` din `qt6-shadertools`). Fișierele
  `.qsb` se publică odată cu sursele.
- `tools/pack-subshell.py --out <folder>` scrie exact ce ar adăuga un pull request
  pentru magazin (`subshells/sparkfrost/`, cu `item.toml`), scris de
  `tools/pack-subshell.py`.
  Metadatele sunt în `tools/store-entry.json`.
- `docs/cercetare-wuwa.md`: cercetarea pe care se sprijină designul (limbajul
  vizual și mișcarea din joc, gheață, sticlă și lumină, performanța în Qt Quick
  și Hyprland).

## Licență

GPL-3.0. Vezi `LICENSE` și `PROVENANCE.txt`. SparkFrost nu e afiliat cu Kuro
Games și nu conține materiale din joc.
