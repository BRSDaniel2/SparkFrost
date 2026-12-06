# Hibiki (響)

Un shell liniștit pentru Hyprland, scris în Quickshell: sticlă cu frost, cifre
de sistem în bară și unda-semnătură (stele cu patru colțuri pe o linie fină),
care reacționează la muzică în spațiile dintre insulele barei.

> Nume de lucru. „Hibiki” înseamnă „ecou, rezonanță”. Se poate schimba ușor:
> e folosit doar în `shell.qml`, în spațiile de nume ale ferestrelor (`hibiki-*`)
> și în calea setărilor.

## Ce conține

| Zonă | Ce face |
| --- | --- |
| **Bară** | Spații de lucru, fereastra activă, ceas + dată + vreme, CPU, temperatură, RAM, GPU, trafic, redare, volum, rețea, notificări. Insule distanțate uniform; între ele rulează unda sau praful de stele, pe muzica reală (cava). Stil „Insule” sau „Bandă”. |
| **Centru de control** | Utilizator și uptime, redare cu unda drept bară de progres, Wi-Fi, Bluetooth, Nu deranja, Lumină caldă, Mod joc, Microfon, volum, luminozitate (dacă există), notificări, cifre de sistem. Oprire, repornire și deconectare cu confirmare în doi pași. |
| **Redare** | Copertă, titlu, unda mare (click = salt în piesă) și **egalizator cu 10 benzi** prin PipeWire, cu 8 preseturi. |
| **Rețea** | Tip, interfață, IP, viteza legăturii, trafic, **test de viteză** (Cloudflare), **server DNS** (DHCP, Cloudflare, Google, Quad9 sau altul). |
| **Temperaturi** | Încărcarea procesorului; CPU, GPU și NVMe, fiecare față de limita lui, cu avertisment (icon + cuvânt) când se încinge; alegi senzorul din bară. |
| **Stocare** | Memorie și swap; fiecare disc cu model, tip, sistem de fișiere, puncte de montare, folosit / liber / total. |
| **Placă video** | Încărcare, temperatură, VRAM, frecvență, consum, ventilator, P-state, driver, buton pentru btop. |
| **Calendar și vreme** | Luna curentă, ora mare, vremea (Open-Meteo, fără cheie) și graficul pe următoarele ore. |
| **Notificări** | Popup-uri (5 s, cele urgente rămân), acțiuni, istoric în centrul de control. |
| **Setări** | Aspect (transparență, blur, frost, accent, inclusiv din wallpaper), bară, sunet, limbă (**română, English, 日本語**), animații, vreme, sistem (preseturi). Totul se aplică imediat. |

Animațiile urmează meniurile jocului: fundalul se întunecă și se blurează, o stea
înflorește, apoi rândurile urcă unul după altul; marcajul alunecă pe navigație.
Viteza lor se reglează, iar animațiile se pot opri complet.

## Test rapid

```fish
cd ~/ii-p3drovfx
git pull
cd hibiki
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
local hibiki = "qs -p ~/ii-p3drovfx/hibiki ipc call hibiki"
hl.bind("SUPER + N", hl.dsp.exec_cmd(hibiki .. " toggle cc"), { description = "Hibiki: centru de control" })
hl.bind("SUPER + M", hl.dsp.exec_cmd(hibiki .. " toggle media"), { description = "Hibiki: redare" })
hl.bind("SUPER + I", hl.dsp.exec_cmd(hibiki .. " settings"), { description = "Hibiki: setări" })
```

Panouri disponibile pentru `toggle`: `cc`, `media`, `network`, `thermals`,
`storage`, `gpu`, `calendar`.

## Bine de știut

- **Blur-ul îl face Hyprland.** La pornire, Hibiki adaugă o regulă de layer
  pentru `hibiki-*` (blur, `ignore_alpha 0.05`). Slider-ul de blur din setări
  schimbă blur-ul global al Hyprland până la următorul `hyprctl reload`; se
  poate opri din Setări → Aspect.
- **Notificările:** dacă alt program le primește deja (shell-ul actual, mako,
  dunst), oprește „Primește notificările” din Setări → Sistem.
- **Egalizatorul** pornește o instanță PipeWire cu un filter-chain („Hibiki EQ”)
  și mută ieșirea pe el; când îl oprești, revine ieșirea veche.
- **Setările** sunt în `~/.config/hibiki/settings.json` și pot fi editate și de
  mână; shell-ul le reîncarcă singur.
- **Wallpaper-ul** nu e desenat de Hibiki. Dacă shell-ul tău actual îl desenează
  și îl oprești cu `--solo`, fundalul rămâne negru: pornește un program de
  wallpaper (swww, hyprpaper) sau pornește înapoi shell-ul vechi.

## Pentru magazinul Ryoku

Rulează `./tools/sysinfo.sh` și trimite rezultatul. Scriptul arată doar versiuni
și căi, fără date personale. Din el văd cum pornește Ryoku shell-ul și cum arată
pachetele din magazin.
