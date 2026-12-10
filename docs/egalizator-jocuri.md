# Egalizatorul pentru jocuri

Presetările pentru jocuri din `services/EqPresets.js`, de ce arată așa și de
unde vin. Egalizatorul are 10 benzi (31, 63, 125, 250, 500, 1k, 2k, 4k, 8k,
16k Hz). Nimic nu se aplică singur: SparkFrost recunoaște jocul din față și
doar marchează presetarea potrivită („Recomandat”), iar „Personalizat”, ultima,
e curba ta.

## Ce se aude unde

- **Pași:** „bufnitura” călcâiului stă pe la 100–500 Hz, iar detaliile care
  spun de unde vin pașii stau pe la 2–8 kHz. Urechea e cea mai sensibilă la
  2–5 kHz, iar sub ~80 Hz nu există indicii de direcție. De aceea tăierea
  benzilor de 31/63 Hz nu costă nimic la poziționare.
- **Împușcături:** detunătura stă pe la 250 Hz, pocnetul glonțului pe la 6 kHz.
  Exploziile și vehiculele umplu basul și maschează în sus restul sunetelor,
  ceea ce justifică tăierea basului în jocurile competitive.
- **Voce:** cea mai importantă bandă pentru înțelegere e 2 kHz (1–4 kHz în
  general). Sibilanța stă la 5–10 kHz, deci acolo nu se ridică.

## Presetările (dB)

| Presetare | 31 | 63 | 125 | 250 | 500 | 1k | 2k | 4k | 8k | 16k | De ce |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Shootere | −5 | −3 | −2 | −1 | 0 | +1 | +3 | +4 | +1 | 0 | O singură curbă pentru toate shooterele (competitive, battle royale, tactice, hero): mediana pe fiecare bandă a celor patru curbe de mai jos, rotunjită. Bas tăiat împotriva exploziilor și vehiculelor, 2–4 kHz ridicat pentru pași. |
| MOBA | −2 | −1 | −1 | 0 | 0 | +1 | +2 | +2 | 0 | 0 | Bas ușor tăiat, claritate la 1–4 kHz pentru anunțuri. |
| RPG / lume deschisă | +3 | +3 | +2 | +1 | 0 | 0 | 0 | +1 | +2 | +1 | V blând pentru imersiune; mijlocul rămâne pentru dialog. |
| Curse | 0 | 0 | 0 | 0 | 0 | +1 | +2 | +1 | 0 | 0 | Mixajul din joc primează; turația motorului (200–600 Hz) nu se taie. |
| Horror | +1 | +1 | 0 | 0 | 0 | +1 | +2 | +2 | +1 | 0 | Medii și înalte puțin ridicate; nu creșteri mari. |
| Luptă | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Neutru: indiciile sonore sunt desenate pentru sincronizare. |
| Ritm | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Plat, fără „îmbunătățiri”; calibrezi întârzierea din joc. |
| MMO | +1 | +1 | 0 | 0 | 0 | +1 | +1 | +1 | 0 | −1 | Sesiuni lungi: fără înalte stridente. |
| Strategie | −2 | −1 | −1 | 0 | 0 | +1 | +2 | +1 | 0 | 0 | Claritate pentru anunțurile unităților. |
| Supraviețuire | −3 | −2 | −1 | 0 | 0 | +1 | +3 | +3 | +1 | 0 | Pași și ambient, ca la shooterele PvP, dar mai blând. |
| Voce / chat | −6 | −4 | −2 | −1 | 0 | +1 | +3 | +2 | 0 | 0 | Imită un filtru trece-sus; prezență la 2 kHz, nimic peste 5 kHz. |

Shooterele aveau la început patru curbe, foarte apropiate între ele; au rămas
una singură. Cele patru de pornire, din care s-a făcut mediana:

| Curba de pornire | 31 | 63 | 125 | 250 | 500 | 1k | 2k | 4k | 8k | 16k | De ce |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Competitiv (pași) | −6 | −4 | −3 | −3 | 0 | 0 | +4 | +4 | 0 | 0 | Mediana celor cinci curbe numerice găsite: bas tăiat, 2–4 kHz ridicat. |
| Battle royale | −8 | −6 | −3 | −1 | 0 | 0 | +3 | +4 | +1 | −1 | Cea mai adâncă tăiere de bas, împotriva exploziilor și vehiculelor. |
| Tactic / milsim | −3 | −2 | 0 | 0 | 0 | +1 | +3 | +3 | +1 | 0 | Bas mai blând: pașii pe lemn și prin pereți sunt joși. |
| Hero shooter | −2 | −1 | 0 | 0 | 0 | +1 | +2 | +2 | 0 | 0 | Ghidurile spun „fără bas greu, procesare minimă”. |

O presetare salvată pe una dintre cele patru devine „Shootere” la prima
pornire. Dacă vrei înapoi una dintre curbele vechi, pune-o în „Personalizat”.

## Rezerva împotriva distorsiunii (pre-amp)

Înaintea benzilor e o atenuare egală cu cea mai mare creștere (de exemplu
−4 dB la Shootere). Astfel, sunetele tari, ca împușcăturile, nu distorsionează
când ridici pașii. Sursele recomandă cel puțin minus cea mai mare creștere, plus
~1 dB când două benzi vecine sunt ridicate. Valoarea apare în pagină ca
„Rezervă”.

## Atenție la auz

Creșterile la 2–5 kHz fac sunetul să pară mai tare și obosesc mai repede.
Ghidurile OMS/ITU (H.870) pentru ascultare sigură cer să ții volumul jos în
sesiunile lungi. O curbă care scoate pașii în față nu e un motiv să dai mai tare.

## Ce nu poate face un egalizator

Ploaia, muzica, vocile și pocnetul gloanțelor împart aceleași benzi cu pașii
(1–8 kHz). Pentru ele, Mixajul (volum pe program) sau setările din joc (CS2
„Crisp”, Focused Mix în Apex, Night Mode în R6) sunt unealta potrivită.
Ghidurile cer un singur spațializator (cel din joc), nu și surround virtual
peste el.

## Surse principale

- Curbe pentru pași: [Centerpoint](https://centerpointgaming.com/best-eq-settings-footsteps.html),
  [csdb.gg](https://csdb.gg/guides/audio-guide/),
  [Joltfly](https://joltfly.com/best-eq-settings-for-footsteps-dominate-competitive-games/),
  [EveZone (Tarkov)](https://evezone.evetech.co.za/deep-dives/best-audio-settings-tarkov-compressor-eq/),
  [EA – Apex](https://forums.ea.com/discussions/apex-legends-general-discussion-en/improve-in-game-sounds---how-to/5676306).
- Echilibrul joc/voce și presetări pe genuri: [SteelSeries](https://steelseries.com/blog/best-eq-settings-for-gaming),
  [SteelSeries – echilibru](https://steelseries.com/blog/gaming-audio-balance-guide).
- Sim racing: [Fanatec](https://fanatec.com/explorer/games/gaming-tips/best-audio-setups-for-sim-racing-headphones-vs-speakers).
- Ritm: [osu! – offset](https://osu.ppy.sh/wiki/en/Client/Options/Offset_Wizard).
- Voce: [iZotope](https://izotope.com/community/blog/how-to-eq-vocals).
- Ascultare sigură: [ITU-T H.871](https://itu.int/net4/wsis/forum/2020/Files/View/DOC/e5521ec2ecc1ea119127d067e5f879f3/t-rec-h.871-201907-ipdf-e.pdf).

Nicio sursă oficială (Riot, Valve, DICE) nu publică valori de egalizare.
Curbele de mai sus sunt o sinteză a ghidurilor și a datelor de acustică,
gândite ca punct de plecare. „Personalizat” e acolo ca să le ajustezi.
