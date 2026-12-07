# SparkFrost

Un shell pentru Hyprland în stil cristal de gheață, scris în Quickshell: sticlă cu frost, cifre
de sistem în bară și unda-semnătură (stele cu patru colțuri pe o linie fină),
care reacționează la muzică în spațiile dintre insulele barei.


## Ce conține

| Zonă | Ce face |
| --- | --- |
| **Bară** | Spații de lucru, fereastra activă, ceas + dată + vreme, CPU, temperatură, RAM, GPU, trafic, redare, volum, rețea, notificări. Insule ca plăci de cristal de gheață pe o linie de rezonanță, workspace-uri ca o constelație. Între insule trăiește mereu ceva, care urmează muzica reală (cava), în 8 moduri: praf de stele, undă-semnătură, constelație, inele, raze de lumină, cristale, spectru sau oprit. Stil „Insule” sau „Bandă”. |
| **Centru de control** | Utilizator și uptime, redare cu unda drept bară de progres, Wi-Fi, Bluetooth, Nu deranja, Lumină caldă, Mod joc, Microfon, volum, luminozitate (dacă există), notificări, cifre de sistem. Oprire, repornire și deconectare cu confirmare în doi pași. |
| **Redare** | Copertă, titlu, unda mare (click = salt în piesă) și **egalizator cu 10 benzi** prin PipeWire, cu 8 preseturi. |
| **Rețea** | Tip, interfață, IP, viteza legăturii, trafic, **test de viteză** (Cloudflare), **server DNS** (DHCP, Cloudflare, Google, Quad9 sau altul). |
| **Temperaturi** | Încărcarea procesorului; CPU, GPU și NVMe, fiecare față de limita lui, cu avertisment (icon + cuvânt) când se încinge; alegi senzorul din bară. |
| **Stocare** | Memorie și swap; fiecare disc cu model, tip, sistem de fișiere, puncte de montare, folosit / liber / total. |
| **Placă video** | Încărcare, temperatură, VRAM, frecvență, consum, ventilator, P-state, driver, buton pentru btop. |
| **Calendar și vreme** | Luna curentă, ora mare, vremea (Open-Meteo, fără cheie) și graficul pe următoarele ore. |
| **Notificări** | Popup-uri (5 s, cele urgente rămân), acțiuni, istoric în centrul de control. |
| **Setări** | Aspect (transparență, blur, frost, rază prin sticlă, font, accent, inclusiv din wallpaper), bară, sunet, limbă (**română, English, 日本語**), animații, vreme, sistem (preseturi). Totul se aplică imediat. |

Animațiile urmează meniurile jocului: fundalul se întunecă și se blurează, o stea
înflorește, apoi rândurile urcă unul după altul; marcajul alunecă pe navigație.
Viteza lor se reglează, iar animațiile se pot opri complet.

## În Ryoku (Bar Studio)

SparkFrost se instalează ca stil de bară prin RyoStore, cu chitanța lui, așa că
apare în Ryoku Settings → Bar Studio lângă celelalte bare:

```fish
cd ~/ii-p3drovfx/sparkfrost
./tools/ryoku-install.sh          # instalează sau actualizează după o modificare
./tools/ryoku-install.sh --use    # și trece bara pe SparkFrost
```

Scriptul construiește un mic registru RyoStore local în
`~/.cache/sparkfrost/ryostore` și rulează
`RYOSTORE_BASE=file://… ryostore install barstyles sparkfrost`. Nu atinge alte
fișiere Ryoku. Înapoi la bara ta: alege-o în Bar Studio sau rulează
`ryoku-shell barstyle qsbar`. Dezinstalare: `ryostore remove barstyles sparkfrost`.

## Test rapid, fără Ryoku

```fish
cd ~/ii-p3drovfx
git pull
cd sparkfrost
chmod +x run.sh tools/sysinfo.sh
./run.sh --check      # ce lipsește
./run.sh              # pornește lângă shell-ul actual
./run.sh --solo       # sau: oprește întâi bara actuală
```

Ce trebuie instalat pe Arch, dacă lipsește:

```fish
sudo pacman -S --needed quickshell cava lm_sensors networkmanager curl ttf-ibm-plex btop
```

Opțional: `matugen` (accent din wallpaper), `hyprsunset` (lumină caldă).
Pentru temperaturi, rulează o dată `sudo sensors-detect`.

### Scurtături (Hyprland cu config Lua)

```lua
local sparkfrost = "qs -p ~/ii-p3drovfx/sparkfrost ipc call sparkfrost"
hl.bind("SUPER + N", hl.dsp.exec_cmd(sparkfrost .. " toggle cc"), { description = "SparkFrost: centru de control" })
hl.bind("SUPER + M", hl.dsp.exec_cmd(sparkfrost .. " toggle media"), { description = "SparkFrost: redare" })
hl.bind("SUPER + I", hl.dsp.exec_cmd(sparkfrost .. " settings"), { description = "SparkFrost: setări" })
```

Panouri disponibile pentru `toggle`: `cc`, `media`, `network`, `thermals`,
`storage`, `gpu`, `calendar`.

## Bine de știut

- **Blur-ul îl face Hyprland.** La pornire, SparkFrost adaugă o regulă de layer
  pentru `sparkfrost-*` (blur, `ignore_alpha 0.05`). Slider-ul de blur din setări
  schimbă blur-ul global al Hyprland până la următorul `hyprctl reload`; se
  poate opri din Setări → Aspect.
- **Notificările:** dacă alt program le primește deja (shell-ul actual, mako,
  dunst), oprește „Primește notificările” din Setări → Sistem.
- **Egalizatorul** pornește o instanță PipeWire cu un filter-chain („SparkFrost EQ”)
  și mută ieșirea pe el; când îl oprești, revine ieșirea veche.
- **Setările** sunt în `~/.config/sparkfrost/settings.json` și pot fi editate și de
  mână; shell-ul le reîncarcă singur.
- **Wallpaper-ul** nu e desenat de SparkFrost. Dacă shell-ul tău actual îl desenează
  și îl oprești cu `--solo`, fundalul rămâne negru: pornește un program de
  wallpaper (swww, hyprpaper) sau pornește înapoi shell-ul vechi.

## Pentru magazinul Ryoku

Efectele animate (praful de stele, unda, plăcile de gheață) sunt shadere în
`shaders/`. După ce schimbi un `.frag`, rulează `tools/build-shaders.sh` (are
nevoie de `qsb` din `qt6-shadertools`); fișierele `.qsb` rezultate se
publică odată cu sursele.

`tools/pack-store.py --out <folder>` scrie exact ce ar adăuga un pull request în
`ryoku-dev/ryostore`: `barstyles/sparkfrost/` cu `manifest.json` (fiecare fișier
cu mărime și SHA-256) și rândul din `barstyles/registry.json`. Metadatele sunt în
`tools/store-entry.json`.
