# SparkFrost

Un shell pentru Hyprland, scris în Quickshell, în limbajul vizual al meniurilor
din Wuthering Waves: plăci de ardezie teal-negru, text fildeș, un singur auriu,
linii fine care se termină în puncte, insigne în formă de romb și stele cu patru
colțuri. Gheața și lumina trăiesc pe muchii și în mișcare: brumă care crește din
colțuri, sclipiri rare, praf de stele care urmează muzica.

Merge ca stil de bară în [Ryoku](https://github.com/ryoku-dev) (îl alegi din
Ryoku Settings → Bar Studio) sau singur, cu `qs -p`.

## Ce conține

| Zonă | Ce face |
| --- | --- |
| **Bară, în trei stiluri** | **Linie** (o linie de rezonanță cu spațiile de lucru ca stele și ceasul ca emblemă între două semilune), **Bandă** (banda din Terminal, cu taburi și capsule) sau **Cioburi** (plăci de gheață unghiulare cu ramă luminoasă, fațete și sclipiri). Toate arată fereastra activă, ceasul, data și vremea, CPU, temperatura, RAM, GPU, traficul, redarea, volumul, rețeaua și notificările. Între grupuri, praful de stele urmează muzica în 8 moduri. |
| **Butonul-stea și Terminalul** | O stea aurie cu o semilună care se rotește într-un inel punctat. La click se deschide Terminalul, ca meniul ESC din joc: portretul tău într-un arc, peste un banner ales de tine; tag de titlu în șase tonuri, panglică, ID, bio, rânduri cu date reale, scurtături și butoanele de pornire. |
| **Centru de control** | Redare cu unda-semnătură, Wi-Fi, Bluetooth, Nu deranja, Lumină caldă, Mod joc, Microfon, volum, luminozitate, notificări. |
| **Redare** | Copertă, unda mare (click = salt în piesă) și **egalizator cu 10 benzi** prin PipeWire, cu 8 preseturi. |
| **Rețea** | Tip, interfață, IP, viteza legăturii, trafic, **test de viteză**, **server DNS**. |
| **Temperaturi, stocare, GPU** | CPU, GPU și NVMe față de limitele lor; memorie și discuri; încărcarea, VRAM-ul, frecvența și consumul plăcii video. |
| **Calendar și vreme** | Luna, ora mare, vremea (Open-Meteo, fără cheie) și graficul pe următoarele ore. |
| **Setări** | Așezate ca Ryoku QS Bar Settings: navigare cu kanji, bara live în previzualizare, secțiuni numerotate care se pliază. Pagini: Aspect, Bară (cu carduri de formă), Identitate (profilul din Terminal), Sunet, Limbă (**română, English, 日本語**), Animații, Vreme, Sistem. Totul se aplică imediat. |

Fiecare panou se deschide ca în joc: o stea-flare în punctul de unde coboară,
bruma care crește din colțuri în 1,4 s și două lumini care aleargă pe contur.
Efectele sunt shadere și animatoare pe firul de randare, deci nu rulează
JavaScript la fiecare cadru.

## În Ryoku (Bar Studio)

```fish
git clone https://github.com/BRSDaniel2/sparkfrost ~/sparkfrost
cd ~/sparkfrost
./tools/ryoku-install.sh          # instalează sau actualizează după o modificare
./tools/ryoku-install.sh --use    # și trece bara pe SparkFrost
```

Scriptul construiește un mic registru RyoStore local în
`~/.cache/sparkfrost/ryostore` și rulează
`RYOSTORE_BASE=file://… ryostore install barstyles sparkfrost`, așa că SparkFrost
primește chitanța magazinului și apare în Bar Studio. Nu atinge alte fișiere
Ryoku. Înapoi la bara ta: alege-o în Bar Studio sau rulează
`ryoku-shell barstyle qsbar`. Dezinstalare: `ryostore remove barstyles sparkfrost`.

În Ryoku, SparkFrost folosește serviciile shell-ului: notificările, „Nu
deranja”, lumina caldă, modul joc și analiza de sunet. Blur-ul global rămâne în
Ryoku Settings → Window Manager.

## Singur, fără Ryoku

```fish
cd ~/sparkfrost
./run.sh --check      # ce lipsește
./run.sh              # pornește lângă shell-ul actual
./run.sh --solo       # sau: oprește întâi bara actuală
```

Ce trebuie instalat pe Arch, dacă lipsește:

```fish
sudo pacman -S --needed quickshell cava lm_sensors networkmanager curl noto-fonts btop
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
hl.bind("SUPER + M", hl.dsp.exec_cmd(sparkfrost .. " toggle media"), { description = "SparkFrost: redare" })
hl.bind("SUPER + I", hl.dsp.exec_cmd(sparkfrost .. " settings"), { description = "SparkFrost: setări" })
```

Panouri pentru `toggle`: `terminal`, `cc`, `media`, `network`, `thermals`,
`storage`, `gpu`, `calendar`.

## Bine de știut

- **Blur-ul îl face Hyprland.** SparkFrost adaugă reguli de layer doar pentru
  propriile suprafețe (`sparkfrost-*`), iar bara folosește `xray`, așa că
  Hyprland nu refăce blur-ul ei la fiecare cadru. Regulile se pun la loc după
  orice reîncărcare a configurației.
- **Setările** sunt în `~/.config/sparkfrost/settings.json`. Profilul din
  Terminal (nume, avatar, banner, tag-uri, bio) se completează din Setări →
  Identitate și rămâne doar pe calculatorul tău.
- **Egalizatorul**, când rulează singur, pornește o instanță PipeWire cu un
  filter-chain („SparkFrost EQ”) și mută ieșirea pe el; când îl oprești, revine
  ieșirea veche.
- **Wallpaper-ul** nu e desenat de SparkFrost.

## Dezvoltare

- `shaders/`: efectele animate. După ce schimbi un `.frag`, rulează
  `tools/build-shaders.sh` (are nevoie de `qsb` din `qt6-shadertools`). Fișierele
  `.qsb` se publică odată cu sursele.
- `tools/pack-store.py --out <folder>` scrie exact ce ar adăuga un pull request
  în `ryoku-dev/ryostore`: `barstyles/sparkfrost/` cu `manifest.json` (fiecare
  fișier cu mărime și SHA-256) și rândul din `barstyles/registry.json`.
  Metadatele sunt în `tools/store-entry.json`.
- `docs/cercetare-wuwa.md`: cercetarea pe care se sprijină designul (limbajul
  vizual și mișcarea din joc, gheață, sticlă și lumină, performanța în Qt Quick
  și Hyprland).

## Licență

GPL-3.0. Vezi `LICENSE` și `PROVENANCE.txt`. SparkFrost nu e afiliat cu Kuro
Games și nu conține materiale din joc.
