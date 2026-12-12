# Modul joc

Cât joci, SparkFrost se oprește din tot ce nu ți-ar lipsi, ca jocul să aibă
tot procesorul și placa video. Pornește din centrul de control (comutatorul
„Mod joc”), dintr-o scurtătură (`qs -p ~/sparkfrost ipc call sparkfrost game
toggle`) sau singur, cât e deschisă fereastra unui joc. Toate opțiunile sunt în
Setări → Mod joc.

## Ce oprește

| Ce | În repaus | În modul joc |
| --- | --- | --- |
| Animațiile și efectele SparkFrost (praful de stele, inelele care se rotesc, sclipirile, raza de lumină pe plăci) | ceasul ambiental, 30 fps | oprite: bara desenează 0 cadre |
| Unda barei și reacția la muzică (cava) | cât cântă muzica | oprite (un panou deschis o primește în continuare) |
| GIF-urile (profil, panouri, fundal animat) | se mișcă cât se văd | stau pe loc |
| Ceasul | cu secunde, dacă ai ales | doar minutele |
| Procesor, memorie, temperaturi, GPU | la 1–2 s | la 10 s sau deloc (opțiunea „Procesor, temperaturi, GPU”); un panou deschis le citește normal |
| `nvidia-smi` | o buclă la 2 s | o buclă la 10 s |
| Rețeaua | la 30 s | la 2 min |
| Poziția în melodie (MPRIS) | o dată pe secundă | doar cu un panou deschis |
| Culoarea din wallpaper | verificată la un minut | nu se verifică |
| Notificările | toate | doar cele urgente (opțiune) |
| Bara | vizibilă | vizibilă sau ascunsă (opțiune) |
| Hyprland | animații, blur, umbre | oprite (opțiune); la ieșire, configurația ta se reîncarcă și revine exact cum era |

Egalizatorul rămâne pornit: e sunetul, nu decorul. Cele două lanțuri ale lui
costă în jur de 1% dintr-un nucleu (măsurat).

## Când pornește singur

Cât e deschisă fereastra unui joc: un joc Steam sau Proton (clasa ferestrei
`steam_app_<id>`), unul pornit prin Wine sau gamescope, ori unul din lista de
jocuri cunoscute. Contează fereastra deschisă, nu doar cea din față, ca un
alt-tab să nu schimbe aspectul desktopului înainte și înapoi. Dacă îl oprești
în timpul jocului, rămâne oprit până închizi jocul; dacă îl pornești din nou,
revine la automat și se oprește odată cu jocul. Următorul joc îl pornește din
nou.

În Ryoku, comutatorul „Mod joc” e al Ryoku, iar de animațiile, blur-ul și
umbrele Hyprland se ocupă modul joc al Ryoku. Cu opțiunea „Animațiile, blur-ul
și umbrele Hyprland” pornită, SparkFrost pornește modul joc al Ryoku cât ține
jocul și îl oprește la final, doar dacă el l-a pornit.

## În repaus, în afara modului joc

Ornamentele care nu se opresc niciodată (inelul și semiluna butonului-stea,
inelul spațiului de lucru din față, praful de stele) se mișcă acum pe un
singur ceas comun, la cadrele ambientului din Setări → Animații (30 fps
implicit). Înainte, fiecare se rotea la fiecare cadru al ecranului, adică de
240 de ori pe secundă pe un monitor de 240 Hz. Un inel care face o tură în 9 s
se mută cu mai puțin de un pixel pe cadru la 30 fps, deci arată la fel.

## Ce am măsurat

Într-un mediu de test (Qt 6.9 cu software rendering, fără vsync, deci cadrele
nu sunt limitate de ecran), bara singură, 5 s:

| | Fără muzică | Cu muzică |
| --- | --- | --- |
| Înainte, în repaus | 120–133 cadre/s | 125–137 cadre/s |
| Acum, în repaus | ~47 cadre/s (30 de la ceasul comun, restul sclipiri scurte și citiri) | ~137 cadre/s (bara reacționează la muzică) |
| Acum, în modul joc | **0 cadre/s** | **0 cadre/s** |

## Cum măsori pe calculatorul tău

```sh
tools/game-verify.sh
```

Scriptul măsoară 20 s cu modul joc oprit, 20 s pornit și 20 s oprit din nou:
procesorul folosit de SparkFrost și de Hyprland (în procente dintr-un nucleu)
și placa video (încărcare, frecvență, consum, prin `nvidia-smi`). Comută modul
joc doar prin IPC și scrie raportul în `~/sparkfrost-game-check/report.txt`.
Lasă desktopul în pace cât măsoară; poate cânta muzică, e cazul în care modul
joc ajută cel mai mult.
