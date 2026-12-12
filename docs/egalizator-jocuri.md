# Egalizatorul

Presetările din `services/EqPresets.js`, de ce arată așa, cum se aud când apeși
pe ele și de unde vin. Egalizatorul are 10 benzi (31, 63, 125, 250, 500, 1k,
2k, 4k, 8k, 16k Hz). Nimic nu se aplică singur: SparkFrost recunoaște jocul din
față și doar marchează presetarea potrivită („Recomandat”), iar
„Personalizat”, ultima, e curba ta.

## Ce auzi e suma benzilor, nu glisoarele

Benzile se suprapun: cele din mijloc au Q 1,0, iar rafturile de la capete
(31 Hz și 16 kHz) Q 0,7. Două benzi vecine ridicate cu +4 dB dau aproape
+5 dB între ele, iar raftul de 31 Hz își pune creșterea întreagă sub 31 Hz.
De aceea curba aurie din pagină nu mai e linia prin glisoare: e suma celor zece
filtre, calculată cu aceleași formule ca PipeWire (`biquad.c`), de la
**sub-bas** (~22 Hz, capătul din stânga) la **aer** (~22 kHz, în dreapta).
Romburile stau pe curbă, la centrul fiecărei benzi. Presetările de mai jos sunt
gândite pe această sumă.

## Ce se aude unde

- **Pași:** „bufnitura” călcâiului stă pe la 100–500 Hz, iar detaliile care
  spun de unde vin pașii stau pe la 2–8 kHz. Urechea e cea mai sensibilă la
  2–5 kHz, iar sub ~80 Hz nu există indicii de direcție. De aceea tăierea
  sub-basului nu costă nimic la poziționare.
- **Împușcături și explozii:** detunătura stă pe la 250 Hz, pocnetul glonțului
  pe la 6 kHz. Exploziile și vehiculele umplu sub-basul și maschează în sus
  restul sunetelor.
- **Sus și jos:** crestătura urechii externe care spune dacă un sunet vine de
  sus sau de jos stă în jur de 8 kHz.
- **Voce:** cea mai importantă bandă pentru înțelegere e 2 kHz (1–4 kHz în
  general). Sibilanța stă la 5–10 kHz, deci acolo nu se ridică.

## Presetările de muzică (dB)

Formele urmează presetările Apple Music (aceleași zece frecvențe), dar
moderate: niciun studiu nu dă decibeli preferați pe gen, deci presetările de
gen sunt convenții care trebuie să fie mici, distincte și cinstite față de
curba reală. Mărimea basului vine din studiile Harman: 64% dintre ascultători
preferă ținta Harman, 15% vor 4–6 dB mai mult bas, 21% vor 2 dB mai puțin.

| Presetare | 31 | 63 | 125 | 250 | 500 | 1k | 2k | 4k | 8k | 16k | Vârful sumei | Cum sună |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Plat | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Transparent: un filtru la 0 dB e identitate exactă. |
| Bas | +4 | +4,5 | +2 | +0,5 | 0 | 0 | 0 | 0 | 0 | 0 | +5,4 dB la 64 Hz | Greutate clară sub 100 Hz, vocile nu se îngroașă. |
| Înalte | 0 | 0 | 0 | 0 | 0 | 0 | +0,5 | +1,5 | +3,5 | +5 | +4,8 dB la 20 kHz | Aer și detaliu, fără asprimea de la 2–4 kHz. |
| Voce | −2 | −2 | −1 | 0 | +0,5 | +2 | +2,5 | +1,5 | 0 | −0,5 | +3,6 dB la 1,9 kHz | Vocea în față, fără ton nazal și fără „s”-uri ascuțite. |
| Pop | −0,5 | +1 | +1 | +0,5 | +1 | +2,5 | +2,5 | +1 | 0 | 0 | +3,7 dB la 1,1 kHz | Mijloc înainte, cu „punch” la 63–125 Hz. |
| Rock | +3 | +3,5 | +2 | −0,5 | −1,5 | −0,5 | +1 | +2 | +3 | +3 | +4,3 dB la 65 Hz | „V” energic: tobă, chitară care mușcă la 4 kHz, cinele. |
| Jazz | +2 | +2,5 | +2 | +1 | −0,5 | −1 | 0 | +1 | +2 | +2,5 | +3,3 dB la 68 Hz | Contrabas cald, mijloc relaxat, aer pe ride. |
| Clasică | +3 | +2,5 | +1 | 0 | 0 | −1 | −1 | −0,5 | +0,5 | +1,5 | +3,0 dB sub 63 Hz | Plin jos, moale sus; bun la volum mic. |

## Presetările pentru jocuri (dB)

Cea mai mare bibliotecă de presetări cu numere (SteelSeries Sonar, 331 de
presetări de joc) arată că aproape toate împart aceeași „curbă a casei” și că
genurile diferă de ea cu doar ±1–2 dB. Jocurile sunt mixate pe monitoare
calibrate și normalizate la −24 LUFS, deci un egalizator de ascultare trebuie să
facă o corecție mică și largă, după ce ai ales modul de ieșire din joc
(Headphones, Night, HRTF).

| Presetare | 31 | 63 | 125 | 250 | 500 | 1k | 2k | 4k | 8k | 16k | Vârful sumei | De ce |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Shootere | −8 | −3 | −1 | 0 | 0 | +0,5 | +2 | +3 | +2 | 0 | +4,1 dB la 3,9 kHz | Sub-basul tăiat contra exploziilor; corpul pașilor păstrat la 250 Hz; prezența împărțită pe 2 și 4 kHz; 8 kHz ridicat pentru sus/jos. |
| MOBA | 0 | +1 | 0 | −1 | −0,5 | 0 | +1 | +1,5 | +2,5 | +2 | +3,0 dB la 7,7 kHz | Detaliu și aer, puțină greutate, 250 Hz curățat; nimeni nu taie basul la MOBA. |
| RPG / lume deschisă | +3 | +3 | +2 | +1 | 0 | 0 | 0 | +1 | +2 | +1 | +3,9 dB la 66 Hz | „V” blând pentru imersiune; mijlocul rămâne pentru dialog. |
| Curse | −1 | 0 | +1 | +1,5 | +1 | +1,5 | +1 | +1 | +0,5 | 0 | +2,3 dB la 1 kHz | Motorul (zeci–sute de Hz) și scârțâitul cauciucurilor (0,5–1,5 kHz). |
| Horror | +1 | +2 | +1 | 0 | 0 | +1 | +2 | +2 | +1,5 | 0 | +3,1 dB la 3,8 kHz | Pași, șoapte și scârțâituri ușor ridicate; zumzetul de fond rămâne. |
| Luptă | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Neutru: indiciile sonore sunt desenate pentru sincronizare. |
| Ritm | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Plat, fără „îmbunătățiri”; calibrezi întârzierea din joc. |
| MMO | +1 | +2 | +0,5 | −1 | 0 | 0 | +0,5 | +1 | +1 | 0 | +2,1 dB la 63 Hz | Cea mai mică curbă, pentru sesiuni lungi: căldură ușoară, fără „noroi” la 250 Hz. |
| Strategie | 0 | +1 | 0 | −1 | 0 | +0,5 | +1,5 | +1,5 | +1 | 0 | +2,2 dB la 3,8 kHz | Claritatea replicilor unităților la 2–4 kHz; basul nu se taie. |
| Supraviețuire | −4 | −2 | −0,5 | +0,5 | +1 | +0,5 | +1,5 | +2 | +2 | +0,5 | +3,0 dB la 4 kHz | Un shooter mai blând: vântul tăiat jos, pașii pe lemn și metal la 500 Hz. |
| Voce / chat | −12 | −4 | −2 | −1 | 0 | +1 | +3 | +3 | +1 | 0 | +4,3 dB la 2,2 kHz | Imită un filtru trece-sus (−10 dB la 20 Hz); consoanele la 2–4 kHz, sibilanța lăsată în pace. |

Shooterele aveau la început patru curbe (competitiv, battle royale, tactic,
hero). Diferențele dintre ele stau aproape numai sub 80 Hz, unde urechea nu mai
judecă direcția, așa că au rămas una singură. O presetare salvată pe una dintre
cele patru devine „Shootere” la prima pornire.

## Rezerva (pre-amp): butoanele sună la fel de tare

Înaintea benzilor e o atenuare, cu două roluri. Primul: nimic să nu
distorsioneze. Pentru că benzile se adună, contează vârful sumei, nu cel mai
mare glisor (regula AutoEq și Equalizer APO). Al doilea: o presetare să schimbe
culoarea sunetului, nu volumul. Diferențe de ~0,5 dB se aud deja, așa că o
rezervă care variază de la o presetare la alta transformă fiecare apăsare într-o
schimbare de volum. Regula este:

**pre-amp = −max(6 + ΔLUFS; vârful sumei + 0,5)**, rotunjit în jos la 0,5 dB.

Rezerva e de 6 dB pentru toate presetările, inclusiv Plat. ΔLUFS e cât de mult
mai tare face curba un zgomot roz, ponderat ca în LUFS (filtrul K din
ITU BS.1770). Rezultatul: toate presetările ajung la 0…−0,4 LU de Plat și au cel
puțin 1,5 dB între vârful sumei și zero. Pentru „Personalizat” valoarea se
calculează pe loc, la fiecare bară mutată, și apare în pagină ca „Rezervă …
· tărie egală”.

| Presetare | Pre-amp | Presetare | Pre-amp |
| --- | --- | --- | --- |
| Plat, Luptă, Ritm | −6,0 dB | Shootere | −8,0 dB |
| Bas | −7,0 dB | MOBA | −7,5 dB |
| Înalte | −8,0 dB | RPG / lume deschisă | −7,5 dB |
| Voce | −7,5 dB | Curse | −7,5 dB |
| Pop | −8,0 dB | Horror | −8,0 dB |
| Rock | −8,5 dB | MMO | −7,0 dB |
| Jazz | −7,5 dB | Strategie | −7,5 dB |
| Clasică | −6,5 dB | Supraviețuire | −8,0 dB |
| | | Voce / chat | −8,0 dB |

Prețul: cu egalizatorul pornit, la volum 100% ieșirea e cu 6–8,5 dB mai încetă
decât fără el. Ridică volumul. Pe boxe cu amplificator propriu nu contează, iar
pentru auz e mai degrabă un câștig.

## Cum se aude o schimbare

În PipeWire, un filtru își golește memoria de fiecare dată când i se schimbă
câștigul. Asta e clicul: un filtru care avea +6 dB „în memorie” uită brusc, iar
tranzitoriul sună zeci de milisecunde. Mai multe actualizări mici înseamnă mai
multe clicuri, nu mai puține. De aceea alunecarea veche (pași de 0,75 dB la
20 ms) era varianta cea mai proastă.

Acum egalizatorul ține două lanțuri întregi de zece filtre, unul lângă altul,
fiecare cu nivelul lui, și o schimbare nu atinge niciodată lanțul pe care îl
auzi:

1. Lanțul tăcut primește noile câștiguri dintr-o singură comandă.
2. Timp de 100 ms se „liniștește” (raftul de 31 Hz sună cam 60 ms).
3. Nivelurile celor două lanțuri se încrucișează. Nivelul nu sare nici el: e un
   semnal netezit eșantion cu eșantion de două filtre de un pol (8 ms fiecare),
   deci trecerea e un „S” moale de ~50 ms.

Un buton schimbă timbrul în ~0,15 s, fără clic și fără salt de volum, iar barele
din pagină se mișcă separat, ca animație. Ajung la sunet cel mult ~4 schimbări
pe secundă: o bară trasă cu mouse-ul se aude cât o miști, iar ultima ei poziție
se aude mereu.

Măsurat în PipeWire 1.0.5 și 1.6.12, cu un ton de 63 Hz la −6 dBFS. Artefactul e
energia de peste 4× frecvența tonului, care într-un filtru liniar nu există:

| Cum se schimbă | Artefact la 63 Hz | Artefact la 1 kHz |
| --- | --- | --- |
| Alunecarea veche | −16…−27 dBFS | −25…−44 dBFS |
| O singură comandă | −18…−31 dBFS | — |
| Două lanțuri, nivel netezit (acum) | −71…−83 dBFS | −125…−142 dBFS |

Nivelurile măsurate ale tonului pe fiecare presetare se potrivesc cu curba
calculată în cod la 0,1 dB.

Nodul `ramp` din PipeWire ar fi fost unealta firească, dar în versiunile
publicate (cel puțin până la 1.6.12) își limitează toate setările la zero și dă
doar liniște. Lanțurile folosesc numai noduri pe care le are orice PipeWire de
la 1.0 încoace (`copy`, `linear`, `bq_raw`, `bq_highpass`, `bq_lowshelf`, `mult`, `mixer`). Un PipeWire care
totuși nu le poate încărca primește lanțul simplu, unde o schimbare e o singură
comandă.

## Corecția pentru ieșire: Nova 7 și boxe

Presetările sunt gândite pentru căști. Peste ele, egalizatorul pune un strat
pentru dispozitivul în care cântă, înainte de calculul rezervei. Stratul se
alege singur după numele dispozitivului și se poate schimba în Setări → Sunet →
Ieșirea; alegerea se ține separat pentru fiecare dispozitiv, așa că trecerea de
la căști la boxe își schimbă singură corecția.

- **Arctis Nova 7:** măsurătorile arată bas deja în plus, o adâncitură la
  250–400 Hz, una la ~4,5 kHz și un vârf în jur de 9 kHz. Pe Înalte și Rock,
  banda de 8 kHz primește 1 dB mai puțin, ca să nu apese vârful. Opțional,
  „Corecția de bază pentru Nova 7” pune sub orice presetare jumătate din
  corecția AutoEq: `[-2, -1, -3.5, 1, 1, 0, 0, 2, -2.5, 2.5]`. E o estimare din
  măsurătoarea RTINGS, de verificat după ureche. Egalizatorul din căști rămâne
  pe Flat: lucrează după lanțul PC-ului, unde rezerva nu-l mai protejează.
- **Boxe:** difuzoarele mici nu pot mișca destul aer jos. Raftul de 31 Hz nu
  mai ridică nimic, banda de 63 Hz urcă cel mult +2 dB, iar un trece-sus
  Butterworth la 55 Hz (12 dB/octavă) ține conul departe de lovituri. Opțiunea
  „Boxe pe birou” scade 125 și 250 Hz cu 2 dB, pentru basul în plus pe care îl
  adaugă biroul.
- **Căști** (alte modele) sau **Fără**: presetarea rămâne cum e.

Curba din pagină include stratul și trece-susul: e ce ajunge la ureche.

## Bas la volum mic

Când dai muzica mai încet, urechea pierde întâi basul: după curbele de egală
tărie ISO 226, la 20 dB mai încet ai nevoie de ~+6 dB la 100 Hz și ~+8 dB la
50 Hz ca balanța să rămână aceeași. Comutatorul „Bas la volum mic”, oprit
implicit, adaugă un raft de joase la 135 Hz (Q 0,4) cu +0,525 dB pentru fiecare
dB sub volumul de referință, până la +10 dB, în pași de 0,5 dB. Referința o
alegi tu cu „Aici sună corect”. La 20 dB sub ea, raftul dă +9,5 dB la
31,5 Hz, +6,3 la 100 Hz, +3,9 la 200 Hz și +1,3 la 500 Hz, adică urmărește
ISO 226 de la 31,5 Hz la 4 kHz cu o eroare de ~0,2 dB.

Volumul e cel din pavucontrol (o scară cubică): 50% înseamnă −18 dB, 25%
înseamnă −36 dB. Cu egalizatorul pornit contează și volumul dispozitivului de
după el. Raftul nu intră în rezervă: el doar dă înapoi ce a luat volumul, deci
nu poate duce semnalul peste nivelul de la referință. Orice schimbare trece
prin aceeași încrucișare fără clic; măsurat în PipeWire: 50% → +3 dB, 25% →
+10 dB, 100% → 0.

## Protecția auzului

Standardul OMS–UIT pentru ascultare sigură (H.870) socotește o doză
săptămânală: 80 dB(A) timp de 40 de ore pe săptămână pentru adulți (1,6 Pa²h),
75 dB(A) în modul sensibil (0,51 Pa²h). SparkFrost o estimează și o arată în
Setări → Sunet → Protecția auzului:

- **Cum se estimează:** din vârful live al semnalului care ajunge la căști sau
  la boxe (după egalizator și după toate volumele), de patru ori pe secundă, și
  din cât de tare e dispozitivul cu un semnal maxim la volum 100% (implicit
  100 dB(A); căștile obișnuite dau 95–105 dB(A)). Vârful unui bloc ține locul
  tăriei lui, așa că estimarea iese mai mare decât realitatea, niciodată mai
  mică. Nu e o măsurătoare și nu apare niciodată ca „sigur”. Ultimele 7 zile se
  țin în `~/.local/state/sparkfrost/hearing.json`.
- **La 100%:** o notificare urgentă (trece și de „Nu deranja” și de modul
  joc), un rând în centrul de control și butonul „Redu volumul” (−10 dB). Poți
  continua.
- **Volum maxim:** volumul nu poate trece de el, nici din tastatură, nici din
  programe, nici din Mixaj pentru dispozitive. Se poate bloca cu un PIN de cel
  puțin 4 cifre; fără el, limita nu se mai poate schimba.

Egalizatorul intră în doză prin ponderea A, care numără aproape integral banda
de 2–4 kHz și aproape deloc basul. Pe zgomot roz, +6 dB la 3 kHz cresc nivelul
ponderat A cu 2,8 dB, adică la același volum timpul săptămânal permis scade la
jumătate, în timp ce +6 dB pe un raft de bas îl schimbă cu 0,02 dB. Cu rezerva
de mai sus, presetările rămân între −1,2 și +0,9 dB(A) față de Plat, deci
aproape neutre ca doză. La „Personalizat”, pagina te avertizează când curba
reală trece de +4 dB la 2–5 kHz, unde urechea e cea mai sensibilă (pragul e o
deducție din sensibilitate și doză, nu un prag măsurat).

## Ce nu poate face un egalizator

Ploaia, muzica, vocile și pocnetul gloanțelor împart aceleași benzi cu pașii
(1–8 kHz). Pentru ele, Mixajul (volum pe program) sau setările din joc (CS2
„Crisp”, Focused Mix în Apex, Night Mode în R6) sunt unealta potrivită.
Ghidurile cer un singur spațializator (cel din joc), nu și surround virtual
peste el. Egalizatorul din firmware-ul căștilor trebuie lăsat pe Flat: lucrează
după lanțul PC-ului, unde rezerva nu-l mai protejează.

## Surse principale

- Filtrele și aplicarea schimbărilor în PipeWire:
  [biquad.c](https://gitlab.freedesktop.org/pipewire/pipewire/-/blob/master/spa/plugins/audioconvert/biquad.c),
  [filter-graph.c](https://gitlab.freedesktop.org/pipewire/pipewire/-/blob/master/spa/plugins/filter-graph/filter-graph.c),
  [plugin_builtin.c](https://gitlab.freedesktop.org/pipewire/pipewire/-/blob/master/spa/plugins/filter-graph/plugin_builtin.c);
  filtre care variază în timp: [Wishnick, DAFx-14](https://www.dafx14.fau.de/papers/dafx14_aaron_wishnick_time_varying_filters_for_.pdf).
- Rezerva: [AutoEq peq.py](https://github.com/jaakkopasanen/AutoEq/blob/master/autoeq/peq.py),
  [Equalizer APO](https://sourceforge.net/p/equalizerapo/wiki/Configuration%20reference/);
  tăria: [ITU BS.1770](https://www.itu.int/rec/R-REC-BS.1770), [EBU R128](https://tech.ebu.ch/docs/r/r128v4_0.pdf).
- Presetări de muzică: [luxtunes (valorile Apple Music)](https://raw.githubusercontent.com/metric-ambient/luxtunes/main/src/luxtunes/core/equalizer.py),
  [AOSP](https://android.googlesource.com/platform/frameworks/av/+/refs/heads/main/media/libeffects/lvm/wrapper/Bundle/EffectBundle.h);
  preferințe: [Acoustics Today (Harman)](https://acousticstoday.org/issues/2022AT/Spring2022/files/basic-html/page63.html).
- Presetări de joc: [Arctis Sound Manager (presetările Sonar)](https://github.com/loteran/Arctis-Sound-Manager/tree/main/src/arctis_sound_manager/gui/presets),
  [GANG IESD](https://www.audiogang.org/wp-content/uploads/2015/04/IESD-Mix-Ref-Levels-v03.02.pdf),
  [Centerpoint](https://centerpointgaming.com/best-eq-settings-footsteps.html),
  [csdb.gg](https://csdb.gg/guides/audio-guide/),
  [SteelSeries – horror](https://steelseries.com/blog/horror-games-setup),
  [Fanatec](https://fanatec.com/explorer/games/gaming-tips/best-audio-setups-for-sim-racing-headphones-vs-speakers),
  [osu! – offset](https://osu.ppy.sh/wiki/en/Client/Options/Offset_Wizard).
- Nova 7 și boxe: [AutoEq, Nova 7 (RTINGS, B&K 5128)](https://github.com/jaakkopasanen/AutoEq/tree/master/results/Rtings/Bruel%20%26%20Kjaer%205128%20over-ear/SteelSeries%20Arctis%20Nova%207),
  [Genelec](https://www.genelec.com/calibration-acoustics); volum mic: [ISO 226:2023](https://webstore.ansi.org/preview-pages/ISO/preview_ISO+226-2023.pdf).
- Ascultare sigură: [OMS–UIT H.870](https://itu.int/en/ITU-D/Digital-Inclusion/Documents/Safe_listening_standard.pdf),
  [OMS](https://www.who.int/news-room/questions-and-answers/item/deafness-and-hearing-loss-safe-listening).

Nicio sursă oficială (Riot, Valve, DICE) nu publică valori de egalizare.
Curbele de mai sus sunt o sinteză a ghidurilor, a presetărilor producătorilor și
a datelor de acustică, gândite ca punct de plecare. „Personalizat” e acolo ca să
le ajustezi.
