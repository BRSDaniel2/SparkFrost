# De făcut și ce s-a făcut

Lista de lucru și jurnalul versiunilor. O bifă înseamnă și verificat pe un
calculator real, nu doar în simulator.


## Prezentarea pentru GitHub (nepublicată)

- README-ul englez are poze noi din banc, cu date inventate: blocarea, peisajul, cele patru bare, lansatorul, ferestrele, oprirea, sunetul, versurile, culorile, ediția Ryoku. Deschiderea se mișcă (`docs/images/hero.webp`).
- În tabelul „Your data stays with you” lipseau versurile (LRCLIB, oprite din start): adăugate.
- Filmul: `docs/SparkFrost.mp4` (720p, sub 10 MB, două minute, filmat pe un calculator real cu date inventate), deschis cu un click pe animația din README. GitHub nu îl redă chiar în pagină decât tras cu mausul în editor, pe github.com; de făcut la publicare.
- `README.ro.md` e acum perechea celui englez; tabelul lung a trecut în `docs/functii.md`.
- „Color” scris „Colour” peste tot în engleză.

## 0.45.4: o singură bară după o cădere

- Până la Quickshell 0.3.1, după o cădere, verificarea de sănătate a barei pornea câte o bară în plus la fiecare 10 secunde: Quickshell repornit lasă în variabile un semn care face din orice `qs` un shell nou. Tot ce pornește SparkFrost pleacă acum fără semnul acela. Găsit pe un NixOS întreg (Quickshell 0.3.0).

## 0.45.2 și 0.45.3: instalarea în Ryoku

- 0.45.1 nu se instala în Ryoku: împachetarea refuza un cuvânt legat de Hyprland. Reparat, iar `tools/lint.sh` face de acum și împachetarea.
- Ghidul are și descărcarea fără `git`: Ryoku pe NixOS vine fără el. Verificarea magazinului îl cere, așa că instalatorul îl împrumută de la Nix, doar cât rulează (0.45.3).

## 0.45.1: pozele ferestrelor doar unde există

- Pagina cu ferestre cerea poze și pe niri, care nu le oferă: umplea jurnalul degeaba. Acum le cere doar pe Hyprland, iar setarea spune asta.

## 0.45.0: orice placă video, Void și Ryoku pe NixOS

- Placa video: pe lângă NVIDIA și AMD se citește și Intel. Pe laptopurile cu două plăci, NVIDIA care doarme nu mai e trezită de panou; scrie „adormită”. Ce nu se știe (temperatură, memorie) nu se mai arată ca zero. Încercat cu nouă calculatoare simulate, nu cu plăci AMD sau Intel adevărate.
- Void: linia de pachete în README și în `--check`. Încercat singur (Sway) și în Ryoku din depozitul oficial, în niri: instalare, bara, setările, egalizatorul, lansatorul, ferestrele, oprirea, scoaterea.
- Ryoku pe NixOS, cu pachetele oficiale (Quickshell 0.3.0): aceleași lucruri merg.
- Reparat: pagina cu ferestre închidea shell-ul când niri rula într-o fereastră. Acolo se văd acum iconițele în locul pozelor.
- Void și NixOS întregi, din imaginile oficiale Ryoku, în mașini virtuale (0.45.4): instalare de pe pagina publică, toate panourile, sunetul prin egalizator, blocarea (parolă greșită și bună), revenirea după o cădere, repornirea și oprirea din meniu, scoaterea. Totul merge.
- Neîncercat: Void și NixOS pe calculatoare reale; Sleep; plăci AMD și Intel adevărate.

## 0.44.1: rama gravată pe NVIDIA

- Rama gravată a pozei din egalizator nu se desena pe NVIDIA: `clamp()` pe numere întregi nu există în GLSL-ul vechi. Eroarea se scria la fiecare cadru în jurnal. Toate umbrele au fost trecute prin verificarea strictă, iar `tools/lint.sh` prinde de acum greșeala.

## 0.44.0: soarele gravat

- Undă nouă, „Soare gravat”: creste tăiate în linii, cu soarele roșu care urcă la bas. Se alege pentru bară (Setări → Bară → felul undelor) și pentru egalizator.
- În ediția Ryoku, unda din egalizator și cea din cardul de redare nu mai sunt de gheață când bara e pe gheață: arată soarele gravat.
- Setări → Sunet → „Marginile pozei din egalizator”: poza poate purta orice undă, separat de bară.

## După 0.43.3: NixOS

- Încercat pe un NixOS 26.11 pornit într-un container, cu Sway fără placă video: instalare ca serviciu și cu `--autostart`, bara, setările, lansatorul (deschide programe), egalizatorul, notificările, blocarea (parolă greșită și bună), revenirea după o cădere, scoaterea.
- Reparat: la oprire rămânea un `nmcli monitor`; `--solo` nu oprea Quickshell pe NixOS; `--check` spune acum că Quickshell de acolo nu deschide poze WebP, iar README-ul are rețeta.
- Neîncercat: NixOS pe un calculator real.

## 0.43.3: instalarea în Ryoku 2.1.1

- Ryoku 2.1.1 refuza pachetul: `GenericWm.qml` cere modulul `Quickshell.WindowManager`, care nu e într-un Ryoku nou. Fișierul e doar pentru SparkFrost instalat singur (COSMIC, labwc și altele), așa că nu mai intră în pachet.

## 0.43.2: etichete

- Egalizator: rândul corecției ieșirii spune ce este, nu „Output: None”.
- Setări: rândul marginilor pozei din egalizator are din nou eticheta „Jocuri”.

## 0.43.1: instalarea pe alte sisteme

- Încercat de la zero, cu un utilizator nou, în Sway fără placă video: Arch (Quickshell 0.3.2, cu systemd), Fedora 45 (0.2.1), Debian sid (0.3.2), openSUSE Tumbleweed (`noctalia-qs`). Instalare, pornire la sesiune nouă, `--replace` cu waybar și mako, revenire după o cădere, folder cu spațiu și „%”, scoatere fără urme.
- Reparat: curba proprie a egalizatorului se pierdea la repornire cu Quickshell 0.2.1 și `noctalia-qs` (o `list<real>` se scrie `null`); openSUSE era refuzat după numărul versiunii; fără font japonez apăreau pătrate goale; fără Noto Sans Mono dispăreau „/” și „·”; pătrat mov la notificările cu o iconiță lipsă.
- `run.sh --check` dă toate pachetele într-o linie pentru Arch, Fedora, Debian și openSUSE și spune când lipsește `pipewire-pulse`.
- `install.sh` spune „a pornit” doar după ce shell-ul răspunde; altfel arată cum afli de ce și iese cu 1.
- Neîncercat: autentificare grafică reală și placă video pe Fedora, Debian și openSUSE.

## 0.43.0: peisajul

- `common/Daylight.js`: soarele ca în almanah (1–2 minute; iarna și vara polară corecte; un oraș din alt fus are lungimea zilei lui), luna în faza ei (sub o oră), zilele speciale (`feast`). Totul se calculează local.
- Luna de pe bară are faza de azi, luminează apa după cât e de plină și stă invers la sud de ecuator; „Mereu seceră” o lasă ca înainte.
- Fulgerul luminează crestele dinspre el, cerul și valurile, are o ramură, iar între trăsnete fulgeră departe.
- Ceață pe apă de la 1,3 ore înainte până la 2,6 ore după răsărit, după umiditate și vânt.
- Artificii (31 dec. seara, 1 ian.; mai dese 20 de minute după miezul nopții), luminițe și stea pe munte (20 dec.–1 ian.), inimi, felinare, lilieci și dovleac, ziua ta (`skyBirthday`, doar local).
- În gaming mode toate astea se opresc. Calendarul arată răsăritul, apusul și luna.
- Imagini de probă: `Sky2.qml` în ham, cu `--date=` și `--t0=`.

## 0.42.0: versuri

- `services/Lyrics.qml` + `lyrics.py` (lrclib.net: doar titlul și artistul) + `Lyrics.js` (curăță titlurile, găsește rândul). Oprit din start; browserul are comutator separat. Nimic cu titlurile ascunse, în gaming mode sau dacă nu le arată nimic pe ecran.
- Un `.lrc` lângă fișierul melodiei sau în `~/.config/sparkfrost/lyrics/` („Artist - Titlu.lrc”) are întâietate. Cele găsite stau în `~/.cache/sparkfrost/lyrics` (300, nume fără titlu) și se șterg la oprire.
- Sincronizate doar dacă durata diferă cu cel mult 4 s; altfel text simplu. Între două rânduri nu rulează nimic: un singur cronometru până la următorul.
- `panels/LyricsView.qml` în panoul de sunet; `desktop/LyricsLine.qml`: un rând pe desktop sau peste ferestre.

## 0.41.0: ghidul de la prima pornire

- `guide/`: șapte pagini (limbă, ediție, culori, bară, mișcare și mărime, zilnic, unde e totul) pe o placă, cu bara vizibilă deasupra. Cardurile sunt cele din setări.
- Apare singur o dată, doar când nu exista `settings.json` (`Settings.o.guide`: "wait" → "done"); cine actualizează nu îl vede. Din nou: Setări → Sistem, lansator, `ipc call sparkfrost guide`.
- Nu apare peste un joc sau după o cădere.

## 0.40.0: meniul de oprire

- `power/`: blocare, adormire, deconectare, repornire, oprire ca peceți (`shaders/powerseal.frag`) peste un desktop care îngheață sau se umple de cerneală (`powerveil.frag`). Ce închide sesiunea întreabă încă o dată, apoi se închide noaptea și abia după se execută.
- În Ryoku e un „power menu” (`[[provides.powerMenu]]`, `ryoku-shell power`); singur: `ipc call sparkfrost power`. Butonul din centrul de control și lansatorul îl deschid.
- În gaming mode sau fără efecte: butoane simple.
- 0.40.1: `exp()` de un număr mare dă infinit, iar pe placa reală asta se vede negru. 0.40.3: un contur a cărui grosime se schimbă în cadrul în care e făcut nu se mai desenează; o iconiță care își schimbă mărimea o face prin `scale`, nu prin `size`.

## 0.39.0: instalare și scoatere curate, copia setărilor

- În Ryoku, „Use” ia toate părțile (bara, lansatorul, blocarea, ferestrele), iar SUPER+. deschide setările noastre (`settingsWindow`, `settings/Main.qml`). La alt desktop, Ryoku își pune părțile la loc.
- La plecare (`ShellState.leaving`, `Host.dropped`): egalizatorul dă ieșirea înapoi și se oprește, iar modul de joc pornit de noi se stinge. La o simplă actualizare rămân.
- Ryoku își termină procesul (SIGTERM) la „Use” pe alt desktop, deci shell-ul nu apucă să-și ia rămas bun: `services/eq-guard.sh` așteaptă în afara lui și pune ieșirea la loc.
- `install.sh`: un singur script pentru orice sistem; își notează ce a făcut, iar `--remove` desface exact atât. `tools/ryoku-install.sh` ține minte ce purta omul înainte.
- Copii ale setărilor (`services/Backups.qml`, `backup.sh`): a zilei, a ta și una înainte de orice schimbare mare; fișier pentru tine sau de dat altora. Comenzile dintr-un fișier străin se iau numai după ce le citești.
- „Resetează tot” nu avea efect până la repornire: un fișier fără o setare o lasă cum era. Acum valorile implicite sunt ținute minte (`Settings.put`).

## 0.38.1: căderea după SUPER+Tab

- Un `ShaderEffectSource` pus ca valoare a unei proprietăți trăiește mai mult decât fereastra lui, iar la ștergere Qt citește fereastra dispărută (`QQuickItemPrivate::dirty`). Acum e copil al efectului; `tools/lint.sh` refuză forma veche. Același tipar era la notificări.

## 0.38.0: toate ferestrele deodată

- `windows/`: ferestrele pe spații de lucru, cu imaginea lor (o poză fiecare; doar cea aleasă se mișcă), așezate de `lay.js` la cea mai mare înălțime care încape. Pagina și plăcile curg ca gheața sau cerneala (`shaders/fall.frag`).
- În Ryoku e un design de „overview” (`[[provides.overview]]`), deci SUPER+Tab o deschide după ce e aleasă. Singur: `ipc call sparkfrost windows`.
- Fiecare compositor dă ferestrele prin `openWindows()`; Sway, KDE și restul nu spun spațiul de lucru, deci acolo stau într-un singur grup.

## 0.37.0: notificările și alarmele

- Notificări proprii (`notifications/PopupCard.qml`, `shaders/notify.frag`): gheața crește și se sparge; la Ryoku, pensulă și tăietură. În Ryoku țin locul celor ale lui (`owns = ["notifications"]`), cât timp SparkFrost e bara; istoricul, sunetul și Nu deranja rămân ale Ryoku.
- Alarme și cronometre din lansator sau Setări → Sistem (`services/Alarms.qml`, `AlarmWords.js`), sonerii făcute de noi (`tools/make-sounds.py`) sau orice fișier; numărătoarea în jurul ceasului.
- În gaming mode: fără efecte; numărătoarea nu se desenează; alarma tot sună.

Lista aleasă de om e terminată.

## 0.36.1: mai ușor când PC-ul e ocupat

- Procesor sau placă video peste 90% (9 s) ori laptop pe baterie: efectele la 30 de cadre; revin singure sub 70% (`services/Load.qml`, `easeOff`).
- Măsurat pe PC (un ecran, 60 fps, muzică, toate efectele): 12% dintr-un nucleu; la 30 fps 5,7%; fără animații 1,3%. Niciun efect nu iese în evidență.

## 0.36.0: nimic nu mai lucrează pe ascuns

- După o instalare nouă sau altă bară, versiunea scoasă de pe ecran rămânea cu serviciile pornite (nvidia-smi, nmcli, pw-cli, măsurarea sunetului) și putea scrie setările peste cele noi. Acum se oprește singură după 3 s (`ShellState.retired`); filtrul egalizatorului nu se atinge.

## 0.35.0: pipeta

- Din wallpaper: totul automat; ce nu convine se ia cu pipeta din poza wallpaperului (`settings/WallDropper.qml`), din culorile găsite în ea sau de pe ecran (hyprpicker).
- Alegerile se țin minte pe wallpaper (`wallPicks`); un wallpaper nou începe automat.
- Reparat: o culoare principală prea închisă se deschide până se vede.

## 0.34.0: culorile tale și culorile wallpaperului

- Aspect → 03 Culoare: ale temei, ale mele (principală, metal, panouri; separat pentru gheață și Ryoku) sau din wallpaper, automat.
- Efectele cu nuanțe fixe (gheața, aurora, valurile, soarele, katana) se întorc ca un întreg spre culoarea aleasă: `shaders/shift.glsl`, `common/Palette.js`, `Theme.dress`.
- Temele schimbă formele și lasă legătura cu wallpaperul.

## 0.33.1: deblocarea nu mai așteaptă

- Efectele se pregătesc la începutul blocării, nevăzute (`Welcome.qml`, starea „warm”), nu la prima tastă.
- Desktopul se vede mai repede: 1,55 s la Ryoku (era 2,3), 0,7 s la gheață (era 0,9).

## 0.33.0: ecranul de blocare, a doua mână

- Gheața: cristale adevărate (raze urmărite prin ele, `shaders/lockice.frag`), pictate o singură dată; aurora (`lockaurora.frag`) la rezoluție mică; nimic oglindit.
- Ryoku: maluri diferite, pagodă, barcă cu felinar, cocori (`lockryoku.frag`).
- Katana și teaca pictate o dată (`katana.frag`); scoasă din teacă, patru tăieturi cu urmă de mișcare (`lockslash.frag`).
- Numele: `nameice.frag` și `nameink.frag`, cu textul ca imagine.
- Fundalul merge la 60 de cadre, nu la 20–30.

## 0.32.0: ecranul de blocare plin și intrarea

- Fundaluri noi (`lock/LockSky.qml`, `shaders/lockspark.frag`, `shaders/lockryoku.frag`), rame și date în kanji (`lock/LockDress.qml`).
- După parolă, blocarea pleacă imediat; copia ei din shell (`desktop/Welcome.qml`, `WelcomeStage.qml`) se sparge sau e tăiată de katană. Semnalul: `~/.local/state/sparkfrost/lock.json` (stare, pid, oră; nimic despre parolă).
- Numele la intrare: `desktop/NameLogo.qml`. Setări → Sistem → Intimitate: `lockBreak`, `lockName`.
- De încercat de om: deblocarea adevărată prin Ryoku.

## 0.27.0: pe orice compozitor și distribuție

- Rulat adevărat, nu simulat: Sway, niri, labwc, Wayfire, KWin și COSMIC pe
  Arch; Sway pe Debian sid și Fedora 45. KWin fără poze (cade singur la captură
  când nu are placă video), dar cu desktopurile virtuale verificate prin
  `ipc call sparkfrost report`.
- Hyprland: regulile pentru blur verificate cu `--verify-config` pe 0.52, 0.54
  și 0.57 (trei scrieri diferite; shell-ul o găsește singur pe cea bună).
- De văzut pe un calculator adevărat: KDE cu Plasma, două monitoare pe COSMIC.

## Ce a mai rămas (lista la zi)

Pe un calculator real (nu se pot verifica din simulator):
1. Instalarea versiunii noi (`tools/ryoku-install.sh`) și `tools/stability-check.sh`.
2. Citirea rapoartelor de cădere de după 13 decembrie. De aici se vede dacă
   mai există o cauză pe care nu o știm.
3. Consumul real pe procesor și pe placa video, cu muzică și în joc
   (`tools/game-verify.sh`).
4. Rama, bannerul, etichetele, undele și egalizatorul, văzute pe viu; culorile
   din wallpaper; rețeaua; recunoașterea jocurilor.
5. O probă reală pe niri, Sway sau KDE (până acum doar în simulator).

În cod:
6. Ce iese din verificările de mai sus.
7. Îmbinarea PR-ului #1 și intrarea în magazinul Ryoku, la lansare.

După ce shell-ul e gata: **bara specială de aplicații** (dock).

## 23 decembrie: ediția Ryoku (0.10.0)

Făcut:
- Setări → Aspect → Ediția: „Ediția Ryoku” schimbă tot aspectul; „SparkFrost”
  pune la loc exact ce era (`common/Editions.qml`).
- Bara „Gravură”, butonul 力, rama „Gravură”, eticheta și tonurile „Soare” și
  „Os”, efectul de banner „Gravură vie”. Fiecare se poate alege și separat.

De verificat pe viu: cum arată liniile fine și consumul.

### 0.31.0: ecran de blocare

- **În Ryoku** e o piesă aparte: Ryoku Settings → Lock screen → SparkFrost. Ryoku
  ține ecranul blocat și verifică parola; al nostru desenează (`lock/Main.qml`).
  Dacă nu se încarcă, Ryoku revine singur la ecranul lui.
- **Fără Ryoku**: `lock.qml`, program separat de shell (Setări → Sistem →
  Intimitate, oprit la început). Nu blochează dacă parola nu poate fi verificată.
- De verificat: o blocare și o deblocare adevărată, două ecrane, `lock.qml` pe un
  sistem fără Ryoku.

### 0.30.1: setările editate de mână

- După ce shell-ul își scria singur `settings.json`, o editare făcută pe loc în
  fișier nu mai era văzută. Fișierul e urmărit din nou după fiecare scriere.
- Văzut pe PC: modul streaming în centrul de control, la rețea și pe bară.

### 0.30.0: teme salvate, jurnal de joc, lucruri copiate

- **Teme** (Setări → Aspect): șase gata făcute și ale tale, fiecare cu schița ei.
  O temă ține doar aspectul: `common/ThemeLook.js` spune ce setări poate purta și
  între ce limite, așa că un fișier de la altcineva nu poate schimba altceva.
  „Cum era” desface ultima temă pusă.
- **Jurnal de joc** (Setări → Mod joc): cât timp a fost jocul în față, în
  `~/.local/state/sparkfrost/played.json`; orele apar și în lansator.
- **Lucruri copiate** (Setări → Lansator, oprit la început): ultimele 40 de texte
  și 6 imagini, numai în memorie. Cere `wl-clipboard`. Probat pe sway fără ecran.
- De verificat pe viu: numărătoarea la un joc adevărat, o copiere din KeePassXC
  sau Bitwarden, fișierul de temă dus și adus înapoi.

### 0.29.0: mod streaming, indicator de volum, baterie, mărimea interfeței

- **Mod streaming** (ochiul din centrul de control, Setări → Sistem → Intimitate,
  `ipc call sparkfrost streaming on`): ascunde în shell IP-ul, rețeaua, DNS-ul,
  VPN-ul, contul, numele calculatorului, orașul, folderele, titlurile, muzica și
  notificările. Poate porni singur când ecranul se partajează prin portal.
- **Indicator de volum**, microfon și luminozitate; în Ryoku e oprit până îl pornești.
- **Baterie** pe bară și panoul ei, numai unde există una.
- **Mărimea interfeței** 80–150%, **contrast mai mare**, **panouri pline**.
- De verificat pe viu: detectarea partajării, tastele de luminozitate, bateria pe
  un laptop, marginile estompării la altă mărime, dublarea cu indicatorul Ryoku.

### 0.28.1: se poate ascunde și ce asculți

- Setări → Sunet → „Ascunde ce asculți”, oprită la început. Titlul, artistul, situl și coperta dispar din panoul de sunet, centrul de control și bară; rămâne numele programului. Jocurile își păstrează numele și coperta.

### 0.28.0: titlurile ferestrelor se pot ascunde

- Setări → Lansator → „Ascunde titlurile ferestrelor”, oprită la început. Ferestrele deschise apar cu numele programului (numerotate când sunt mai multe) și nu se mai găsesc după titlu.

### 0.27.5: proba pe Hyprland simplu

- Rulat pe un calculator real, într-o sesiune Hyprland separată, cu setări goale: bara, panourile, spațiile de lucru, al doilea ecran pus și scos, modul de joc, `hyprctl reload`, deschideri rapide, repornire după oprire forțată. Nicio cădere.
- Reparat: lansatorul rămânea peste panouri și setări, iar `close` nu îl închidea; `run.sh` pornea din nou după delogare; raportul spunea că lipsește lumina caldă; un avertisment de la sclipirea plăcilor.
- `ryostore test --check`: siguranța trece; motivele de acces, versiunea Ryoku și README-ul scurt sunt completate. Adresa publică se pune la lansare.
- Nu s-a probat: pornirea direct din ecranul de login, fără Ryoku.

### 0.27.4: prezentarea, pregătită în privat

- README în engleză, cu poze, tabelul compozitoarelor testate și ce cere shell-ul de pe internet. Cel în română e în `README.ro.md`.
- Cinci poze pentru magazin, imaginea principală și planșa cu cele patru bare. Toate cu date, coperte și fundaluri inventate.
- Descrierea are sub 600 de caractere; motivele de acces și pozele intră singure în pachet.
- Istoricul git verificat: fără e-mail, parole sau chei.
- Rămas, doar când se decide lansarea: videoclipul, repo-ul public, trimiterea la magazin.

### 0.26.0

- Din scenele Wallpaper Engine se ia imaginea (sau videoul) din `scene.pkg`, nu coperta cu scris a autorului (`settings/scenepic.py`). Alegere „Imaginea / Coperta”. Figurile tăiate în bucăți pentru animație rămân la copertă.

### 0.25.3

- Sclipirile gheții și stelele mari ale cerului nu mai apar lângă text.

### 0.25.2

- Numerele spațiilor de lucru: mai luminoase, puțin mai mari, mai sus, cu contur închis.

### 0.25.1

- Gheața de sub cifre ia culoarea temei; albastrul rămâne doar un reflex în țurțuri și cristale.

### 0.25.0

- Peisajul, vremea și gheața fac o singură compoziție pe toată bara (`barJoin`), în toate cele patru stiluri și în ediția Ryoku.
- Gheața redesenată: țurțuri cu volum și picături, cristale cu fețe, plăci crăpate, streașină. Pornită sau oprită, întreagă ori pe părți (`barIce`, `barIceSheet`, `barIcicles`, `barCrystals`).

### 0.24.1

- Gheața de pe margini mai stinsă în spatele textului; deschiderea nu se mai repetă de două ori la rând nici după ce Ryoku descarcă lansatorul.

### 0.24.0: alegere imediată, cinci deschideri, calculator, gheață pe margini

- Lansator: alegerea cu un mouse rapid mergea doar la salturi de 2 px pe raport; acum se socotește de unde a stat. Panoul din dreapta nu se mai golește la fiecare alegere, iar rama ajunge în 120 ms.
- Cinci deschideri (șuvoi, perdea, din margini, pensulă, picături), alta de fiecare dată sau una aleasă.
- Calculator: „=” sau apasă pe tasta din josul ferestrei; taste pe ecran, √ π ^ %, ultimele opt rezultate, Tab continuă cu rezultatul.
- Bara, stilurile de gheață: țurțuri, brumă, cristale și zăpadă pe ambele capete (Settings → Bar → „Gheața de pe margini”).

### 0.23.2: steaua de gheață din lansator

- În stilul de gheață, perechea soarelui: o stea mare care răsare din trei rânduri de nori în mișcare, cu inel de brumă și două stele mici pe el.

### 0.23.1: soarele din lansator

- La mijlocul panoului, răsare peste o mare gravată la fiecare alegere; raze, dungi și unde în mișcare, după sunet.

### 0.23.0: lansatorul viu și simetric

- Căutarea la mijloc, cu peisajul din bară de o parte și de alta; două panouri egale; raftul cu jocuri dedesubt.
- Anotimpul și vremea din bară trec și prin lansator: petale, frunze, zăpadă, ploaie.
- Se deschide cu cerneală care curge din bară (Ryoku) sau cu gheață (restul).
- „Deschide altfel” (Shift + Enter): administrator, fără internet, fără fișierele mele, prioritate mică, terminal, GameMode, MangoHud, Gamescope, XWayland, fereastră liberă, spațiu de lucru. Se poate ține minte pentru fiecare aplicație.
- Settings → Launcher: stil plin sau simplu, deschiderea și viteza ei, peisajul, ce cade, iconițe sau listă, raftul.

### 0.22.0: lansatorul de aplicații (SUPER + SPACE)

- Caută aplicații, jocuri instalate (Steam, Heroic, Lutris), ferestre și acțiuni; face calcule și caută pe web.
- Favorite și cele mai folosite pe prima pagină, coperțile jocurilor, panou de detalii în dreapta.
- Settings → Launcher: loc, mărime, iconițe, detalii, jocuri, motorul de căutare, istoricul.
- În Ryoku se alege din Settings → Launcher → „Folosește-l” sau Ryoku Settings → App launcher.

### 0.21.3: și alte aplicații de wallpaper

- La alegerea pozei apar și Ryogami, Hidamari, Waypaper, Variety, Komorebi, ScreenPlay și Lively, dacă sunt pe calculator.

### 0.21.2: ploaia dinainte, totul la rata aleasă

- Ploaia e din nou cea veche. Dispare doar cât jocul e în față (sau cu modul de joc pornit de mână).
- Ieși din joc pe desktop: bara se mișcă iar toată, cu vremea de afară. Peisajul merge la rata din setări și în joc.
- Modul de joc Ryoku pornit de noi se oprește la închiderea jocului și dacă shell-ul a repornit între timp.

### 0.21.1: ploaia și rama pozei din egalizator

- Ploaia: linii subțiri, toate la același unghi, așezate egal, pe trei adâncimi. În modul de joc nu mai plouă și nu mai fulgeră.
- Poza din egalizator are margini alese din setări: ramă gravată (implicit pe Ryoku), efectul din bară sau fără. Rama se mișcă după sunet, și după al jocului.

### 0.21.0: poze, jocuri, Wallpaper Engine

- Anotimpurile, vremea, cerul, culoarea stelei și inelele ei se aleg din imagini vii.
- Jocurile din Steam, Heroic (Epic, GOG, Amazon), Legendary, Lutris, Bottles, Prism și itch se recunosc singure, cu imaginea din lansator.
- Trei butoane sub centrul de control: redare, mixaj, egalizator.
- Coperte la mărimea cea mai bună. „Coperte clare din browser” citește istoricul browserului, local, și e oprit până îl pornești.
- Bannerul „Gravură” refăcut, cu un tipar japonez propriu când nu ai poză.
- Banner și avatar din videoclipuri și din Wallpaper Engine; rotire și oglindire. Folderele vin din Ryogami, din Steam sau din setare. Fără cont Steam.

### 0.20.2: numere japoneze și romane până la 99

- 十一, 二十三, XXIII: nu mai trec la cifre obișnuite după 10.

### 0.20.1: spațiile de lucru nu mai trec peste ceas

- Rândul are o lățime maximă în toate barele; peste ea numerele alunecă, cu
  spațiul activ mereu la vedere.

### 0.20.0: mijlocul barei, ales din imagini

- Setări → Bară → Mijlocul barei: stele pe sunet, unde Wuthering Waves,
  gheață și frig sau peisajul Ryoku, fiecare cu o imagine vie; sub ele apar
  doar opțiunile celei alese (`Scenery.choice`).
- Undele au culoarea și înălțimea tale (`waveColor`, `waveSize`).
- Gheața crește și face țurțuri când e frig afară (`iceCold`), și fără muzică.
- Rămas: imagini și la alte setări, dacă ajută.

### 0.19.0: peisaj sau sunet, automat

- `barScene` (Setări → Bară → Formă): automat, peisaj, sunet sau amândouă, la
  fel în toate cele patru bare; înlocuiește `skyAll`.
- Pe automat, la muzică soarele coboară, vremea se limpezește și apar undele;
  la 4 secunde după oprire revine peisajul.
- Bara gravată (Ryoku) arată și ea undele de sunet.

### 0.18.0: căutare și etichete în Setări

- Un câmp de căutare (și Ctrl+F) găsește orice setare, în română, engleză sau
  japoneză, cu sau fără diacritice; setările găsite se schimbă pe loc.
- 12 etichete: vizual, culori, animații, cer și vreme, sunet, citiri și ceas,
  spații de lucru, profil, jocuri, text și limbă, consum, sistem.
- O setare nouă se trece în `settings/SettingsIndex.js`; `tools/lint.sh` o cere.

### 0.17.0: peisajul în toate stilurile

- Linia, banda și cioburile au și ele peisajul, în culorile temei, cu unda de
  sunet în față (Setări → Bară → „Peisaj în bară”). Oprit, revin firele de lumină.
- Creanga, florile și frunzele se apropie de culorile fundalului, sau rămân ale
  temei („Culoarea crengilor”).
- Ploaia, furtuna și vântul zgâlțâie creanga în sus și în jos, în rafale.
- Vântul schimbat nu mai mută norii brusc.

### 0.16.0: stampă japoneză

- Nori kasumi, fiecare altfel; troiene de zăpadă care stau pe loc, în locul
  sloiurilor; ploaie în linii lungi; fulgi de mărimi diferite.
- Fuji în zare (soarele și luna trec prin spatele lui) și o poartă torii lângă
  ceas, când e loc. Se opresc din Setări → Bară → „Fuji și torii”.

### 0.15.1: peisaj prelungit

- Cerul umple tot locul liber din bară; „Peisaj prelungit” oprit îl face la fel
  de lat de ambele părți ale ceasului.

### 0.15.0: un cer mai mare, iarna redesenată

- Titlul ferestrei nu mai e în bară (se poate porni din Setări → Bară → Cifre);
  cerul e mai lat.
- Creanga, frunzele, norii, soarele și luna sunt mai mari, 80–150 % din Setări,
  cu mai multe detalii: scoarță, nervuri, stamine, mările lunii.
- Iarna: zăpadă în perne, țurțuri neregulați care picură, boabe roșii, sloiuri.

### 0.14.0: anotimpurile

- Bara gravată urmează calendarul (și emisfera orașului): flori de cireș,
  frunze, pescăruși și licurici, arțar roșu, zăpadă, țurțuri și sloiuri.
  Trecerea ține cam 11 zile. Vremea reală rămâne peste ele.
- Setări → Bară: Anotimpul (Automat, fiecare în parte, Oprit) și „Un an întreg”.

### 0.13.0: simetrie, mărimi, mișcare fină

- Cerul din bara gravată e la fel de lat de o parte și de alta a ceasului și
  își schimbă lățimea lin (se poate opri din Setări → Bară).
- Mărimea citirilor și a pictogramelor, 60–130 %, în toate stilurile de bară.
- Ceasul animațiilor bate la intervale egale; la 60 fps rămâne la 60 și fără
  muzică. Cadranele se desenează o dată, se rotește doar arcul lor.

### 0.12.0: vremea pe cer, fullscreen, limba

- Limba „Automat”: cea a sistemului (română, engleză, japoneză; altfel engleză).
- Bara coboară singură sub fereastra de pe tot ecranul, pe fiecare monitor, și
  se oprește din desenat cât e acoperită.
- Nori, ploaie, furtună cu fulgere, ninsoare și ceață în bara gravată, după
  vremea de afară; se pot încerca din Setări → Bară.
- Cerul merge mai departe în modul joc, la 12 cadre pe secundă.
- Setările și panourile închise își dau memoria înapoi după 1–2 minute.

### 0.11.1: pozele înalte

- O poză înaltă la profil sau banner se reîncărca la nesfârșit (proporția și
  mărimea de încărcare se cereau una pe alta). Proporția se măsoară o dată.
- La întoarcerea la melodia dinainte apare coperta ei, nu a celeilalte.

### 0.11.0: cerul din bara gravată

- Ziua soarele roșu în stânga ceasului, noaptea luna în dreapta, după răsăritul
  și apusul din orașul tău (calculate local, `common/Daylight.js`).
- La apus o lumină roșie trece pe sub ceas; stele, inele de lumină, valuri.
- Setări → Bară → Formă: Cerul (După oră / Soare / Lună) și „O zi întreagă”.

### 0.10.1: în Ryoku-ul nou

- Ryoku a înlocuit „barstyles” cu „subshells” pe 13 decembrie; SparkFrost se
  împachetează acum așa (`tools/pack-subshell.py`) și trece de `ryostore test`.
- Mixajul arăta programele care înregistrează (Cava) în locul celor care cântă.
  Reparat, la fel și „Cântă pe”.
- Cifrele, vremea și doza de sunet nu mai citesc nimic când nu se uită nimeni.
- Măsurat cu placă NVIDIA și două monitoare, cu sunet: 48% dintr-un nucleu la 60 de
  cadre, 35% la 30, 22% la 15 (tot shell-ul Ryoku la un loc).
- Pentru magazinul public mai trebuie: 5 imagini, descriere sub 600 de
  caractere, `repo` public, motivele de acces în `item.toml`, README pe secțiuni.

## 23 decembrie: rama, bannerul, etichetele și căderile (0.9.0)

Făcut:
- **Rama se personalizează** (Setări → Identitate → Rama). „Clasic” e codul
  vechi, neatins. Lângă ea: Aur gravat, Gheață, Jar, Auroră, Orbită, Lame,
  Rezonanță. Fiecare cu forma bannerului și a pozei, culori, mărime, grosime,
  strălucire, pietre, viteză și „urmează muzica”.
- **Banner și poză:** ninsoare, scântei, stele, ploaie, petale sau ceață peste
  banner, marginile umbrite, mărimea pozei de profil.
- **Etichete:** trei forme noi (înclinat, bilet, blazon), două efecte noi
  (flăcări, lumini pe contur), mărime, majuscule, culoarea literelor, până la
  patru etichete în plus, panglica de sub poză desenată ca o etichetă.
- **Căderi:** cele 111 animații pe firul de randare au fost scoase din tot
  codul. Ele au dat căderea confirmată din Qt când o fereastră se
  închidea. `tools/lint.sh` nu le lasă să revină.
- **Optimizare:** ultimele animații fără sfârșit merg pe ceasul comun (cel
  mult 30 de cadre pe secundă), nu la rata ecranului.
- **Orice Linux:** verificat în simulator pe OpenGL ES și fără placă grafică;
  `run.sh --check` spune ce module QML lipsesc.

## 23 decembrie: bara, egalizatorul și undele (0.8.0)

Făcut:
- **Undele de sunet au teme:** Gheață, Auroră, Jar, Astral (Setări → Sunet).
  Pe bară, pe cardul muzicii și în egalizator. „Praf de stele” și
  „Undă-semnătură” rămân în listă; cine le avea trece o dată pe unda nouă.
- **Bara:** cer viu, fire de lumină care pleacă de la ceas, scală pe margine,
  semilune cu 60 de gradații care se aprind până la minutul curent, cioburi cu
  stele și lumină pe muchie, cadrane care se rotesc, săgeți de trafic care
  curg, clopoțel care se leagănă, lumină sub iconița de sub mouse.
- **Egalizatorul:** curba vie cu spectrul sub ea și ecouri, zece canale de
  energie cu sunetul fiecărei benzi în spate. Toate glisoarele la fel.

De verificat pe viu: consumul real pe placa video și cum arată cu muzică reală
(simulatorul are un spectru inventat).

## Plan pentru 15–18 decembrie

- cercetare, rafinare la elementele shell-ului și multă optimizare;
- fără căderi „din nimic”;
- optimizarea făcută din oficiu, fără să fie cerută de fiecare dată.

1. **Stabilitate (marți).**
   - Fiecare tip de cădere cunoscut, verificat în tot codul:
     - animații pe firul de randare care ascund o fereastră;
     - mutări de noduri PipeWire;
     - bucle de legături.
   - Jurnalul shell-ului curat: fără erori și avertismente repetate.
   - > **Făcut pe 15 decembrie:**
     > - Căderile care nu vin din QML, ci din Qt-ul de sub Quickshell, sunt
     >   urmărite de un serviciu nou (`services/Health.qml`). Se uită o dată
     >   la pornire și din nou la un minut după fiecare actualizare de pachete
     >   (pacman, dpkg sau dnf), nu pe ceas. Găsește trei lucruri:
     >   Quickshell compilat pentru alt Qt, un Quickshell care nu mai pornește
     >   și un shell pornit înainte ca o actualizare să-i schimbe fișierele Qt.
     > - Fiecare e spus o singură dată, ca notificare. Când repornirea ajută
     >   și e sigură, notificarea are butonul „Repornește shell-ul” (în Ryoku
     >   prin `ryoku reload`). Starea stă și în Setări → Sistem → Stabilitate.
     > - `tools/rebuild-quickshell.sh` recompilează Quickshell pentru Qt-ul
     >   instalat dintr-o singură comandă (Arch, CachyOS). Întreabă întâi
     >   Quickshell-ul instalat dacă pornește și pentru ce Qt e făcut. Pachetul
     >   păstrează versiunea din depozit (0.3.2-1.1), deci `pacman -Syu` nu-l
     >   înlocuiește cu cel vechi, dar orice recompilare nouă din depozit
     >   ajunge peste el. Un pachet făcut de mână cu
     >   un număr mai mare ar opri recompilările din depozit: scriptul îl
     >   aduce înapoi la numerotarea depozitului la următoarea rulare.
     > - O eroare din jurnal la închiderea alegerii de dispozitiv (panoul
     >   de sunet) e reparată.
     > - O ipoteză pentru căderile PipeWire din 13 decembrie, din citirea
     >   codului, neconfirmată: Quickshell
     >   0.3.2 dezleagă un nod în clipa în care iese din ultima listă
     >   urmărită. Dacă o legătură QML îl scoate chiar în timpul unui
     >   eveniment al acelui nod (proprietăți schimbate, un nod nou sau
     >   dispărut), evenimentul continuă cu memorie deja eliberată: căderea
     >   din `node_demarshal_info`. Listele urmărite (sunet, mixer,
     >   egalizator) și contoarele de nivel se schimbă acum abia după ce
     >   evenimentul s-a încheiat (`services/SafeTracker.qml`). De verificat
     >   pe un calculator real: `coredumpctl` fără căderi noi în PipeWire.
     > - Setări → Sistem → Stabilitate arată și căderile din ultimele 14
     >   zile, din rapoartele Quickshell: câte au fost, când a fost ultima,
     >   semnalul și funcția în care a căzut. Așa se vede dacă reparațiile
     >   țin.
2. **Optimizare (marți–miercuri):**
   - mai puțină muncă pe fiecare cadru: steaua, spațiile de lucru, praful de stele, unda;
   - cifrele din bară nu mai mișcă bara la fiecare secundă;
   - nimic pornit pe ceas fără nevoie.
   - > **Făcut pe 15 decembrie:**
     > - Inelul roșu al unui spațiu de lucru cu o fereastră care cere
     >   atenție pulsa cu o animație fără sfârșit, iar asta ținea bara
     >   desenând la frecvența monitorului (de exemplu 144 de cadre pe
     >   secundă) cât timp fereastra aștepta. Acum pulsează pe ceasul comun:
     >   în harness, bara a scăzut de la ~80 la ~32 de cadre pe secundă.
     > - Unda din bară mergea pe propria animație la 60 de cadre; acum
     >   merge pe ceasul comun (30 implicit, Setări → Animații). Praful de
     >   stele ia sunetul pe același pas, nu la fiecare citire a analizei:
     >   cu muzică, bara cu praf de stele a scăzut de la ~80 la ~31 de
     >   cadre. Unda rămâne la ~2 cadre pe pas, din cauza stratului ei de
     >   strălucire (Qt cere un cadru în plus după fiecare actualizare).
     > - cava citește atâtea valori pe secundă câte cadre desenează bara și
     >   se oprește cât o fereastră pe tot ecranul acoperă bara.
     > - Ceasul comun numără cine îl folosește după obiect: o componentă
     >   care se înregistra de două ori îl ținea pornit după ce se oprea.
     > - Statisticile (procesor, memorie, rețea) se citesc la 5 secunde, iar
     >   temperaturile și GPU-ul la 10, cât nu ești la calculator sau un joc pe tot
     >   ecranul acoperă bara. Discurile se citesc o dată pe minut (nu la 30
     >   de secunde) și deloc cât nu se văd.
     > - Rețeaua se bazează pe evenimentele NetworkManager; doar semnalul
     >   Wi-Fi se mai cere o dată pe minut. Dacă NetworkManager repornește,
     >   ascultarea pornește din nou singură.
     > - Poziția melodiei nu se mai cere din secundă în secundă cât bara e
     >   acoperită; culoarea din wallpaper nu se mai caută în Ryoku sau cu
     >   o poză aleasă în Setări.
     > - Sclipirea stelei, raza din stilul Bandă și sclipirile cioburilor erau
     >   animații pe firul de randare: cât rulau, bara se desena la
     >   frecvența monitorului (pe 240 Hz, 240 de cadre pe secundă, la
     >   câteva secunde). Acum merg pe ceasul comun. Fără muzică, mișcarea
     >   lentă folosește două treimi din cadre (20 din 30).
     > - **Corectat pe 22 decembrie.** Cifrele „cu muzică” de mai sus erau
     >   măsurate cu un spectru înghețat; cu muzică reală bara desena încă
     >   ~85 de cadre pe secundă. De vină era pulsul prafului de stele la
     >   fiecare bătaie, chiar și când praful era ascuns. Acum merge pe
     >   ceasul comun. Măsurat din nou în harness, fără fereastră care cere
     >   atenție:
     >   fără muzică 42 → 21 de cadre, cu muzică ~81 → 30 (praf de stele
     >   sau fără efect, în toate cele trei stiluri); modul „undă” ~50–58.
     > - Setările se scriu o dată, la un sfert de secundă după ultima
     >   schimbare (nu de zeci de ori pe secundă când tragi un glisor), iar
     >   propria scriere nu mai e recitită de tot shell-ul.
3. **Rafinare (miercuri–joi):**
   - atelierul pentru tag-ul cu gheață (punctul 4);
   - poza egalizatorului (punctul 2);
   - trecerea prin panouri după suprapuneri (punctul 1);
   - profilul din Terminal (punctul 3).
   - > **Făcut pe 15 decembrie:** primele trei de mai sus (vezi punctele 1, 2
     > și 4); în plus, la fiecare minut nou ceasul are o lumină scurtă în
     > spatele orei și o sclipire pe semilune (Setări → Bară → Ceasul; sub o
     > secundă, o dată pe minut, nimic în pauză). Profilul din Terminal
     > rămâne de verificat pe un calculator real.
4. **Vineri:**
   - instalare, căutare de căderi și măsurarea consumului pe un calculator real:
     `tools/stability-check.sh` (căderi din 13 decembrie încoace, jurnalul,
     procesorul și memoria) și `tools/game-verify.sh` (consumul cu și fără
     modul joc);
   - raportul final.

Fiecare zi se încheie cu un commit pe GitHub și cu bifele de aici actualizate.

## 1. Simetrie și suprapuneri în shell

> **Făcut pe 13 decembrie (bara):** grupul din dreapta se strânge acum pe
> etape și nu mai intră peste ceas, în toate cele trei stiluri; titlul
> ferestrei se oprește la aceeași distanță de ceas.
>
> **Făcut pe 15 decembrie (panouri și setări):** o sondă din harness caută
> texte suprapuse și texte ajunse sub butoane, glisoare sau câmpuri. A
> trecut prin 195 de ecrane: toate panourile (centrul de control, sunet cu
> cele trei taburi, rețea, temperaturi, stocare, GPU, calendar, Terminal,
> tava) și toate paginile de setări derulate de sus până jos, în română,
> engleză și japoneză. Nicio suprapunere. A găsit în schimb erori în jurnal
> la schimbarea limbii (cardurile stilurilor de bară) și la rândurile din
> Terminal; sunt reparate. Rămâne de văzut pe viu cu nume lungi reale
> (melodii, dispozitive, rețele).

- **Bara (stilul Linie):** grupul din dreapta (procesor, temperatură, RAM,
  GPU, rețea, ce cântă, volum, tava, rețea, clopoțel) crește spre stânga fără
  limită și ajunge peste ceas.
  - Iconița procesorului stă peste rombul și arcul
    din dreapta ale ceasului, iar „5%” apare de două ori, unul peste altul.
  - De făcut: o distanță minimă garantată de o parte și de alta a ceasului,
    egală stânga–dreapta.
  - Când nu e loc, grupul se strânge pe etape:
    1. titlul melodiei mai scurt;
    2. cifrele fără separatoare;
    3. renunță întâi la GPU și la temperatură.
  - Același lucru pentru titlul ferestrei din stânga.
- **Restul shell-ului:** de trecut prin toate panourile și setările după
  elemente suprapuse sau nealiniate. Trebuie verificat
  fiecare ecran, nu doar bara.

## 2. Egalizatorul: poza

> **Făcut pe 15 decembrie:**
> - Poza urmează ce rulează acum: un joc în față sau care face sunet, altfel
>   muzica ce cântă (orice player, nu doar cel ales în cardul de muzică),
>   altfel un joc lăsat deschis, altfel ultima melodie. Butoanele Joc/Muzică
>   aleg doar cât panoul stă deschis.
> - Coperțile vin la rezoluția cea mai mare: YouTube la 1280×720, fără
>   benzile negre ale miniaturilor 4:3 (cu miniatura 16:9 de rezervă când
>   video-ul nu are una mare), Spotify la 640 px. Poza se decodează la
>   dublul înălțimii arătate.
> - Pozele jocurilor se găsesc și în noul cache al Steam (dosare pe joc, cu
>   subdosare), cu antetul jocului de rezervă.
> - De verificat pe viu.

- Poza din jumătatea de artă (jocul sau melodia) nu e sincronizată cu ce
  rulează de fapt. Nici imaginea nu arată cum trebuie (încadrare, calitate).
- De verificat: cum se alege sursa între artă de joc și coperta melodiei,
  memorarea pozei, încadrarea, rezoluția.

## 3. Profil și banner, cu poze și GIF-uri de pe calculator

> **Făcut pe 13 decembrie:** butonul „Alege” deschide un explorator de poze
> chiar în setări, cu miniaturi, dosare, locuri rapide, cale scrisă și
> GIF-uri care se mișcă sub mouse. Rămâne de verificat pe viu.

- De refăcut sistemul de profil (nume, avatar, banner) din meniul Terminal.
- **Poze și GIF-uri de pe calculator.** Până acum se puteau pune practic doar
  de pe net.
  - Alegerea mergea prin zenity, care se deschidea sub setări, deci nu putea
    fi folosit. Reparația din 13 decembrie dă setările la o parte, dar nu e
    verificată cu un clic real.
  - Soluția sigură: un explorator de poze chiar în setări, fără program
    extern. Are miniaturi pentru PNG, JPG, WebP și GIF (animate), din
    Imagini, Descărcări și Videoclipuri sau orice dosar.
  - Mai are o cale scrisă de mână și locurile folosite recent.
  - După alegere urmează aranjarea (încadrarea) și „Aplică”. Linkul de pe
    net rămâne o opțiune, nu singura.

## 4. Tag-ul cu gheață: unic, cu efecte și animații proprii

> **Făcut pe 15 decembrie:** atelierul de etichete din Setări → Identitate →
> Etichete.
> - Eticheta se vede pe viu, mare, sus. Dedesubt: etichetele tale (le alegi
>   cu un clic) și cinci șabloane (gheață, aur, aurora, jar, glitch); un
>   șablon devine eticheta ta și o schimbi oricât.
> - Pentru eticheta aleasă: textul, forma (capsulă, panglică, romb, ciob de
>   gheață, colțuri tăiate), culorile (șase tonuri, două culori ale tale sau
>   culoarea wallpaperului), iconița (steaua, un emoji, o poză sau un GIF),
>   conturul și strălucirea.
> - Opt efecte pe straturi, oricâte deodată, fiecare cu viteză, putere și
>   culoare: gheață pe margini, lumină care trece, scântei, puls, degrade
>   care curge, aurora, text în val și glitch.
> - Un singur shader desenează eticheta și efectele ei de suprafață; se
>   mișcă doar cât eticheta se vede, pe ceasul comun.
> - Același nivel de personalizare pentru alte părți: din 15 decembrie,
>   ramele panourilor (Setări → Animații → Ramele panourilor): fiecare
>   efect de deschidere pornit sau oprit și viteza lor, fasciculul de lumină
>   (cât de des, cât de puternic, ce culoare) și lumina de pe muchie.

Tag-ul de sub nume (tonul „ice”, cu gheață) trebuie să devină mult mai
personalizabil: un tag unic, cu animații unice și cu orice pe el.

- **Conținut:** orice text, plus o iconiță, un emoji sau o poză/GIF mică
  lângă el.
- **Formă:** panglică, romb, capsulă, ciob de gheață, cu colțuri tăiate.
- **Culori:**
  - tonuri gata făcute (gheață, aur, ...);
  - culoare proprie sau degrade;
  - din wallpaper.
- **Contur și strălucire.**
- **Sistem de efecte pe straturi**, combinabile, fiecare cu viteză,
  intensitate și culoare:
  - cristale de gheață care cresc pe margini;
  - o lumină care trece peste;
  - scântei;
  - puls;
  - degrade care curge;
  - aurora;
  - text în val;
  - glitch.
- **Atelier de tag-uri în Setări → Identitate:** se vede pe viu și poți
  salva mai multe tag-uri proprii și alege între ele.
- Același nivel de personalizare, mai ales la animații, și pentru alte părți
  ale shell-ului.

## 5. Culorile după wallpaper

- Făcut pe 13 decembrie: tot shell-ul ia paleta wallpaperului din Ryoku
  (`~/.cache/ryoku/colors.json`), cu intensitate reglabilă din Setări → Aspect.
- De verificat pe mai multe wallpapere că se schimbă tot: panourile,
  textul, iconițele, ramele. De găsit ce a rămas cu culori fixe (iconițe din
  alte surse, efecte).

## 6. Rețeaua

- Făcut pe 13 decembrie:
  - vitezele imposibile din bară (2.7 GB/s);
  - viteza legăturii „—” la prima deschidere;
  - actualizarea imediată;
  - butonul „Cablu” în locul celui de Wi-Fi;
  - Tailscale în panou.
- De verificat pe mai multe rețele.

## 7. De verificat cu un joc pornit

- Modul joc oprit din comutatorul lui Ryoku: animațiile trebuie să revină
  imediat.
- Egalizatorul: jocul recunoscut și presetul genului aplicat singur, apoi
  presetul tău înapoi la închiderea jocului.

## 8. Steaua și taburile din stânga barei: mai multe detalii și mai multă viață

> **Făcut pe 13 decembrie** și verificat pe viu. Totul se reglează din Setări
> → Bară → 05 Steaua și 06 Spațiile de lucru.

Steaua (butonul Terminal) și
spațiile de lucru de lângă ea (1–6) erau prea simple, fără efecte și fără
viață.

- **Steaua:**
  - disc întunecat în spate;
  - inel subțire auriu și un inel de puncte mici, cu romburi la stânga,
    la dreapta și jos;
  - steaua aurie cu miez alb, cu dâre de lumină pe brațe și cu cele două
    cozi în spirală;
  - o lună mică ce se rotește pe inelul interior;
  - strălucire care respiră și scântei care se rotesc în jur.
  - La trecerea mouse-ului se aprinde și se învârte mai repede, iar la clic
    face o undă de șoc și o explozie de scântei. Poate să bată pe muzică.
- **Spațiile de lucru (stelele de pe fir):**
  - spațiile goale ca romburi mici, cele cu ferestre ca stele mici cu
    halou;
  - puncte sub stea pentru numărul de ferestre;
  - spațiul activ cu inel dublu, semilună care se rotește și strălucire;
  - la schimbare, lumina aleargă pe fir de la vechiul spațiu la cel nou,
    iar steaua nouă se aprinde;
  - pe fir trece din când în când o lumină, iar stelele sclipesc;
  - opțional, iconițele aplicațiilor din fiecare spațiu.
  - **Cifre:** obișnuite, romane, japoneze sau deloc.
  - **Stilul „tab-uri”:** aceleași lucruri, cu ramă cu colțuri tăiate.
- **Totul reglabil** din Setări → Bară:
  - culoare, inele, cozi, scântei;
  - viteză, strălucire, muzică;
  - un nivel general de viață: liniștit, viu, spectaculos.
  - În modul joc totul stă pe loc, ca acum.

## Altele

- Quickshell 0.3.2 era compilat pentru Qt 6.12.0 și rula pe 6.12.1.
  **Făcut pe 13 decembrie:**
  - recompilat din rețeta Arch, ca 0.3.2-2, ca un `pacman -Syu` să nu
    aducă înapoi pachetul vechi (0.3.2-1.1);
  - avertismentul a dispărut;
  - shell-ul nu mai cade la deschideri și închideri rapide ale centrului de
    control.

  Tot atunci, shell-ul nu mai mută sunetul între noduri:
  - egalizatorul își păstrează filtrul după o cădere sau o reîncărcare;
  - mixerul nu mai are bucla de legături;
  - contoarele de nivel pe program sunt opționale.

## 0.7.0, 22 decembrie: scena vie

- **Făcut:** cerul viu din spatele panourilor, Setărilor și notificărilor
  (nebuloasă, stele pe trei adâncimi, praf, constelație de stele metalice);
  comutatoare ca medalioane, contoare ca bare de energie, scurtăturile din
  Terminal ca o constelație, butoane cu contur dublu, segmente care alunecă,
  cadrane în bară; intrare în trepte la toate panourile.
  Reglaje: Setări → Animații → Ramele panourilor și Setări → Bară → Cifre.
- **Făcut, pentru alte sisteme:** în afara lui Hyprland, niri și Sway,
  SparkFrost credea că rulează pe Hyprland (reparat); merge și cu un Quickshell
  fără modulul Bluetooth; un monitor scos nu mai lasă un panou deschis în gol;
  `run.sh` repornește shell-ul și are mod sigur.
- **De verificat pe viu:** cât consumă placa video cu un panou deschis și
  repornirea cu un Quickshell adevărat. Până acum doar în simulator.
