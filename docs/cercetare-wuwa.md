# SparkFrost lasă insulele și devine meniu Wuthering Waves

SparkFrost 0.2.0 seamănă încă cu barele cu insule pentru că a schimbat motorul de randare, nu limbajul vizual: aceleași trei plăci de sticlă cu colțuri tăiate plutesc pe o linie, scrise în IBM Plex la 12–15 px, pe gri neutri, cu un singur accent turcoaz și o singură rază de lumină la 5–12 s. Wuthering Waves 3.8 se recunoaște după altceva: un chrome întunecat de la o margine la alta, linii de 1–2 px care se termină în puncte sau cotesc cu rază mare, glife fildeș fără plăci în spate, selecție prin ramă kaki de 2 px și text auriu (auriul **#F7EBA6** este chiar `HighlightColor` din datele clientului), badge-uri roșii în romb, stele în patru colțuri cu brațe concave și text așezat pe plăci de **82–85% negru**. Mișcarea jocului este o mașină de stări (Start → AutoLoop → ShowView/HideView → Close) construită pe **OutCubic**, cu tokeni de 50, 100, 200, 300, 500, 1000, 2000 și 3000 ms, glisări de **300 ms InOutCubic**, intrări pe care orice tastă le poate sări și un prag de 300 ms între clicuri. Gheața, sticla și lumina devin vizibile doar dacă se mută de pe fața panourilor pe muchii și în tranziții (rame Fresnel de 10–30 de ori mai luminoase decât fața, fațete, frost care crește 1,2–2 s la deschidere și apoi rămâne copt într-un layer, sclipiri rare și foarte luminoase, un filament de lumină sub selecție), iar textul stă pe plăci de cel puțin **88% opacitate**: întunericul care face textul lizibil este exact cel care face lumina să se vadă. Fluiditatea și consumul mic cer aceeași disciplină: orice mișcare continuă trece pe Animator-ii firului de randare, pentru că, cu două monitoare, Qt avansează animațiile obișnuite dintr-un timer de 16 ms; bara nu mai randează niciun cadru în repaus, ambientul merge la 20–30 fps, iar exploziile de 60 fps durează cel mult 1–2 s. În cod se văd două risipe structurale: bara randează la 60 fps fără oprire (inelul workspace-ului și ceasul ambientului nu se opresc niciodată), iar layer-ul de panouri de **1920×900 px** are blur live, deci compozitorul reblurează aproape tot monitorul cât timp ceva se mișcă într-un panou; un buget de cadre, `xray`, o regiune de blur exactă și `ignore_alpha = 0.25` le elimină fără să atingă setările globale ale proprietarului. Planul începe cu o zi de măsurători pe 0.2.0 și continuă, în ordine, cu lizibilitatea, structura de meniu WuWa, sistemul de mișcare, straturile de gheață și reacția la sunet.

*Etichete folosite peste tot: **[M]** = măsurat (pixeli eșantionați din înregistrarea proprietarului `meniu.mp4`, client 3.x la 1920×1080, din cadre YouTube 1080p sau din capturi wiki; încărcarea măsurată pe mașina țintă; benchmark-ul local Qt 6.12.1 pe llvmpipe). **[S]** = din sursă (tabelele și codul clientului 3.8, materialele din dump-ul 1.0, codul și documentația Qt 6.11/6.12, Quickshell 0.3.x, Hyprland 0.57.2, articolele citate). **[E]** = estimare din ochi sau din cadre comprimate. **[P]** = propunere de design sau de inginerie, de reglat pe ecran. **(calcul)** = aritmetica mea pe formule citate. Culorile măsurate din video au o eroare de ±3–6 pe canal. Cadrele din înregistrare stau în scratchpad-ul sesiunii și pot dispărea la o curățare.*

## Wuthering Waves se recunoaște după linii, auriu și plăci întunecate, nu după insule

Aspectul jocului se sprijină pe două familii de ecrane [M]. Meniurile „overlay” (Terminal, Settings) sunt desenate peste lumea jocului, blurată puternic și acoperită de un scrim rece, mai dens sus; meniurile „scenă” (taburile Resonator) pun personajul într-o scenă 3D separată, cu un cer de noapte care coboară într-o ceață albă-cyan ([cadru Settings, t=3,0 s](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_3.png); [cadru Terminal, t=0,5 s](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_0.5.png); [cadru Resonator, t=18,5 s](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_18.5.png)). Scena personajelor este literal un alt nivel, `UL_UIMap_Character`, încărcat la 1,5 km pe fiecare axă de lumea jocului [S] ([uiscenecsv.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/UiScene/uiscenecsv.json)). Versiunea 3.3 a reiterat afișarea ecranelor Resonators, Team, Data Bank, Quests, Guidebook și Backpack „păstrând layout-ul și logica operării” [S] ([Gamersky 3.3](https://www.gamersky.com/handbook/202604/2133558.shtml); [17173](https://news.17173.com/content/05022026/120334096.shtml)), iar 3.8, lansat pe 12 noiembrie 2026, rulează pe acest sistem [S] ([Gematsu](https://gematsu.com/2026/11/wuthering-waves-version-3-8-update-lilies-in-a-dying-dream-launches-november-12)). O analiză chineză descrie interfața drept „monocrom și flat, cu conținutul pe primul loc” și HUD-ul drept „simplu, fără să încurce câmpul vizual” [S] ([CSDN](https://blog.csdn.net/wzzexi/article/details/150872142)). Consecința pentru SparkFrost este directă: identitatea nu vine din cantitatea de sticlă, ci din structură, linie și disciplina culorii, iar „sticla” jocului este în cea mai mare parte întuneric.

### Grila: o treime conținut, restul aer, totul aliniat la stânga

Layout-urile sunt generoase și în mare parte goale. În Settings, șina de iconuri ocupă 0–150 px cu iconuri de 42 px la un pas de ~135 px, plăcile de conținut merg de la x=203 la x=1810, antetul de secțiune are 40 px, rândurile au **100 px cu 11–12 px între ele**, conturul de hover are 2 px, pista slider-ului 12 px, iar X-ul de închidere stă la ~60 px de colțul din dreapta sus [M] ([f_3.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_3.png)). Terminalul pune o coloană de profil pe 25–33% din lățime și o grilă 4×3 de glife cu etichete la un pas de 238–240 × 272–276 px, cu o bandă de jos de 93 px separată de o linie de 2 px [M] ([f_0.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_0.5.png); [Krow, YouTube, 4:21](https://www.youtube.com/watch?v=EdVDC4iZrP8)). O listă selectabilă are elemente de 495×73 px la un pas de 81 px [M] ([YouTube, 0:45](https://www.youtube.com/watch?v=FqGCEuVeWdY)), iar pastilele HUD de pe hartă sunt capsule de 42 px cu bordură de 2 px **#5D6F75** pe fond **#061114** [M] ([captură Map, 1920×1200](https://static.wikia.nocookie.net/wutheringwaves/images/2/22/2025-12-27_222637033.png)). Mărimile sunt gândite pentru televizor și mobil, așa că pe un desktop de 1080p trebuie păstrate proporțiile, nu valorile absolute [E].

| Element | Wuthering Waves la 1080p | SparkFrost la 1080p [P] |
|---|---|---|
| Inset de chrome | X-ul de închidere la ~60 px de margini [M] | 24 px în bară, 16 px în panouri |
| Șină de navigație | 0–150 px, iconuri de 42 px la pas de ~135 px, linie fină la x≈150 [M] | 56 px, iconuri de 22 px la pas de 52 px, linie de 1 px #384653 |
| Antet de secțiune | bară de 40 px, voal alb de 8–13% [M] | 28 px, voal alb de 8–10% |
| Rând de listă | 100 px cu 11–12 px între rânduri; 495×73 px la pas de 81 px [M] | 44–48 px, 6 px între rânduri |
| Contur | 1 px inactiv, 2 px la hover, 2–3 px la selecție [M] | 1 px inactiv și la hover, 2 px la selecție |
| Slider | pistă de 12 px #252524, umplere #F8E9A6, mâner alb, valoarea la dreapta [M] | pistă de 6 px, mâner 10×20 px, valoarea aliniată la dreapta |
| Pastilă de date | capsulă de 42 px, bordură 2 px #5D6F75, fond #061114 [M] | capsulă de 26 px în bandă, aceleași culori |
| Grilă de funcții | 4×3, glife de 70–103 px, eticheta la ~70 px sub glifă [M] | 3 coloane de 120×72 px în centrul de control, glife de 28 px |
| Bandă de utilitare | 93 px jos, separată de o linie de 2 px [M] | bara: 40 px sus, separată de o linie de 1 px |
| Plăci și butoane rotunde | plăci pătrate sau cu rază ≤2 px; butoane rotunde ~60 px [M/E] | plăci cu rază 0–4 px; butoane rotunde de 32 px |

### Tipografia: un sans umanist la greutate medie, ierarhia vine din culoare

Jocul folosește peste tot un singur sans umanist cu terminații ușor înmuiate, la greutate medie: „a” cu două etaje, „g” cu un etaj, cifre din aceeași familie, Title Case pe etichete, majuscule doar pe etichete minuscule ca „MAX” sau „COST” și spațiere implicită între litere [M] ([decupaje mărite](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/crops1.png)). Ierarhia vine din mărime și culoare (alb, gri rece, kaki-auriu), nu din grosime sau tracking; titlurile de pagină („Sounds”, „Overview”) au chiar o majusculă mai mică (20 px) decât etichetele de rând (22 px) [M]. Înălțimile majusculelor la 1080p sunt 22–23 px pentru etichete și valori, 19–21 px pentru câmpuri și nume, 15–16 px pentru capsule și statistici [M], deci fonturi de ~30–32 px la scara jocului [E]. Fontul latin nu are o identificare publică; pentru build-ul japonez un fan a raportat Motoya Apollo, un gotic „curat și modern”, iar pentru glifele chinezești Arphic 文鼎方新書 [S] ([@Amber_layer01](https://x.com/Amber_layer01/status/1794048678048788672); [Fontworks](https://lets.fontworks.co.jp/fonts/860)). Singura temă WuWa publică pentru Quickshell, ecranul de blocare din qylock, folosește Orbitron [S] ([qylock](https://github.com/Darkkal44/qylock)), exact genul de font tehno pe care jocul nu îl folosește. SparkFrost 0.2.0 folosește IBM Plex Sans la 12–15 px ([Theme.qml](../common/Theme.qml)): un grotesc mecanic, cu alt caracter și prea mic pentru panouri dense.

Recomandarea [P] este **M PLUS 2** (OFL, variabil, latin și japonez) ca familie unică pentru română, engleză și japoneză, la Medium pentru etichete și SemiBold pentru titluri; verificați înainte că ș și ț cu virgulă dedesubt există în versiunea instalată, iar dacă lipsesc, folosiți **Source Sans 3** sau **Noto Sans** pentru latină și M PLUS 2 sau **Zen Kaku Gothic New** pentru japoneză. Cifrele mari (ceasul din calendar, rezultatul testului de viteză) merg în **Outfit** SemiBold, apropiat de cifrele grele, aproape geometrice, din Data Bank; numeralele romane, dacă apar, în Cinzel sau Marcellus. Toate cifrele care se schimbă (ceas, procente, temperaturi) folosesc cifre tabulare, ca să nu tremure lățimea.

| Rol [P] | Mărime / linie | Greutate | Culoare | Notă |
|---|---|---|---|---|
| Titlu de panou | 18 / 24 px | SemiBold | #F8F4E7 | precedat de glifa în patru romburi, 16 px |
| Antet de secțiune | 15 / 20 px | Medium | #DADAD7 | pe voal alb de 28 px, aceeași mărime ca rândurile |
| Etichetă de rând | 15 / 20 px | Medium | #FFFFFF | Title Case în engleză, majusculă inițială în română |
| Valoare | 15 / 20 px, tabular | Medium | #C3CCCA (cheie: #F8F4E7) | aliniată la dreapta |
| Text secundar | 13 / 18 px | Regular | #CBD1D9 | minimul absolut pentru text care contează |
| Etichetă de câmp | 13 / 18 px | Medium | #C6B38B | „Uptime”, „Driver”, „IP” |
| Tag | 11 / 14 px, majuscule | SemiBold | #13191B pe #6D7375 | doar pentru etichete de tip „MAX”, „P0” |
| Ceas în bară | 17 / 22 px, tabular | SemiBold | #F8F4E7 | data alături, 13 px #C6B38B |
| Cifră mare (calendar) | 48 / 52 px, tabular | SemiBold | #F8F4E7 | Outfit sau M PLUS 2 |
| Numeral de slot (01, 02) | 10–11 px, tabular | Medium | #A7B5BF, activ #F8F4E7 | sub stelele workspace-urilor |
| Microtext decorativ | 9–10 px | Regular | #A5B6C1 la 40% | niciodată singura copie a unei informații |

### Paleta: negru-teal rece, text fildeș și un singur auriu, #F7EBA6

Baza este aproape neagră, rece și puțin saturată: scrimul Terminalului începe la **#061518–#0B1518** sus, plăcile de listă sunt **#182028–#202838**, liniile **#384653** și **#5D6F75** [M] ([f_0.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_0.5.png); [YouTube, 1:33](https://www.youtube.com/watch?v=FqGCEuVeWdY)). Textul este alb cald sau fildeș (#F8F4E7, #EAE6DD, valorile #FFFFFF), cu gri rece pentru secundar (#CBD1D9, #B7C6D5) și kaki-auriu pentru etichetele de câmp (#C6B38B–#D7C396) [M]. Un singur auriu pal marchează tot ce e activ, umplut sau selectat: iconița activă din șină #F0E5A5–#F7EBAD, umplerea slider-ului #F8E9A6, bara de nivel #FFF4AA [M], iar datele clientului 3.8 confirmă culoarea ca **`HighlightColor = f7eba6`** [S] ([commonparam.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/common_param/commonparam.json)). Pentru gheață, clientul are deja o paletă oficială: elementul Glacio folosește **#41AEFB** ca bază, **#5BE2FA** ca variantă luminoasă, **#94BBDB** pentru linii, #7CB7FF pentru efecte și **#D3D8FF** pentru linii luminoase [S] ([elementinfo.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/element_info/elementinfo.json)). Culorile saturate sunt rezervate sensului: violetul de raritate #C45AFB, roșul badge-urilor #E83848–#F23B4D, galbenul distanței #FACF42 [M], iar culorile de pericol din date sunt #E2524C și #DAB244 [S] ([commonparam.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/common_param/commonparam.json)). Presa chineză rezumă imaginea drept „rece, cu saturație scăzută” [S] ([Jiemian](https://www.jiemian.com/article/7707900.html)).

| Token [P] | Hex | Rol | Proveniență |
|---|---|---|---|
| `abyss` | #061518 | partea de sus a benzii și a scrimului | [M] Terminal |
| `plate` | #0B1518 | placa de sub text, la 88–92% | [M] Terminal |
| `slate` / `slateHi` | #182028 / #202838 | rând inactiv / rând selectat | [M] listă |
| `navyTop` / `navyMid` | #1A222E / #30405A | „scena” din antetul panourilor | [M] Resonator |
| `fog` | #90BECF → #DFEEF2 | ceața de orizont, doar ca lumină de fundal, niciodată text | [M] Resonator |
| `hair` / `hairStrong` | #384653 / #5D6F75 | linie de 1 px / bordura pastilelor și rama panoului | [M] listă, Map |
| `ruleWarm` | #675B3F | linia caldă de sub zona ceasului | [M] Terminal |
| `ink0` / `ink1` | #FFFFFF / #F8F4E7 | valori și etichete / text principal | [M] |
| `ivory` | #EAE6DD | glife, etichete de grilă | [M] |
| `ink2` / `inkBody` | #CBD1D9 / #DAEDF9 | text secundar / text lung | [M] |
| `khaki` | #C6B38B | etichete de câmp | [M] |
| `inkMuted` | #6C7A8C | doar text ≥18 px sau decorativ | [M] |
| `gold` | #F7EBA6 | selecție, activ, umplere | [S] `HighlightColor`, [M] |
| `goldText` / `goldEdge` / `goldFill` | #FFF8CE / #C2C6B2 / #FFF4AA | text selectat / ramă de selecție / bare de progres | [M] |
| `glacio` / `glacioBright` | #41AEFB / #5BE2FA | accent de gheață rar / franjuri, sclipiri | [S] elementinfo |
| `glacioLine` / `glacioHi` | #94BBDB / #D3D8FF | arce de orbită / rama Fresnel | [S] elementinfo |
| `swoosh` | #9BE7EB | semilune cyan în jurul cifrelor | [M] Data Bank |
| `frost` | #DDF8FF | filamente de frost, 10–22% alfa | [P] |
| `dissolve` | #E1ECFF | margine de dizolvare | [S] material UI |
| `badge` | #E83848, ramă #EDDFE0 | badge romb | [M] |
| `danger` / `warn` | #E2524C / #DAB244 | critic / avertisment, mereu cu glifă și cuvânt | [S] commonparam |
| `tier3` / `tier4` / `tier5` | #F6FFFC / #F0DBFF / #FFF5DD | nuanțe de prioritate pentru notificări | [S] gachaeffectconfig, conversie liniar→sRGB |

Proporțiile [P] sunt ~70% baze, ~20% tonuri medii (slate, navy, linii), ~8% lumină (fildeș, alb, rame cyan) și cel mult 2% auriu. Din [Theme.qml](../common/Theme.qml) dispar gri-urile neutre #07080d, #0b0d14, #11141c, #1a1e28, textele #eef0f5, #a3a9b8, #7a8296, accentul #7cc8d4 și variantele „aurora”, „amethyst”, „ember”. Accentul extras din wallpaper poate rămâne doar ca tentă a ceții de fundal, niciodată ca culoare de selecție, pentru că auriul este semnătura.

### Selecția se face cu ramă de 2 px și text auriu, fără umplere

Pe o listă selectabilă, elementul inactiv are fond #182028 translucid, contur de 1 px #384653 și text #CFD8E5; cel selectat primește o ramă de 2–3 px kaki pal **#C2C6B2**, text galben pal **#FFF8CE** și un marcaj-undă `-|•|-` în afara marginii stângi, în timp ce elementele neselectate arată acolo un mic `▶`; nu există glow și nici umplere colorată [M] ([YouTube, 0:45](https://www.youtube.com/watch?v=FqGCEuVeWdY)). Numărând cadru cu cadru (30 fps), rama elementului vechi scade de la 209 la 145 luminanță cu ~67 ms înainte de schimbare, schimbarea însăși durează un cadru, textul nou mai crește în luminozitate ~150 ms, marcajul clipește o dată la ~+50 ms, iar elementul vechi păstrează un afterglow de ~180 ms [M]. În Settings, hover-ul este un contur de 2 px #85837F–#9A8C70, iar tabul activ din șină primește iconiță aurie #F0E5A5–#F7EBAD, un grup de 2×2 puncte deasupra și un **filament de lumină** vertical, ușor ondulat, lung de ~200 px, cu franjuri portocaliu și teal, care se stinge la ambele capete [M] ([f_3.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_3.png); [decupaje](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/crops1.png)). Butoanele dezactivate au fond #576063–#626C6F și text #AFB9BC [M]. Componenta de selecție a motorului (LGUI) definește culori și sprite-uri per stare, cu cross-fade pe o durată și chiar câte o secvență pe stare [S] ([UUISelectableComponent.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/UnrealEngine/UUISelectableComponent.cs)).

| Stare | SparkFrost 0.3 [P] | Timp |
|---|---|---|
| Inactiv | placă #0B1518 la 0,88, contur 1 px #384653, etichetă #FFFFFF, valoare #C3CCCA | — |
| Hover | contur 1 px #9A8C70, voal alb +4%, lumină radială sub cursor cu rază de 100 px, +8% alfa | 120 ms OutCubic la intrare, 180 ms afterglow la ieșire |
| Apăsat | rama scade la 70%, apoi selecția se aplică dintr-odată | 67–80 ms |
| Selectat | ramă 2 px #C2C6B2, text #FFF8CE, marcaj `-|•|-` de 12×8 px la 8 px în stânga | schimbare instant, textul mai crește 150 ms, marcajul clipește la +50 ms |
| Tab activ în șină | iconiță #F7EBA6, filament 2×72 px, puncte 2×2 de 2 px | filamentul alunecă 300 ms InOutCubic |
| Focus de tastatură | ramă 2 px #F7EBA6 și marcaj, fără umplere | 120 ms OutCubic |
| Dezactivat | fond #576063 la 0,6, text #AFB9BC | — |

### Zece semne pe care o bară cu insule nu le are

Motivele sunt puține, subțiri și cu contrast mic [M]. Liniile fine de 1–2 px traversează ecranul, se termină în puncte sau cotesc cu rază mare (linia de sus a Terminalului coboară în curbă lângă X); colțurile au markeri `⁚` #A5B6C1; marginea stângă poartă o linie punctată cu puncte de 2–3 px la ~8 px; notificările sunt romburi roșii rotunjite de ~12 px cu ramă albă, niciodată cercuri; steaua în patru colțuri apare în X-ul de închidere (41–42 px), în nodurile Resonance Chain, în stelele de raritate și în sclipiri, alături de arce de orbită și semilune cyan; colțurile din dreapta jos au microtext, un „User ID” și mici coduri de bare la ~40% opacitate; sloturile au numerale „01 02 03” ([f_0.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_0.5.png); [f_26.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_26.5.png); [YouTube, 1:33](https://www.youtube.com/watch?v=FqGCEuVeWdY)). Iconurile sunt glife pline, fildeș, cu mici decupaje, construite din piese geometrice cu unghiuri ascuțite, fără plăci în spate; o analiză notează că sunt ceva mai greu de recunoscut decât iconurile simple [S] ([GameRes](https://www.gameres.com/910184.html)). Marca Tacet, cu forma ei de „diagramă a unei unde sonore” [S] ([Danbooru](https://danbooru.donmai.us/wiki_pages/tacet_mark_(wuthering_waves))), apare în artă, nu în chrome, iar unda revine în UI doar ca marcajul de selecție.

| Trăsătură | Bara cu insule (SparkFrost 0.2.0, din cod) | Wuthering Waves 3.8 | SparkFrost 0.3 [P] |
|---|---|---|---|
| Structură | trei insule care plutesc la 8 px sub marginea de sus, pe o linie de rezonanță | panouri de la margine la margine peste lume blurată; bandă de utilitare cu o linie [M] | bandă de 40 px lipită de marginea de sus, linie de 1 px dedesubt |
| Forme | colțuri tăiate de 7–12 px, raze de 6–16 px | plăci pătrate, capsule doar la butoane și pastile, cercuri la avatare [M] | plăci 0–4 px, capsule, romburi, cercuri de 32 px |
| Linii | hairline de 8–14% alb ca bordură | linii care traversează, se termină în puncte, cotesc larg [M] | linia barei coboară în rama panoului printr-o curbă de 16 px și se termină în puncte de 3 px |
| Iconuri | glife în cipuri cu fundal la hover | glife fildeș fără plăci [M] | glife pline de 18–20 px, fără fundal |
| Selecție | accent plin (ziua curentă e un cerc umplut) | ramă 2 px, text auriu, marcaj; fără umplere și fără glow [M] | idem |
| Badge | — | romb roșu ~12 px cu ramă albă [M] | romb de 9–10 px #E83848, ramă 1 px #EDDFE0 |
| Accent | turcoaz #7cc8d4 sau din wallpaper | auriu pal unic, cyan rar [S/M] | #F7EBA6 + paleta Glacio |
| Decor | stele în patru colțuri pe constelație (bune, se păstrează) | stele cu brațe concave, orbite, semilune, filament, `⁚`, microtext, 01 02 [M] | toate, dozate |
| Tipografie | IBM Plex Sans 12–15 px | sans umanist medium, mare [M] | M PLUS 2, 15 px în rânduri |
| Lumină | o rază de 16% la 5–12 s | filament, flare, benzi de flux, inele, dizolvări [S] | stiva de straturi din secțiunea despre gheață |

### Lizibilitatea vine din plăci de 82–85% negru, iar SparkFrost are 57%

Jocul face textul lizibil prin bugetarea contrastului. Rândurile din Settings sunt plăci negre cu opacitate de **0,79–0,88** (de cele mai multe ori 0,82–0,85) sub text #FFFFFF, antetele de secțiune sunt voaluri albe de 0,08–0,13, panourile de pe scenă întunecă fundalul cu doar 25–30% și numai acolo unde arta e deja calmă și închisă, iar textul HUD fără placă e alb pur cu o umbră slabă de 2 px spre dreapta jos, fără contur [M] ([f_3.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_3.png); [f_18.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_18.5.png); [f_55.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_55.png)). Textul secundar nu coboară sub #A7B5BF [M]. Unde jocul greșește, criticii observă simboluri „prea mici” și raritate codificată doar prin culoare [S] ([Pro Game Guides](https://progameguides.com/wuthering-waves/wuthering-waves-isnt-colorblind-friendly-and-kuro-needs-to-fix-it-as-soon-as-possible/)). WCAG cere 4,5:1 pentru text normal și 3:1 pentru text mare (≥24 px, sau ≥18,7 px bold) [S] ([W3C 1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)) și 3:1 pentru marginile componentelor [S] ([W3C 1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)).

În SparkFrost 0.2.0, opacitatea sticlei este `max(0.1, 0.96 − transparency/100 × 0.86)`, iar transparența implicită 45 dă **0,573**; partea de sus a plăcii urcă spre #57687F la ~0,54, adică exact unde stă antetul panoului ([Theme.qml](../common/Theme.qml); [Settings.qml](../common/Settings.qml); [crystal.frag](../shaders/crystal.frag)). Numele zilelor din calendar sunt la 12 px în #7a8296 ([CalendarPanel.qml](../panels/CalendarPanel.qml)). Când sub panou stă o fereastră albă (un browser, de exemplu) și blur-ul are `brightness` 1, valoarea implicită în Hyprland 0.57.2 [S] ([ConfigValues.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/config/values/ConfigValues.cpp)), contrastul se prăbușește (calcul, compunere aproximată în sRGB):

| Text | Placa 0.2.0 (#11141c la 0,573) peste alb | Sus pe placa 0.2.0 (#57687F la 0,54) peste alb | Placa propusă (#0B1518 la 0,90) peste alb | Placa propusă, opacă |
|---|---|---|---|---|
| Principal | #eef0f5 → 3,9:1 ✗ | 2,0:1 ✗ | #F8F4E7 → 12,9:1 ✓ | 16,8:1 |
| Secundar | #a3a9b8 → 1,9:1 ✗ | — | #CBD1D9 → 9,2:1 ✓ | 12,0:1 |
| Terțiar / kaki | #7a8296 → 1,1:1 ✗ | — | #C6B38B → 6,9:1 ✓ | 9,0:1 |
| Estompat | — | — | #6C7A8C → 3,2:1 (doar ≥24 px) | 4,2:1 |

Regulile care rezultă [P] sunt simple: orice text stă pe o placă de cel puțin 0,88, indiferent de setarea „transparență”, care de acum înainte se aplică doar zonelor fără text (banda barei, rama, scena din antet); nimic sub 13 px; textul estompat doar la ≥24 px sau decorativ; efectele (sclipiri, vârfuri de sweep, stele) sunt mascate din dreptunghiurile de text prin până la 8 dreptunghiuri trimise shaderului ca `vec4`; acolo unde textul trebuie totuși să stea peste un efect, primește un halo static #02060C la 0,5–0,7 cu blur de 2–4 px; fără aberație cromatică pe text, niciodată. Un mod „contrast ridicat” face plăcile opace, oprește particulele și pune rama la 100%, după modelul „Increased Contrast” de la Apple [S] ([WWDC25](https://developer.apple.com/videos/play/wwdc2025/219/)).

## Mișcarea e o mașină de stări pe OutCubic, cu 300 ms ca unitate de bază

Clientul 3.8 are **1.624 de view-uri** și toate trec prin aceeași mașină de stări: **Start** la deschidere, **AutoLoop** cât timp stau deschise, **HideView/ShowView** când sunt acoperite sau descoperite de alt view și **Close** la închidere, fiecare fiind o secvență LevelSequence separată [S] ([uishow.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/ui/uishow.json); [UiViewBase.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Ui/UiViewBase.cs); [UiBehaviorLevelSequence.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Ui/UiBehaviorLevelSequence.cs)). Deschiderea unui meniu mare face patru lucruri deodată: oprește timpul lumii (`TimeDilation` 0 la 664 de view-uri), împinge un filtru audio peste mixul lumii, pornește un SFX de deschidere și blurează tot ce e sub view-ul nou [S] ([uishow.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/ui/uishow.json); [UiBehaviourUiBlur.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Ui/UiBehaviourUiBlur.cs); [UiBehaviorAudio.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/UiBehaviorAudio.cs)). Intrările Terminalului, Inventory, Settings, Quests, Resonator și Convene se pot sări: orice tastă sau clic duce secvența Start direct la final, iar clicurile sunt blocate cât rulează o secvență [S] ([UiViewBase.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Ui/UiViewBase.cs)). Aceleași meniuri folosesc un blocaj al randării lumii legat de secvență (`SeqLock`), iar 995 de view-uri îngheață cadrul lumii din spate (`Default`): jocul nu plătește pentru o lume pe care n-o vezi [S] ([EViewLockWorldRenderType.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/EViewLockWorldRenderType.cs)); cel mai probabil, lumea rămâne vie cât durează deschiderea și se îngheață după [E]. Cea mai mare parte a mișcării stă în secvențe binare (839 + 584 + 421 de apeluri de secvență, față de ~65 de tween-uri în cod), așa că duratele exacte ale lui Start și Close nu se pot citi; cifrele de mai jos vin din tween-urile, pragurile și tabelele care se pot citi [S] ([wuwa_c-script @3.8](https://github.com/SphinX2k6/wuwa_c-script/tree/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game)).

### Tokenii de timp și curbele clientului 3.8

În codul clientului, **OutCubic** apare de 40 de ori, Linear de 24, InOutSine de 13, curbe custom de 12, InOutCubic de 8 și OutQuad de 6; restul sunt apariții izolate [S] ([wuwa_c-script @3.8](https://github.com/SphinX2k6/wuwa_c-script/tree/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game)). Tween-urile generice ale clientului pornesc implicit pe OutCubic [S] ([LguiFloatTween.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/LguiFloatTween.cs)), iar biblioteca LGUI folosește implicit 0,5 s și OutCubic [S] ([LGUI LexWidget.h](https://github.com/liufei2008/LGUI/blob/d58535dc2b98b071854a55b47339508eac3d4e81/Source/LGUI/Public/Core/Components/LexWidget.h)). Întârzierile literale din fișierele de UI se adună pe câteva valori: 2000 ms de 21 de ori, 500 de 18, 1000 de 18, 100 de 12, 3000 de 11, 300 de 9, 200 de 8, 50 de 7 [S]. SparkFrost 0.2.0 are 160, 200, 400 și 50 ms pe o singură curbă Bezier [0.22, 1, 0.36, 1] ([Theme.qml](../common/Theme.qml)); trecerea pe tokenii jocului și pe `Easing.OutCubic`, `Easing.InOutCubic` și `Easing.InOutSine` ale Qt dă aceeași familie de mișcare ca jocul.

| Token | Unde îl folosește jocul [S] | Folosire în SparkFrost [P] | Curbă Qt |
|---|---|---|---|
| 50 ms | micro-întârzieri | decalaj între elemente de grilă, clipirea marcajului | — |
| 100 ms | intervalul dintre nodurile Resonance Chain (`role_reson_animation_interval`) | decalaj la dezvăluiri importante (benzile EQ, discurile) | — |
| 200 ms | întârzieri de level-up, drag de Echo | voalul de fundal, hover, apăsare, comutatoare | OutCubic |
| 300 ms | carusel de pagini InOutCubic, expandare 0,3 s OutCubic, prag între clicuri | glisări, intrări, marcajul de selecție | InOutCubic / OutCubic |
| 500 ms | LGUI implicit, `ScrollTo`, recentrare, vălul de teleport | mișcări de panou, bare, flare-uri | OutCubic |
| 1000 ms | count-up-uri și umpleri de 1 s OutCubic | umplerea metrilor la deschidere | OutCubic |
| 2000 ms | `LevelUpAnimationLength`, scor de explorare 2 s OutQuad | momente „recompensă” (testul de viteză) | OutQuad |
| 3000 ms | toast implicit, `into_bag_show_time` | toast-uri, mențineri | Linear |

### Taburile taie ieșirea și animă doar intrarea

Un tab are trei intrări și nicio ieșire: `Start` când se deschide odată cu părintele, `Sle` când e ales din bara de taburi, `ShowView` când revii dintr-un view copil, iar `Hide` doar oprește secvența curentă, adică o tăietură instantă [S] ([UiTabSequence.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/UiTabSequence.cs)). Există variante direcționale (`SwitchL`/`SwitchR`, `SwitchLeft`/`SwitchRight`), caruselele de pagini alunecă **300 ms InOutCubic**, iar ecranul Resonator ignoră un clic nou pe tab dacă au trecut mai puțin de **300 ms** de la ultimul (`panel_interval_time`) [S] ([GuideTutorialView.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/GuideTutorialView.cs); [RoleRootView.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Module/RoleUi/RoleRootView.cs)). Nodurile din arborele de quest-uri se expandează în 0,3 s OutCubic și se recentrează în 0,5 s [S] ([QuestTreeSeriesNodeItem.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/QuestTreeSeriesNodeItem.cs)); valorile de recompensă urcă în 1 s OutCubic, scorurile în 2 s OutQuad [S] ([RewardItem.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Module/VillageInfr/RewardItem.cs)); `ScrollTo` are implicit o animație de 0,5 s [S] ([UIScrollView.h](https://github.com/liufei2008/LGUI/blob/d58535dc2b98b071854a55b47339508eac3d4e81/Source/LGUI/Public/Interaction/UIScrollView.h)); descrierea din playerul de muzică derulează liniar cu 30 de unități pe secundă [S] ([MotorcycleMusicPlayerView.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/MotorcycleMusicPlayerView.cs)). Apăsarea lungă pornește la 250 ms și accelerează la 2,5 s și 5 s, cu tick-uri sonore la cel puțin 30 ms [S] ([longpressconfig.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/longpress_config/longpressconfig.json)), un model bun pentru scroll-ul de volum și luminozitate. Video-urile disponibile sunt editate cu tăieturi, deci deschiderea Terminalului nu s-a putut număra; estimarea este voal și blur în ~200 ms, coloana stângă care vine ~40 px din stânga, grila care urcă ~20 px cu fade, totul în 300–350 ms ease-out cubic, cu decalaje de 30–40 ms [E] ([nota de referință, YouTube 4:21](https://www.youtube.com/watch?v=EdVDC4iZrP8)).

### Semnăturile: culoarea care se scurge la 50–66%, vălul de 500/300 ms și flare-urile

Convene este un ritual în două trepte: un gest în care lumina trece de la alb la culoarea rarității între **50% și 66%** din gest (`ChangeColorProcess` 0,5, `CompleteChangeColorProcess` 0,66), cu cinematicul pornit la 99%, apoi o dezvăluire per obiect cu explozii albe, violet sau aurii și un flash de cameră [S] ([gachaeffectconfig.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/gacha/gachaeffectconfig.json); [DrawMainView.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/DrawMainView.cs)); culorile finale sunt, după conversia liniar→sRGB, #F6FFFC (3★), #F0DBFF (4★) și #FFF5DD (5★), adică nuanțe de lumină albă, nu culori saturate. Toast-urile durează 3 s implicit, 5 s cele importante, 1 s un mic sfat, cu cel mult 3 stivuite în zona plutitoare [S] ([genericprompttypes.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/generic_tips/genericprompttypes.json)), iar pop-up-urile de obiecte noi așteaptă **260 ms** după închiderea celui precedent [S] ([ItemController.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/CSharpScript/Game/Module/Item/ItemController.cs)). Teleportul prin „ceață albă” se extinde în 0,5 s și se strânge în 0,3 s [S] ([teleporttransitionconfig.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/TeleportTransitionConfig/teleporttransitionconfig.json)), iar level-up-ul are o animație de 2000 ms [S] ([commonparam.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/common_param/commonparam.json)).

Efectele din scenele UI vin dintr-o familie mică de materiale: **Flare, Glow, Ray, Liudong** (benzi de flux), **kuosan** (inele care se lărgesc), Ring, Trail, SpLine și dizolvări `Trans_*`, printre care **Trans_Ice** [S] ([UI_Scene materials, dump 1.0](https://github.com/Escartem/WutheringWavesTextures/tree/fad29d018a809d866381bb45d03694fceebb0fd8/Game/Aki/Effect/Materials/Inst/UI_Scene)). Toate se mișcă încet: deplasări de textură de **0,002–0,3 UV/s**, flow-map la 0,15, straturi de stele la 0,005–0,1 UV/s; harta folosește pentru stele 0,1 UV/s față de 0,005 pentru masca lor, un parallax de 20:1, pe fundal #000F1A cu puncte #FFE99A [S] ([MI_UIMap_Inst](https://github.com/Escartem/WutheringWavesTextures/blob/fad29d018a809d866381bb45d03694fceebb0fd8/Game/Aki/UI/UIResources/UiWorldMap/Materials/MI_UIMap_Inst.props.txt)); marginile de dizolvare sunt alb rece #E1ECFF sau albastru HDR. Textura `T_Flare_10001` este o **stea în patru colțuri cu brațe concave, „ciupite”**: brațele ajung la 0,8 din jumătatea mărimii, miezul are o rază de ~L/5, iar lățimea brațului la jumătatea lungimii este ~L/10; varianta de „rezonanță” `T_Flare_10003` are brațele verticale de două ori mai lungi decât cele orizontale și un inel subțire la 0,56 din jumătatea mărimii; mai există o scânteie ca un ciob de sticlă (`T_Spark_011`) și un inel cromatic (`T_Ring_004`) [S] ([Effect/Texture/Flare](https://github.com/Escartem/WutheringWavesTextures/tree/fad29d018a809d866381bb45d03694fceebb0fd8/Game/Aki/Effect/Texture/Flare)). Aceste valori vin din dump-ul 1.0 (mai 2024); materialele 3.x nu au fost accesibile.

### Sunetul: netezire 0,3 pe actualizare, bătăi pe niveluri, atenuare sub meniu

Jocul are infrastructură reală de reacție la sunet. Un analizor de spectru Wwise alimentează bare de vizualizare, fiecare netezită cu `height = Lerp(height, OriginalHeight × band[i], 0.3)` la fiecare callback [S] ([InfoDisplayTypeFourView.cs](https://github.com/SphinX2k6/wuwa_c-script/blob/f3aec2cbd81b31b7d23f970ef2627a6d8842fdbc/Aki.Game/InfoDisplayTypeFourView.cs)); un tabel de bătăi muzicale distinge BigBeat, MiddleBeat și SmallBeat pe fiecare piesă [S] ([musicbeattype.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/MusicBeatType/musicbeattype.json)); 42 de view-uri au buclă de muzică de meniu, iar deschiderea unui meniu împinge filtrul audio `ui_normal` peste lume [S] ([uishow.json](https://github.com/Arikatsu/WutheringWaves_Data/blob/a96f6c6e87717d528a340de37374d9fc5a5ba563/BinData/ui/uishow.json)). Emblema ecranului de încărcare, `MI_XinHen_UI`, este un material de undă sonoră: două straturi de zgomot cu intensitățile 0,319 și 0,233, viteză 0,1, tiling 2, culoare #CBD7D7 [S] ([MI_XinHen_UI](https://github.com/Escartem/WutheringWavesTextures/blob/fad29d018a809d866381bb45d03694fceebb0fd8/Game/Aki/UI/Module/Loading/View/UI_XinHen/MI_XinHen_UI.props.txt)). Netezirea de 0,3 pe actualizare înseamnă o constantă de timp de ~47 ms la 60 Hz și ~93 ms la 30 Hz (calcul: τ = −Δt / ln 0,7); ca SparkFrost să aibă aceeași senzație indiferent de rata fluxului (cava merge la 60 de cadre, puntea Ryoku la ~30), coeficientul devine `α = 1 − 0.7^(Δt / 16.7 ms)` [P]. Astăzi, [Ambience.qml](../common/Ambience.qml) folosește 0,45 pentru energie, 0,06 pentru media lentă și un puls de 700 ms OutCubic pe bătăi detectate la cel puțin 220 ms distanță; structura e bună și rămâne, cu netezirea jocului și două niveluri de bătaie [P]: o bătaie mare (energia peste 1,6× media lentă) aprinde un flare în patru colțuri pe mărgeaua centrală a barei, o bătaie mică (1,3×) face să sclipească stelele constelației. Când un panou e deschis, vizualurile reactive din bară scad la 40% și la jumătate de viteză, oglinda vizuală a filtrului `ui_normal` [P].

### Coregrafia propusă pentru SparkFrost

Panourile dropdown din 0.2.0 au doar un fade cu o glisare de 8 px (400 ms la intrare, 160 ms la ieșire), pe firul GUI ([PanelHost.qml](../panels/PanelHost.qml)); steaua care înflorește și rândurile în cascadă există doar în fereastra de setări ([SettingsCard.qml](../settings/SettingsCard.qml)), iar singurul efect de lumină este raza plăcii ([Crystal.qml](../common/Crystal.qml)). Coregrafia de mai jos [P] aplică mașina de stări a jocului fiecărui panou: Start se poate sări cu orice tastă sau clic, un al doilea clic în mai puțin de 300 ms e ignorat, iar AutoLoop pornește abia după ce Start s-a terminat, ca mișcarea de repaus să nu se lupte cu intrarea. Toate mișcările continue sunt Animator-e (secțiunea despre performanță explică de ce).

| t (ms) | Element | Ce se întâmplă [P] | Durată, curbă | Driver Qt |
|---|---|---|---|---|
| 0 | glifa din bară | devine aurie; mărgeaua de lumină de pe linia barei se aprinde sub ea | 120 ms OutCubic | `OpacityAnimator` |
| 0 | rama | linia barei „curge” în jos și desenează conturul panoului (uniform `reveal` 0→1) | 300 ms InOutCubic | `UniformAnimator` |
| 40 | placa | opacitate 0→1, y −8→0 px | 200 / 300 ms OutCubic | `OpacityAnimator`, `YAnimator` |
| 60 | flare | stea în patru colțuri în punctul de ancorare: urcă 80 ms, se stinge 500 ms | 80 + 500 ms OutCubic | `UniformAnimator` |
| 80 | titlu | glifa în patru romburi și titlul vin din x −24 px | 300 ms OutCubic | `XAnimator`, `OpacityAnimator` |
| 120 + 40·i | rânduri (cel mult 8) | y +12→0 px, opacitate 0→1; decalaj total ≤300 ms | 300 ms OutCubic | `YAnimator`, `OpacityAnimator` |
| 150 | frost | crește din colțuri și muchii (`growth` 0→1), apoi layer-ul se îngheață | 1400 ms OutCubic | `UniformAnimator` |
| 200 | cifre | count-up la procente și temperaturi | 500 ms OutCubic | `NumberAnimation` scurt |
| 300 | metri | umplere 0→valoare | 1000 ms OutCubic | `UniformAnimator` |
| 450 | rim runners | două puncte de lumină pornesc din ancoră în sensuri opuse pe contur | 1000 ms InOutCubic | `UniformAnimator` |
| ≥600 | AutoLoop | sclipiri pe fațete la 4–8 s, sweep la 12–40 s ±30%, raze lente | ceas ambiental de 15–20 fps | `Timer` + explozii |
| close | tot | conținut 1→0 în 120 ms, rama `reveal` 1→0 și placa 1→0 în 200 ms, fără decalaj | ≤250 ms InCubic | Animator-e |

Restul momentelor completează inventarul; azi există un singur efect de lumină, după acest plan există optsprezece momente distincte, toate legate de o intenție a utilizatorului sau de muzică.

| Moment | Ce se vede [P] | Timp, curbă | Driver |
|---|---|---|---|
| Schimbare de panou deschis | conținutul vechi dispare instant, cel nou intră din direcția de mers (±20 px), ca `Sle` | 250 ms OutCubic | Animator-e |
| Tab sau secțiune în șină | filamentul alunecă, conținutul vechi e tăiat, cel nou vine ±20 px după index, marcajul clipește la +50 ms | 300 ms InOutCubic; 250 ms OutCubic | Animator-e |
| Hover pe rând | ramă 1 px #9A8C70, voal +4%, lumină radială sub cursor | 120 ms intrare, 180 ms afterglow | `OpacityAnimator` |
| Apăsare | rama scade la 70%, apoi selecția se aplică | 67–80 ms | `OpacityAnimator` |
| Comutator (Wi-Fi, DND, mod joc) | glifa devine aurie, apare marcajul-romb, o sclipire mică | 200 ms OutCubic; 80 + 500 ms | Animator-e |
| Slider | umplerea urmează mâna; la eliberare valoarea se așază | 200 ms OutCubic | — |
| Schimbare de workspace | mărgeaua aleargă pe linie de la vechiul la noul workspace, steaua nouă înflorește, orbita se rotește 90° | 300 ms InOutCubic; 80 + 500 ms; 600 ms OutCubic | `UniformAnimator`, `RotationAnimator` scurt |
| Notificare | sclipire albă, apoi tenta de prioritate (`tier3/4/5`) se scurge între 50% și 66% din intrare, apoi flare; romb roșu pe clopoțel | intrare 500 ms; toast 3 s (5 s important); ≤3 stivuite; 260 ms între ele | Animator-e |
| Piesă nouă | coperta face cross-fade, titlul derulează cu 30 px/s cu pauză de 1 s la capete, un inel kuosan pornește din glifa de redare | 300 ms; liniar; 700 ms OutCubic | `XAnimator`, `UniformAnimator` |
| Bătaie mare / mică | flare pe mărgeaua centrală / sclipire de stele | 80 + 500 ms / 300 ms | `UniformAnimator` |
| Test de viteză | count-up de „scor”, apoi tenta de raritate după rezultat (peste 500 Mb/s: #FFF5DD) | 2000 ms OutQuad | `NumberAnimation`, `UniformAnimator` |
| Preset EQ | cele 10 benzi se mută una după alta, de la stânga la dreapta | 300 ms OutCubic, decalaj 40 ms | `UniformAnimator` |
| Zi nouă, vreme nouă | dizolvare Trans_Ice pe celula schimbată, cu margine #E1ECFF | 500 ms OutCubic | `UniformAnimator` |
| Setări deschise | ca Terminalul: scrim 200 ms, șina vine 40 px din stânga, conținutul urcă 20 px, rândurile cu decalaj de 30–40 ms | ≤350 ms + decalaj | Animator-e |
| Ambient | stelele constelației sclipesc, filamentul tremură (0,92–1,0), sclipiri rare | 15–20 fps; explozii ≤1,4 s | `Timer` + Animator-e |

## Gheața se vede pe muchii și în timp, nu pe fața panoului

Sticla jocului nu e lucioasă: lumea e blurată cu σ≈10–12 px la 1080p [E], întunecată de un gradient rece mai dens sus, rândurile stau pe plăci de ~83% negru, panourile de pe scenă sunt tente navy de 25–30%, iar antetele sunt voaluri albe de 8–12%; pe plăci nu există reflexii, bizouri sau zgomot [M] ([f_3.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_3.png); [f_18.5.png](/tmp/claude-0/s/206106568665/scratchpad/wuwa_measure/f_18.5.png)). Lumina jocului trăiește altundeva: în filamentul de lângă tabul activ, în flare-urile în patru colțuri, în benzile de flux, în inelele kuosan și în dizolvările Trans_Ice [S] ([UI_Scene materials](https://github.com/Escartem/WutheringWavesTextures/tree/fad29d018a809d866381bb45d03694fceebb0fd8/Game/Aki/Effect/Materials/Inst/UI_Scene)). Asta dizolvă aparentul conflict dintre „efecte vizibile” și „panouri lizibile”: fața panoului rămâne întunecată și calmă, iar gheața se desenează pe muchii, în rame, în zonele fără text și în timp, la deschidere, la hover și pe bătăi. Placa 0.2.0 desenează doar un gradient, un hairline, o ramă de 1 px la 0,42 alfa, grain de ±1,7% și raza ocazională de 16% ([crystal.frag](../shaders/crystal.frag)); pe sticla de 57% toate acestea se pierd în fundal. Pe o placă de 88%, aceleași rame devin cele mai luminoase lucruri de pe ecran.

### Fizica dă regulile: 1,8% reflexie frontală, muchii aproape oglindă, culoare după grosime

Gheața are indicele de refracție ~1,31 (de la ~1,306 în roșu la ~1,317 în albastru) [S] ([HyperPhysics](https://hyperphysics.gsu.edu/hbase/atmos/halo22.html)); de aici rezultă o reflexie frontală de ~1,8% și un unghi critic de ~49,8° (calcul), deci fețele sunt aproape transparente, muchiile se apropie de oglindă la unghiuri razante, iar lumina prinsă prin reflexie totală internă iese pe muchii, fisuri și bule. Dispersia relativă este de doar ~0,8% (calcul), așa că orice franj cromatic e o stilizare și trebuie să rămână sub 1 px. Culoarea vine din grosime: gheața absoarbe roșul printr-un overton al vibrației O–H, iar albastrul apare doar pe un drum lung [S] ([USGS](https://www.usgs.gov/faqs/why-glacier-ice-blue)); zăpada și gheața cu bule sunt albe pentru că bulele și granițele dintre grăunți împrăștie toate lungimile de undă la fel [S] ([Alaska Science Forum](https://www.gi.alaska.edu/alaska-science-forum/blue-snow-and-ice)). Frost-ul se depune direct din vapori, pornește din zgârieturi, praf și muchii, crește cel mai repede la vârfuri și se ramifică pe direcțiile hexagonale [S] ([Atmospheric Optics](https://atoptics.co.uk/fz367.htm)). Jocurile falsifică volumul cu până la trei straturi interioare în parallax și o ramă Fresnel [S] ([Unity Shader Graph](https://docs.unity3d.com/Packages/com.unity.shadergraph@14.0/manual/Shader-Graph-Sample-Production-Ready-Misc.html)), sclipirile trebuie să fie „rare și foarte luminoase” [S] ([Alan Zucconi despre Journey](https://www.alanzucconi.com/2019/10/08/journey-sand-shader-5/)), iar shaderele anime desenează conturul ca linie explicită, „nu ca Fresnel” [S] ([analiza shaderului Genshin](https://juejin.cn/post/7206577654933569596)). Apple adaugă trei idei utile: lumina „călătorește în jurul materialului, definindu-i silueta”, sticla mai mare se comportă ca un material mai gros, cu umbre mai adânci, iar la interacțiune materialul „se luminează din interior” [S] ([WWDC25 „Meet Liquid Glass”](https://developer.apple.com/videos/play/wwdc2025/219/)).

Regulile [P] decurg direct: fața plăcii arată placa întunecată, iar rama și bizoul sunt de 10–30 de ori mai luminoase; fisurile și bulele se desenează mai luminoase decât corpul, nu mai întunecate; elementele subțiri (bara, pastilele) rămân sticlă rece aproape neutră, panourile mari primesc un corp teal mai adânc, iar partea de jos a unui panou e puțin mai albastră decât cea de sus; frost-ul e alb desaturat #DDF8FF la 10–22% alfa, gheața clară e teal saturat cu reflexii tăioase; franjurile cromatice au ±0,5–0,8 px și stau doar pe ramă; frost-ul pornește din colțuri și muchii, se ramifică la 60°, crește o dată și se oprește. Hyprland nu permite refracția desktopului, pentru că aplicația nu primește pixelii din spate; se pot „lentila” doar straturi desenate de SparkFrost (stele, ceață, interior de cristal), cu deplasări după Snell lângă ramă.

### Stiva de straturi și grosimea după mărime

Fiecare panou se compune din straturi ieftine, ordonate de la spate la față; ce nu se mișcă se coace o dată într-un layer, ce se mișcă rulează doar în explozii. Bara e „subțire” (bizou de 3–4 px, corp aproape neutru, ramă tăioasă), panourile sunt „groase” (bizou de 10–14 px, corp mai adânc, umbră interioară și Fresnel mai puternice), după regula Apple a grosimii proporționale cu mărimea [S] ([WWDC25](https://developer.apple.com/videos/play/wwdc2025/219/)). Costurile sunt estimările din note, în operații ALU pe pixel.

| # | Strat [P] | Valori | ALU/px | Animat? | Strategie |
|---|---|---|---|---|---|
| 0 | blur Hyprland | setările desktopului (secțiunea următoare) | — | nu | `xray` + regiune exactă |
| 1 | corpul plăcii | sus #1A222E la 0,80 → jos #0B1518 la 0,90; sub text minim 0,88 | ~10 | nu | live, ieftin |
| 2 | lumină interioară | elipsă la 30% de sus, rază 60% din panou, +4–8% cyan | ~10 | nu | live |
| 3 | fațete | celule Voronoi de 80–140 px, ±3% luminozitate, cusături de 0,6–1 px la 6–12% | 450–600 | nu | coapte în layer |
| 4 | bizou Fresnel | 10–14 px panouri, 3–4 px bară, F0 = 0,018 | ~40 | nu | live |
| 5 | ramă de 1 px | sus-stânga #D3D8FF la 0,6–0,8 → jos-dreapta 0,15–0,25 | ~20 | nu | live |
| 6 | umbră interioară jos | 8–12 px, 12–18% negru | ~10 | nu | live |
| 7 | franj cromatic | ±0,6 px, doar pe ramă | ~10 | nu | live |
| 8 | grain | ±1–1,5/255, static | ~5 | nu, niciodată | live |
| 9 | frost | edge band, #DDF8FF la 10–22% | 700–800 doar pe muchii | doar cât crește | copt după 1,4 s |
| 10 | sclipiri, sweep, runner | 1–3 sclipiri per panou, sweep la 12–40 s | 20–150 | explozii | `UniformAnimator` |
| 11 | lumină aditivă | stele, filament, mărgele, raze | 30–180 | ambient | ceas de 15–20 fps |
| 12 | umbră exterioară | 18–32 px, 25–35% #02060C | — | nu | doar cu regiune de blur exactă |

### Rețeta 1: placa de gheață cu Fresnel, ramă direcțională și umbră interioară

Rețeta este cea din note (corp, bizou cu Fresnel Schlick pentru gheață, ramă luminată din stânga sus, umbră interioară jos-dreapta, sweep înclinat la ~24°, grain static), cu bizoul mutat într-un uniform și culorile WuWa; varianta originală a trecut prin glslangValidator (GLSL 440 → SPIR-V) și SPIRV-Cross (→ GLSL ES 100, 120, 150), dar nu prin `qsb` 6.12.1 și nu a fost privită pe ecran [S]. Costul este ~100–120 ALU/px; `sdNormal` se poate sări când `depth > bevel + 12` [P].

```glsl
// ice_plate.frag   build: qsb --qt6 -o ice_plate.frag.qsb ice_plate.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4  qt_Matrix;      // offset 0, filled by Qt
    float qt_Opacity;     // offset 64, filled by Qt
    vec2  itemSize;       // px
    float radius;         // 0-4 px: WuWa plates are near-square
    float bevel;          // px: bar 3-4, panels 10-14
    float sweepX;         // px along the sweep axis; -9999 = no sweep
    vec2  lightFrom;      // unit vector to the key light; (-0.6, -0.8) = top-left
    vec4  tintTop;        // pass opaque colours; alphas separately (QML colours arrive premultiplied)
    vec4  tintBottom;
    vec4  rimColor;
    float tintTopA;
    float tintBottomA;
};

float hash12(vec2 p) {                         // after Dave Hoskins, "Hash without Sine"
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float sdRoundRect(vec2 p, vec2 b, float r) {   // after IQ; b = half extents
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec2 sdNormal(vec2 p, vec2 b, float r) {       // outward unit normal, central differences
    const vec2 e = vec2(0.5, 0.0);
    vec2 g = vec2(sdRoundRect(p + e.xy, b, r) - sdRoundRect(p - e.xy, b, r),
                  sdRoundRect(p + e.yx, b, r) - sdRoundRect(p - e.yx, b, r));
    return g / max(length(g), 1e-5);
}

void main() {
    vec2  px    = qt_TexCoord0 * itemSize;
    vec2  hb    = 0.5 * itemSize - 1.0;
    vec2  p     = px - 0.5 * itemSize;
    float d     = sdRoundRect(p, hb, radius);
    float cover = clamp(0.5 - d, 0.0, 1.0);
    if (cover <= 0.0) { fragColor = vec4(0.0); return; }
    float depth  = max(-d, 0.0);
    vec2  n2     = sdNormal(p, hb, radius);
    float facing = clamp(dot(n2, lightFrom) * 0.5 + 0.5, 0.0, 1.0);

    float v     = qt_TexCoord0.y;                          // longer light path at the bottom
    vec3  body  = mix(tintTop.rgb, tintBottom.rgb, smoothstep(0.0, 1.0, v));
    float bodyA = mix(tintTopA, tintBottomA, v);

    float t = 1.0 - clamp(depth / bevel, 0.0, 1.0);        // bevel profile
    vec3  N = normalize(vec3(n2 * (t * t) * 1.4, 1.0));
    float F = 0.018 + 0.982 * pow(1.0 - N.z, 5.0);         // Schlick, ice F0 = 0.018

    float hair  = exp(-depth / 0.85);                      // crisp 1 px rim
    float rim   = hair * mix(0.22, 1.0, facing * facing);  // lit top-left, dim bottom-right
    float glow  = clamp(F * 6.0, 0.0, 1.0) * mix(0.35, 1.0, facing);
    float shade = exp(-depth / 9.0) * (1.0 - facing) * 0.16;

    vec2  sdir = normalize(vec2(1.0, -0.45));              // band ~24 deg from vertical
    float s    = dot(px, sdir) - sweepX;
    float swp  = 0.16 * exp(-s * s / 49.0) + 0.05 * exp(-s * s / 2500.0);
    swp *= mix(0.4, 1.0, clamp(rim * 2.0 + glow, 0.0, 1.0)); // reads as glass, not as a gradient

    float grain = (hash12(floor(px)) - 0.5) * (3.0 / 255.0); // static dither, never animated

    vec3  col = max(body + rimColor.rgb * (0.60 * rim + 0.30 * glow + swp) - shade + grain, 0.0);
    float a   = clamp(bodyA + 0.35 * rim + 0.15 * glow + 0.40 * swp, 0.0, 1.0) * cover;
    fragColor = vec4(col * a, a) * qt_Opacity;             // premultiplied output
}
```

```qml
ShaderEffect {
    property size  itemSize: Qt.size(width, height)
    property real  radius: 4
    property real  bevel: 12                    // 3-4 on the bar band
    property real  sweepX: -9999                // driven by a UniformAnimator during a sweep
    property point lightFrom: Qt.point(-0.6, -0.8)
    property color tintTop: "#1A222E";    property real tintTopA: 0.80
    property color tintBottom: "#0B1518"; property real tintBottomA: 0.90
    property color rimColor: "#D3D8FF"          // Glacio highlight line
    fragmentShader: Qt.resolvedUrl("../shaders/ice_plate.frag.qsb")
}
```

Sweep-ul se animă de la minimul la maximul lui `dot(colț, sdir)` peste cele patru colțuri, ±100 px (pentru un panou de 400×900, de la ~−470 la ~+470), cu un `UniformAnimator` de 0,9–1,4 s InOutCubic pornit de un `Timer` cu interval aleator de 12–40 s; pe bară traversarea durează 2,2–3,0 s, adică ~700–900 px/s [P].

### Rețeta 2: steaua cu brațe concave și filamentul de lumină, după texturile jocului

Funcțiile din note folosesc brațe exponențiale, care dau o stea în formă de romb. Steaua jocului are brațe concave, iar un termen `exp(−k·|x|·|y|)` reproduce exact această formă, pentru că izoliniile lui sunt hiperbole. Parametrii de mai jos sunt derivați de mine din geometria măsurată pe `T_Flare_10001` și `T_Flare_10003` (calcul): brațul atinge 5% la lungimea L, lățimea la jumătate de înălțime la L/2 este L/10 (de unde k = 4·ln2·10/L² ≈ 27,7/L²), iar miezul are σ = L/10. Codul este nou și necompilat; trece prin `qsb` înainte de folosire. Atenție și la o capcană din rețetele din note: `smoothstep(rad, 0.25 * rad, d)` are marginile inversate, ceea ce GLSL declară nedefinit; scrieți `1.0 - smoothstep(0.25 * rad, rad, d)`.

```glsl
// Four-point star after T_Flare_10001: concave (pinched) arms, soft core.
// d = px offset from the centre; L = arm length in px (5 % at L), L = 0.8 * half-size.
float wuwaStar(vec2 d, float L) {
    vec2  a    = abs(d);
    float k    = 27.7 / (L * L);                        // arm FWHM at L/2 = L/10
    float arms = exp(-k * a.x * a.y) * exp(-3.0 * (a.x + a.y) / L);
    float s    = 0.1 * L;                               // core sigma = L/10
    return exp(-dot(d, d) / (2.0 * s * s)) + 0.85 * arms;
}
// "Resonance" variant after T_Flare_10003: vertical arms twice the horizontal ones,
// a thin halo ring at r = 0.56 * h (h = half-size in px).
float resonanceStar(vec2 d, float h) {
    vec2  a    = abs(d);
    float L    = 0.8 * h;
    float k    = 27.7 / (L * L);
    float arms = exp(-k * a.x * a.y) * exp(-6.0 * a.x / L - 3.0 * a.y / L);
    float ring = 0.35 * exp(-pow(length(d) - 0.56 * h, 2.0) / 0.5);   // ~1 px ring
    float s    = 0.1 * L;
    return exp(-dot(d, d) / (2.0 * s * s)) + 0.85 * arms + ring;
}
// Selection filament (after the rail marker): thin, slightly wavy light with warm and
// teal fringes, fading at both ends. p = px in the filament frame (x along, y across).
vec3 filament(vec2 p, float len, float time) {
    float u    = clamp(p.x / len, 0.0, 1.0);
    float fade = smoothstep(0.0, 0.25, u) * (1.0 - smoothstep(0.75, 1.0, u));
    float y    = p.y - 0.8 * sin(p.x * 0.11 + time * 0.6);   // ~1 px wave
    float core = exp(-y * y / 0.72);                          // sigma 0.6 px
    float warm = exp(-(y - 0.9) * (y - 0.9) / 0.8);
    float teal = exp(-(y + 0.9) * (y + 0.9) / 0.8);
    return fade * (vec3(1.0, 0.97, 0.84) * core
                 + vec3(1.0, 0.70, 0.40) * 0.35 * warm        // warm fringe
                 + vec3(0.36, 0.89, 0.98) * 0.35 * teal);     // #5BE2FA fringe
}
```

Mărimile [P]: steaua activă a workspace-ului are 14 px (L ≈ 5,6 px) cu un halo de 28 px la 0,25 și un arc de orbită de 270° cu rază de 11 px în #94BBDB la 0,6; flare-ul de la deschiderea panoului are 24–32 px; filamentul de selecție are 56 px în bară (orizontal, pe linia de jos) și 72 px în șine (vertical). Scânteia ca un ciob de sticlă (`T_Spark_011`) se potrivește la clicuri și explozii, inelul cromatic doar la vârfuri. Toate formele sunt procedurale: SparkFrost nu include și nu trebuie să includă texturi din joc, așa cum spune deja [PROVENANCE.txt](../PROVENANCE.txt).

### Rețeta 3: frost care crește 1,2–2 s la deschidere, apoi se coace

Frost-ul folosește zgomot ridged cu deformare de domeniu pe trei axe hexagonale, limitat la o bandă de muchie (26 px pe laturi, 90 px în colțuri), cu un front de creștere zdrențuit. Costă ~700–800 ALU/px, dar doar pe 15–25% din suprafața unui panou de 400×900 și doar cât crește; după aceea se îngheață [S, din rețeta verificată cu glslang].

```glsl
// helpers: hash12 from recipe 1; uniform float growth (0..1) in the block
float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x),
               mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm4(vec2 p) {
    const mat2 R = mat2(0.8, -0.6, 0.6, 0.8);
    float s = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) { s += a * vnoise(p); p = R * p * 2.03; a *= 0.5; }
    return s;
}
// px: pixel; depth: px from the edge; p: px from the centre; hb: half extents
float frost(vec2 px, float depth, vec2 p, vec2 hb) {
    vec2  q0     = abs(p) / hb;
    float corner = smoothstep(0.55, 1.0, min(q0.x, q0.y));         // 1 near corners
    float maxD   = mix(26.0, 90.0, corner);                        // thin on edges, deep in corners
    if (depth > maxD) return 0.0;                                  // the interior pays nothing
    float front = growth * maxD * (0.55 + 0.9 * fbm4(px / 85.0));  // ragged growth front
    float m = 1.0 - smoothstep(front - 10.0, front, depth);
    if (m <= 0.0) return 0.0;
    vec2  q = px / 34.0;
    vec2  w = 1.4 * vec2(fbm4(q * 0.6), fbm4(q * 0.6 + 5.2));      // domain warp -> curved fronds
    float f = 0.0;
    for (int k = 0; k < 3; k++) {                                  // hexagonal axes, 60 deg apart
        float an = 1.0472 * float(k) + 0.26;
        vec2  r  = mat2(cos(an), -sin(an), sin(an), cos(an)) * (q + w);
        r.x *= 0.33;                                               // stretch -> needles
        float n = 0.6 * vnoise(r * 3.0) + 0.4 * vnoise(r * 7.0);
        f = max(f, 1.0 - abs(2.0 * n - 1.0));                      // ridges = filaments
    }
    return m * pow(f, 7.0);
}
// use: float fr = frost(px, depth, p, hb);
//      col = mix(col, vec3(0.87, 0.97, 1.0), 0.18 * fr);  a = max(a, 0.18 * fr * cover);
```

```qml
ShaderEffect {
    id: frostLayer
    property real growth: 0
    property bool baked: false
    layer.enabled: true
    layer.live: !frostLayer.baked                 // a frozen texture once grown
    onWidthChanged: frostLayer.baked = false      // re-bake after a resize
    fragmentShader: Qt.resolvedUrl("../shaders/frost.frag.qsb")
    UniformAnimator {
        id: growAnim
        target: frostLayer; uniform: "growth"
        from: 0; to: 1; duration: 1400
        easing.type: Easing.OutCubic
        onFinished: frostLayer.baked = true
    }
    function grow() { frostLayer.baked = false; growAnim.restart(); }
}
```

Coacerea contează pentru că Qt redesenează toată scena ferestrei la fiecare cadru randat: fără layer înghețat, un shader static ar fi re-executat de fiecare dată când altceva din aceeași fereastră se mișcă [S] ([Item Layers](https://doc.qt.io/qt-6/qml-qtquick-item.html#item-layers)). La hover, frost-ul se poate topi parțial (1 → 0,3) și reface la plecare [P].

### Rețeta 4: fațete, sclipiri rare, praf de stele și lumină fără HDR

Fațetele folosesc metoda Voronoi în două treceri a lui Inigo Quilez, singura care dă distanța corectă până la granițe și linii de grosime constantă [S] ([IQ: Voronoi edges](https://iquilezles.org/articles/voronoilines/)). Sclipirea fizică de pe o stea apare prin difracție pe muchii drepte: două muchii perpendiculare dau patru raze, trei la 120° dau șase, iar razele cresc cu luminozitatea [S] ([WTAMU](https://wtamu.edu/~cbaird/sq/2015/11/16/why-do-the-spikes-that-shoot-out-of-stars-form-perfect-crosses/)); sclipirea naturală cere zgomot nesincronizat per stea, nu o sinusoidă comună [S] ([not-jam: Star layers](https://not-jam.itch.io/space-generator/devlog/760617/tutorial-star-layers)). Restul parametrilor sunt propunerile din note [P].

| Efect | Parametri [P] | ALU/px | Ritm |
|---|---|---|---|
| Fațete | celule de 110 px în panouri (80–140), 150×60 px în bară; normală per celulă cu σ≈0,22; cusătură `exp(-edgePx/0.7)` la 8% | 450–600 (copt) | o dată |
| Sclipiri | doar fațetele aliniate (`smoothstep(0.9975, 0.9998, dot(N, H))`), 1–3 per panou, ≤2 în bară; lumina cheie se rotește o dată la 60–120 s | 120–150 | explozii la 4–8 s |
| Sclipire unică | miez σ 0,9–1,3 px, raze de 4–12 px; urcă 60–120 ms, stă 0–80 ms, cade 300–700 ms | ~30 | la evenimente |
| Stele | celulă de 22 px, stea în ~50% din celule, magnitudine `pow(h, 14)`, sclipire 0,2–1,2 Hz cu amplitudine 15–35%, raze doar pe cele mai luminoase 0,5–1% | 60–80 | 15–20 fps |
| Praf de gheață | strat departe: celulă 40 px, rază 0,6–0,9 px, 8–12 px/s, alfa 0,25–0,40; strat mijlociu: 70 px, 1,2–1,6 px, 16–24 px/s; în bară doar acestea două (~15 particule) | 50–60 per strat | 15–20 fps |
| Rază centrală și streak anamorfic | miez σ 1,5 px #F4FDFF, halo `exp(-|x|/18)` #9EEBFF la 0,35, pâlpâire 0,92–1,0 la 0,5–1,5 Hz; streak σ 0,6–1 px, cădere 60–220 px, #7FD8FF la 15–30% | ~30 | 20 fps |
| Raze (god rays) | zgomot polar, frecvențe unghiulare 14–24 și 35–50, contrast pow 2–4, cădere 250–450 px, alfa 0,04–0,10, drift 0,02–0,05 rad/s | ~120 | 15 fps sau static |
| Rim runner | σ≈7° pe contur; tură completă 2,5–4 s, sau două semiture de 1 s la deschidere | ~20 | explozii |
| Lumină interactivă | strălucire radială sub cursor, rază 80–140 px, +6–10% alfa; segmentul de ramă cel mai apropiat se luminează | ~15 | 150–250 ms la hover |

Lumina fără HDR se adună într-o „energie” și trece printr-o curbă de expunere moale, apoi se amestecă în mod screen, ca luminile suprapuse să se satureze spre alb în loc să se taie; halourile emițătorilor urmează `I0 / (1 + (r/r0)²)` cu r0 = 2–4 px [P]. Stratul de lumină pură (stele, filament, mărgele, raze) iese cu alfa 0: în amestecarea premultiplicată a Qt asta înseamnă lumină adăugată, iar pixelii cu alfa sub pragul `ignore_alpha` nu primesc blur de la Hyprland; Qt confirmă că ieșirea premultiplicată cu alfa 0 dă amestec aditiv [S] ([Qt ShaderEffect](https://doc.qt.io/qt-6/qml-qtquick-shadereffect.html)), dar comportamentul pe suprafața Wayland finală trebuie testat în Hyprland.

```glsl
vec3 energy = light + vec3(glint) + sparks * vec3(1.0, 0.54, 0.24);
vec3 Lmap   = 1.0 - exp(-energy * 1.3);       // soft exposure, k = 1.0-1.5
col        += (1.0 - col) * Lmap;             // screen blend over the plate
// in the separate light layer (light.frag):
fragColor   = vec4(Lmap, 0.0) * qt_Opacity;   // alpha 0 = purely additive light
```

```qml
// One ambient clock per window, 20 fps, looping 0..60 s; every shader frequency is an
// integer multiple of 2*pi/60 so the loop is seamless and fp32 time never grows.
Timer {
    interval: 50                                   // 33 ms = 30 fps
    repeat: true
    running: win.visible && Fx.ambientAllowed      // idle, fullscreen, game mode, open panel...
    onTriggered: light.time = (light.time + 0.05) % 60.0
}
```

## 60 fps cu CPU mic se câștigă numărând cadrele, nu pixelii

Pe mașina țintă, cu versiunea veche pe Canvas activă și muzica oprită, procesul shell-ului folosea ~100% dintr-un nucleu (firul GUI 67–76%, două fire de randare la 18–21% și 5–7%), Hyprland 22–25% CPU, iar GPU-ul 36% la ~50 W [M]. Benchmark-ul local pe Qt 6.12.1 arată de unde venea costul și de ce direcția din 0.2.0 e corectă: `shadowBlur` era ~90% din costul Canvas-ului de praf, iar bara refăcută pe shadere folosea 2,1% din firul GUI față de 98% [M] (llvmpipe, deci contează raporturile, nu valorile absolute). Un GPU ca RTX 2070 are ~7,5 TFLOPS FP32 [S] ([TechPowerUp](https://techpowerup.com/gpudb/3252/geforce-rtx-2070)); un panou de 400×900 la 1000 ALU/px și 60 fps cere ~22 G operații pe secundă, adică ~0,3% din vârful plăcii (calcul). Aritmetica shaderelor nu este problema; problema este fiecare cadru randat, trimis și recompus.

| Variantă (fereastră 1920×40, Qt 6.12.1, llvmpipe) | fps | CPU proces | CPU fir GUI |
|---|---|---|---|
| Canvas de praf, `Cooperative`, `shadowBlur: 8` | 22,4 | 103% | 98,3% |
| același Canvas, `shadowBlur: 0` | 124 (fără vsync) | 28% | 6,1% |
| același Canvas, `Canvas.Threaded` | 67,6 | 110% | 3,2% |
| bara veche întreagă (praf, 3 insule mascate, undă) | 22,2 | 110% | 98,0% |
| bara pe shadere, uniforme pe `NumberAnimation` | 62,5 | 26,5% | 2,1% |
| aceeași bară, uniforme pe `UniformAnimator` | 717 (fără vsync) | 228% | 1,9% |

### Două monitoare împing animațiile QML pe un timer de 16 ms

Pe Qt 6.12.1, bucla de randare `threaded` este implicită și pe NVIDIA (6.11.3 o dezactiva pentru driverul NVIDIA pe Wayland), iar fiecare fereastră are firul ei de randare, ceea ce explică cele două fire măsurate [S] ([qwaylandeglclientbufferintegration.cpp @ v6.12.1](https://github.com/qt/qtbase/blob/v6.12.1/src/plugins/platforms/wayland/plugins/hardwareintegration/wayland-egl/qwaylandeglclientbufferintegration.cpp)). Animațiile obișnuite (`NumberAnimation`, `Behavior`, `FrameAnimation`) se sincronizează cu vsync-ul doar dacă există exact o fereastră expusă; cu două bare, Qt le avansează dintr-un timer de 16 ms pe firul GUI [S] ([scenegraph.qdoc @ v6.12.1](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/doc/src/concepts/visualcanvas/scenegraph.qdoc); [qsgthreadedrenderloop.cpp](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/scenegraph/qsgthreadedrenderloop.cpp)). Un timer de 62,5 Hz pe un ecran de 60 Hz bate la 2,5 Hz: la fiecare ~0,4 s un cadru primește doi pași de animație, o micro-sacadă regulată (calcul). Când firul GUI e supraîncărcat, driverul de animație încetinește timpul animației și apoi sare la timpul real [S] ([qsgcontext.cpp](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/scenegraph/qsgcontext.cpp)); cu firul GUI la 67–76%, ambele mecanisme explică „uneori se mișcă prost”. Animator-ii (`OpacityAnimator`, `XAnimator`, `YAnimator`, `ScaleAnimator`, `RotationAnimator`, `UniformAnimator`) avansează pe firul de randare al fiecărei ferestre o dată pe cadru prezentat și nu sunt afectați de timer [S] ([Animator](https://doc.qt.io/qt-6/qml-qtquick-animator.html)). Mai mult, codul buclei threaded recunoaște că, în cazul mai multor ferestre, o fereastră care nu animă nimic primește actualizări continue pentru că rulează o animație în altă fereastră, „și din păcate nu se poate face nimic” [S] ([qsgthreadedrenderloop.cpp](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/scenegraph/qsgthreadedrenderloop.cpp)); `QsWindow.updatesEnabled: false` oprește re-randarea unei ferestre statice ca răspuns la animațiile altora [S] ([windowinterface.hpp](https://github.com/quickshell-mirror/quickshell/blob/master/src/window/windowinterface.hpp)). Quickshell lasă intenționat nesetat `QSG_USE_SIMPLE_ANIMATION_DRIVER`, din cauza repaint-urilor excesive pe toate ferestrele [S] ([launch.cpp](https://github.com/quickshell-mirror/quickshell/blob/master/src/launch/launch.cpp)); varianta corectă nu e alt driver, ci mai puține animații pe firul GUI.

### Ce rulează pe firul de randare și ce nu

Animator-ii scriu direct în nodurile grafului de scenă și actualizează proprietatea QML abia la final; un grup `ParallelAnimation` sau `SequentialAnimation` rulează pe firul de randare doar dacă toți copiii sunt Animator-e, iar cu bucla `basic` nu aduc niciun beneficiu [S] ([Animator](https://doc.qt.io/qt-6/qml-qtquick-animator.html); [animatornotes](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/doc/src/includes/animatornotes.qdocinc)). `UniformAnimator` acceptă doar uniforme `float` [S] ([UniformAnimator](https://doc.qt.io/qt-6/qml-qtquick-uniformanimator.html)). De aici trei observații concrete despre 0.2.0. Raza plăcii din [Crystal.qml](../common/Crystal.qml) este un `SequentialAnimation` cu `PauseAnimation`, `NumberAnimation` și `PropertyAction`, deci rulează pe firul GUI, nu pe un `UniformAnimator` ca praful de stele și unda; `PauseAnimation` nu figurează printre tipurile Animator în documentație, așa că decalajele se pornesc mai sigur cu un `Timer` (doar pornirea pe firul GUI, mișcarea pe firul de randare). Animațiile panoului din [PanelHost.qml](../panels/PanelHost.qml) sunt `Behavior` + `NumberAnimation` pe opacitate, x și y, adică exact tipul afectat de timerul de 16 ms; la trecerea pe Animator-e, legătura `visible: win.shown || frame.opacity > 0.01` trebuie rescrisă pe starea animației, pentru că opacitatea QML nu se mai schimbă pe parcurs. Inelul workspace-ului se rotește cu un `RotationAnimator` de 14 s pe fiecare monitor, iar ceasul `time` al ambientului rulează de la 0 la 3600 cât timp bara e vizibilă ([Workspaces.qml](../bar/Workspaces.qml); [Ambience.qml](../common/Ambience.qml)): un Animator taie CPU-ul firului GUI, dar fereastra tot se randează și se trimite întreagă la fiecare cadru [S], deci ambele bare randează la 60 fps pentru totdeauna, chiar și cu muzica oprită.

Pentru shadere, Qt 6 cere GLSL 440 compilat offline cu `qsb` (`--qt6` = `--glsl "100 es,120,150" --hlsl 50 --msl 12`), fișiere `.qsb` în formatul 9 atât în 6.11.3, cât și în 6.12.1, un bloc uniform `std140` la `binding = 0` cu `qt_Matrix` la offset 0 și `qt_Opacity` la offset 64, culori premultiplicate la intrare și la ieșire, încărcare prin cale relativă ca la `Image.source` [S] ([QSB](https://doc.qt.io/qt-6/qtshadertools-qsb.html); [qshader_p.h @ v6.12.1](https://github.com/qt/qtbase/blob/v6.12.1/src/gui/rhi/qshader_p.h); [Qt ShaderEffect](https://doc.qt.io/qt-6/qml-qtquick-shadereffect.html)). Un `ShaderEffect` per zonă continuă e o singură comandă de desen; în delegați trebuie evitate [S] ([performance.qdoc](https://github.com/qt/qtdeclarative/blob/v6.12.1/src/quick/doc/src/concepts/performance/performance.qdoc)). Un layer costă lățime × înălțime × 4 octeți, nu se poate grupa în batch și se re-randează la orice schimbare din subarbore; `layer.live: false` îl îngheață [S] ([Item Layers](https://doc.qt.io/qt-6/qml-qtquick-item.html#item-layers)). Blur-ul și umbra din `MultiEffect` adaugă 3–5 treceri și nu se folosesc pe surse animate [S] ([MultiEffect](https://doc.qt.io/qt-6/qml-qtquick-effects-multieffect.html)); `RectangularShadow` calculează umbra matematic și e mult mai ieftin [S] ([RectangularShadow](https://doc.qt.io/qt-6/qml-qtquick-effects-rectangularshadow.html)). Local, o animație din interiorul unei surse de layer marcate `visible: false` n-a mai cerut niciun cadru, o sursă probabilă de mișcare sacadată [M]. La `Shape` se animă transformări, niciodată căi, dash offset sau grosimi, care re-triangulează pe CPU [S] ([Shape](https://doc.qt.io/qt-6/qml-qtquick-shapes-shape.html)). Particulele Qt rămân pe GPU cât timp nu există Affector-e [S] ([Particle Performance](https://doc.qt.io/qt-6/qtquick-particles-performance.html)), deci se potrivesc doar pentru explozii scurte, cu `maximumEmitted` limitat.

### Hyprland recompune tot layer-ul la fiecare commit

Qt Quick nu raportează ce s-a schimbat: o fereastră murdară se randează întreagă și se trimite cu un `eglSwapBuffers` simplu, deci cu damage pe toată suprafața [S] ([qwaylandglcontext.cpp](https://github.com/qt/qtbase/blob/v6.12.1/src/plugins/platforms/wayland/plugins/hardwareintegration/wayland-egl/qwaylandglcontext.cpp); [QTBUG-101976](https://bugreports.qt.io/browse/QTBUG-101976)). Hyprland, la rândul lui, marchează ca damage tot dreptunghiul layer-ului la fiecare commit [S] ([LayerSurface.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/desktop/view/LayerSurface.cpp)). Blur-ul este un dual-Kawase cu raza de acțiune `R = 2 × size × (2^passes − 1)`; pentru un layer cu blur live, compozitorul re-blurează zona murdară plus R și re-randează zona murdară plus 2,5R, inclusiv ferestrele de sub ea [S] ([Kawase.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/gl/blur/Kawase.cpp); [Pass.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/pass/Pass.cpp)). Cu regula de layer `xray = true`, layer-ul eșantionează în schimb un blur cache-uit al wallpaper-ului și al layer-elor BACKGROUND și BOTTOM, refăcut doar când acestea se schimbă; `decoration.blur.xray` global nu se aplică layer-elor, doar regula pe namespace [S] ([Renderer.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/Renderer.cpp)). `ignore_alpha` este o mască stencil binară: pixelii cu alfa sub prag nu primesc blur, dar calculul blur-ului nu scade, iar zona de intrare a blur-ului este (suprafața − regiunea opacă) ∩ damage [S] ([OpenGL.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/OpenGL.cpp); [ElementRenderer.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/ElementRenderer.cpp)). Pentru o regiune exactă, protocolul ext-background-effect-v1 (în Hyprland din 0.56.0) și `BackgroundEffect.blurRegion` din Quickshell 0.3.0 suprascriu regula de blur a layer-ului, iar o regiune goală oprește blur-ul [S] ([v0.56.0](https://github.com/hyprwm/Hyprland/releases/tag/v0.56.0); [Quickshell background_effect](https://github.com/quickshell-mirror/quickshell/blob/master/src/wayland/background_effect/qml.hpp); [changelog v0.3.0](https://github.com/quickshell-mirror/quickshell/blob/master/changelog/v0.3.0.md)).

| `size` / `passes` | R (calcul) | Margine de re-randare 2,5R | Unde apare |
|---|---|---|---|
| 8 / 1 | 16 px | 40 px | implicit Hyprland |
| 8 / 2 | 48 px | 120 px | caelestia |
| 6 / 3 | 84 px | 210 px | JaKooLit; propunerea „gheață fumurie” |
| 10 / 3 | 140 px | 350 px | end-4; SparkFrost singur (blur 20 → `size` 10, `passes` 3) |
| 4 / 4 | 120 px | 300 px | ML4W |
| 12 / 6 | 1512 px | 3780 px | tot monitorul |

Aplicat pe 0.2.0, asta dă trei concluzii (calcul pe cod). Bara are deja `xray`, deci blur-ul ei e ieftin, dar commit-ul continuu ține compozitorul treaz pe ambele monitoare. Layer-ul de panouri `sparkfrost-panel` este o fereastră ancorată stânga-dreapta, înaltă de până la 900 px, fără `xray` ([PanelHost.qml](../panels/PanelHost.qml); [Hypr.qml](../services/Hypr.qml)): cât timp ceva se mișcă într-un panou, Hyprland re-blurează 1920×(900 + R) și re-randează 1920×(900 + 2,5R), adică, la `size` 10 și `passes` 3, practic tot monitorul de 1080 px, la fiecare cadru. `ignore_alpha = 0.05` lasă orice particulă, glow sau umbră peste 5% alfa să primească un petic de blur cu margine tare care se târăște odată cu particula; ML4W documentează aceeași problemă la umbre [S] ([ML4W Theme.qml](https://github.com/mylinuxforwork/dotfiles/blob/main/dotfiles/.config/quickshell/CustomTheme/Theme.qml)). Pe partea NVIDIA, dacă sincronizarea explicită lipsește, `opengl.nvidia_anti_flicker` (implicit activ) rulează `glFinish()` la fiecare cadru, o oprire de CPU [S] ([GLRenderer.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/GLRenderer.cpp)); separat, animațiile ocazional sacadate pe NVIDIA au fost legate de urcarea lentă a frecvențelor GPU, atenuată prin frecvențe minime mai mari, fără fix în Hyprland [S] ([discuția #12141](https://github.com/hyprwm/Hyprland/discussions/12141)). O bară cu sarcină constantă ține GPU-ul într-o stare intermediară, în care un cadru greu (un panou care se deschide cu re-blur) depășește bugetul de 16,7 ms [E].

Regula de buget care rezultă [P]: zero cadre în repaus; ambientul la 15–20 fps (30 fps maximum), doar pe suprafețe mici sau doar pe monitorul cu focus, oprit sub un panou deschis, în fullscreen, în mod joc, la inactivitate și cu ecranul stins; explozii la vsync de cel mult 1–2 s, pe Animator-e; elementele ambientale nu depășesc 20–30 px/s, ca la 20–30 fps fiecare pas să rămână sub 1 px. Este exact trucul jocului: o lume înghețată și cache-uită în spatele meniului, iar mișcarea cheltuită doar pe elementul în focus.

### Ce poate schimba un stil de bară și ce rămâne al desktopului

Setările `decoration.blur.*` sunt globale și afectează orice fereastră; o regulă de layer poate doar porni sau opri blur-ul pentru namespace-ul ei, alege `xray` și pragul `ignore_alpha` [S] ([wiki config-options](https://github.com/hyprwm/hyprland-wiki/blob/main/content/configuring/core/config-options.md); [wiki layer-rules](https://github.com/hyprwm/hyprland-wiki/blob/main/content/configuring/core/rules/layer-rules.md)). Regulile Lua adăugate la runtime cu nume se actualizează pe loc, dar un reload al configului le șterge, deci un stil trebuie să le repună la evenimentul `configreloaded` [S] ([lua/ConfigManager.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/config/lua/ConfigManager.cpp); [ML4W ml4w.lua](https://github.com/mylinuxforwork/dotfiles/blob/main/dotfiles/.config/hypr/conf/ml4w.lua)). SparkFrost face deja asta corect și setează `size` doar când rulează singur ([Hypr.qml](../services/Hypr.qml)). Hyprland nu desenează rame, umbre sau rotunjiri pe layer-e, deci toată lumina, rama și umbra sunt treaba stilului [S] ([Renderer.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/Renderer.cpp)).

| Domeniu | Al stilului SparkFrost | Al desktopului (Ryoku Settings, Hyprland global) |
|---|---|---|
| Desen | tot QML-ul: plăci, rame, lumină, frost, particule, umbre în marginea proprie | — |
| Dacă și unde se blurează | reguli cu nume proprii pe `sparkfrost-*` (`blur`, `xray`, `ignore_alpha`, `blur_popups`, `no_anim`, `animation`, `dim_around`, `order`), repuse la `configreloaded`; `BackgroundEffect.blurRegion` | — |
| Cum arată blur-ul | — | `size`, `passes`, `noise`, `contrast`, `brightness`, `vibrancy`, `vibrancy_darkness`, `variant`, `proportional`, `render.use_shader_blur_blend` |
| Animațiile layer-elor | `no_anim` sau stilul (`slide top`, `fade`) pe namespace-ul propriu | curbele din arborele `animations`, intensitatea `decoration.dim_around` |
| Randare Qt | ce animatori folosește, câte cadre cere, pe ce suprafețe | `QSG_RENDER_LOOP`, `QSG_RHI_BACKEND` (pragma `DefaultEnv` din Ryoku sau mediul sesiunii) |
| NVIDIA | — | sincronizare explicită, `opengl.nvidia_anti_flicker`, frecvențe minime, GSP |
| Mod joc | îl urmează: totul se oprește | comutatorul Ryoku |

Ce poate face SparkFrost pentru aspectul blur-ului este să recomande valori într-un card informativ din setări, aplicabile prin Ryoku, niciodată în mod silențios. Varianta `frost`, singura variantă de blur cu temă de gheață care rămâne statică și compatibilă cu cache-ul, adaugă celule de gheață crăpată, refracție și relief, dar schimbă toate ferestrele [S] ([frostfinish.frag](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/shaders/glsl/frostfinish.frag)); `acrylic` forțează blur live peste tot, iar `aurora`, `drops` și `heat_shimmer` redesenează continuu [S] ([Acrylic.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/gl/blur/Acrylic.cpp); [v0.57.0](https://github.com/hyprwm/Hyprland/releases/tag/v0.57.0)); un `screen_shader` cu timp cere oprirea damage tracking-ului și „crește masiv utilizarea GPU” [S] ([OpenGL.cpp](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/OpenGL.cpp)). `brightness` sub 1 întunecă rezultatul după blur, peste 1 îl luminează înainte, `contrast` sub 1 aplatizează, `noise` e un grain static, `vibrancy` saturează [S] ([blurFinish.glsl](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/shaders/glsl/blurFinish.glsl)). Pentru aspectul WuWa, scrimul jocului este întunecat, deci implicitul recomandat este sticla fumurie.

| Opțiune globală [P] | Gheață fumurie (implicit recomandat) | Gheață lăptoasă (wallpaper foarte întunecat) | Zăpadă luminoasă |
|---|---|---|---|
| `size` / `passes` | 6 / 3 | 6 / 3 | 6 / 3 |
| `noise` | 0.035 | 0.04 | 0.03 |
| `contrast` | 0.90 | 0.95 | 0.85 |
| `brightness` | 0.85 | 1.15 | 0.85 |
| `vibrancy` / `vibrancy_darkness` | 0.30 / 0.20 | 0.40 / 0.35 | 0.15 / 0 |
| Opțional | `variant = "frost"`, `glass.size` 64–96, `glass.refraction` 6–10, `glass.roughness` 0.4–0.6 | idem | idem |

### Protocolul de măsurare pentru 0.2.0

Versiunea 0.2.0 nu a fost măsurată live, iar într-un proces comun cu Ryoku singura atribuire de încredere este A/B: se oprește câte un efect și se notează firul GUI, fiecare fir de randare, Hyprland și puterea GPU [S] ([nota Qt, metoda A/B; parsecommand.cpp](https://github.com/quickshell-mirror/quickshell/blob/master/src/launch/parsecommand.cpp)). Un efect este cu adevărat gratuit doar dacă, oprit, fereastra nu mai randează deloc. Comenzile sunt cele din note, cu linia de bază măsurată pe bara implicită Ryoku (`ryoku-shell barstyle qsbar`):

```sh
# 1. Render loop, per-frame phases, animation-driver mode switches
qs -c <ryoku-config> --log-times \
   --log-rules "qt.scenegraph.general=true;qt.rhi.general=true;qt.scenegraph.time.renderloop=true"
#    look for "threaded render loop" and "animation driver switched to timer mode"
# 2. Which windows repaint, and overdraw (dev runs only)
QSG_VISUALIZE=changes  qs -c <ryoku-config>
QSG_VISUALIZE=overdraw qs -c <ryoku-config>
# 3. Per-thread CPU (main vs each QSGRenderThread), compositor, GPU power
top -H -p "$(pgrep -x qs | head -1)"
pidstat -t -u -p <pid> 1
top -p "$(pidof Hyprland)"          # note whether % is per core
nvidia-smi dmon -s pu
# 4. Compositor frames and damage (debug options, development only)
hyprctl eval 'hl.config({ ["debug.overlay"] = true })'
hyprctl eval 'hl.config({ ["debug.damage_blink"] = true })'   # epilepsy warning
hyprctl eval 'hl.config({ ["debug.pass"] = true })'           # green = live-blur region
# 5. A/B without a reload
hyprctl eval 'hl.layer_rule({ name = "sf-test", match = { namespace = "sparkfrost-.*" }, xray = true })'
# 6. Explicit sync on the RTX 2070
wayland-info | grep -i syncobj       # wp_linux_drm_syncobj_manager_v1 should be listed
```

Citirea rezultatelor urmează notele Hyprland [S] ([nota Hyprland, Q3](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/render/pass/Pass.cpp)): dacă oprirea ambientului aduce Hyprland aproape de zero, cauza sunt commit-urile continue; dacă `xray` pe panouri taie GPU-ul și CPU-ul, cauza era re-blur-ul live; dacă nimic nu mișcă cifrele, costul e în client. Procentul GPU de 36% era la nivel de sistem și includea randarea Qt, iar CPU-ul Hyprland include munca driverului NVIDIA din procesul lui [S].

## Planul: o zi de măsurători, apoi lizibilitate, structură, mișcare și gheață

Ordinea urmează cauzele, nu efectele vizibile. Măsurătorile vin primele pentru că 0.2.0 n-a fost măsurat live și pentru că trei remedieri de performanță nu ating designul; lizibilitatea vine înaintea structurii pentru că repară plângerea cea mai gravă cu cel mai mic efort; structura vine înaintea mișcării pentru că o coregrafie pe insule ar trebui refăcută; straturile de gheață vin după, pentru că depind de plăcile întunecate și de bugetul de cadre.

### De la plângerile proprietarului la cauze

| Plângere | Cauza (din cod sau din surse) | Remediu | Etapă |
|---|---|---|---|
| „Arată ca versiunea veche și ca insulele Omarchy” | 0.2.0 a schimbat randarea, nu structura: aceleași trei insule cu colțuri tăiate, aceeași paletă, același font ([BarContent.qml](../bar/BarContent.qml); [Theme.qml](../common/Theme.qml)) | bandă de la margine la margine, linii cu puncte și cotituri, glife fără plăci, auriu, romburi, M PLUS 2 | P1–P2 |
| „O singură animație de strălucire, pare neglijat” | singurul efect de lumină e raza plăcii la 5–12 s; panourile au doar fade + 8 px ([Crystal.qml](../common/Crystal.qml); [PanelHost.qml](../panels/PanelHost.qml)) | mașina de stări și cele optsprezece momente | P3–P5 |
| „Efectele de gheață, sticlă și lumină nu se observă” | placa are doar gradient, hairline, ramă de 0,42 și grain de ±1,7%, pe sticlă de 57% ([crystal.frag](../shaders/crystal.frag)) | stiva de straturi pe muchii și în timp, pe plăci întunecate | P1, P4 |
| „Calendarul și panourile se citesc greu” | sticlă implicită 0,573; text terțiar #7a8296 la 12 px; peste o fereastră albă principalul cade la 3,9:1 și sus la ~2:1 (calcul) | plăci ≥0,88, tokeni WuWa, minim 13 px | P1 |
| „Sacadează uneori, prost optimizat” | animații de panou pe firul GUI cu timer de 16 ms; bara randează continuu pe ambele monitoare; layer de panou 1920×900 cu blur live; posibil frecvențe NVIDIA | Animator-e, buget de cadre, `xray`, suprafețe dimensionate, verificări NVIDIA | P0, P3 |

### Etapele, în ordinea priorității

| Etapă | Ce se schimbă [P] | Fișiere | Gata când [P] | Efort [P] |
|---|---|---|---|---|
| **P0** Măsurare și risipă evidentă | protocolul de mai sus pe 0.2.0 (repaus fără muzică, panou deschis, muzică); apoi `xray = true` și `ignore_alpha = 0.25` pe tot `sparkfrost-.*` (regula `sparkfrost:fx` cu `blur = false` înregistrată după); un singleton `Fx` cu `ambientAllowed` (mișcare activă, fără mod joc, fără fullscreen pe monitor, fără inactivitate, fără panou deschis pe monitor) legat de toate `running:`; inelul workspace-ului se rotește doar la schimbare (90° în 600 ms); ceasul ambiental pe `Timer` de 20 fps cu buclă de 60 s; raza plăcii pe `Timer` + `UniformAnimator`; deschiderea și închiderea panoului pe `OpacityAnimator`/`YAnimator`/`XAnimator` | services/Hypr.qml, common/Ambience.qml, common/Waveform.qml, common/Crystal.qml, bar/Workspaces.qml, panels/PanelHost.qml, nou common/Fx.qml | în repaus cu ambientul oprit: logul renderloop tace, overlay-ul Hyprland arată ~0 fps, firul GUI <3% dintr-un nucleu, Hyprland <3%, GPU-ul coboară la frecvențele de repaus; niciun „switched to timer mode” la deschiderea unui panou | 1 zi |
| **P1** Lizibilitate și tokeni | paleta, scala tipografică, M PLUS 2 cu cifre tabulare, plăci ≥0,88 sub text independent de „transparență”, minim 13 px; calendarul refăcut: azi = ramă aurie de 2 px cu text #FFF8CE, antetul zilelor pe voal, cifra mare în Outfit 48 px, vremea în pastile, graficul orar ca pista din Data Bank (trecut #F8F8F0, viitor #607078, ora curentă într-un disc cu semilune #9BE7EB) | common/Theme.qml, common/Txt.qml, panels/CalendarPanel.qml, panels/HourlyChart.qml, toate panourile | tot textul ≥4,5:1 peste o fereastră albă; textul estompat doar ≥24 px și ≥3:1 | 2 zile |
| **P2** Structura de meniu | banda de 40 px lipită de margine (linie de 1 px cu puncte de 3 px la x=24 și x=1896, cotitură de 12 px în jurul glifei de alimentare), constelația cu stea aurie, orbită și mărgea, pastile-monedă (CPU, temperatură, RAM, GPU, trafic), glife fără fundal la 36 px, romburi roșii; panouri cu rama crescută din linia barei, antet cu glifa în patru romburi și X-stea, rânduri-plăci, slidere aurii, EQ cu piste verticale de 6 px, butoane capsulă albă #F6FBFB cu inel dublu, confirmare de oprire ca banda roșie #C84848, șină stângă în centrul de control și în setări; suprafața de panou dimensionată pe panou (lățimea + 48 px), cu `BackgroundEffect.blurRegion` pe ramă | bar/*, panels/*, settings/*, notifications/*, common/Btn.qml, Slider.qml, VSlider.qml, Seg.qml, Stepper.qml | cele zece semne bifate; într-un A/B, proprietarul nu mai recunoaște insulele | 4–5 zile |
| **P3** Sistemul de mișcare | `Motion.qml` (tokeni 50–3000 ms, curbe), componenta `Stage` (start, autoLoop, show/hide, close, sărire la input, prag de 300 ms), intrări cu decalaj, comutare direcțională, stări hover/apăsat/selectat, cele optsprezece momente | nou common/Motion.qml, common/Stage.qml; panels/*, bar/*, settings/* | deschidere ≤450 ms (plus frost), închidere ≤250 ms, zero cadre pierdute pe 2 s în overlay, nicio animație pe firul GUI mai lungă de 1 s în afara count-up-urilor | 3 zile |
| **P4** Gheață și lumină | `ice_plate.frag` (corp, Fresnel, ramă, umbră, sweep, runner, franj), `frost.frag` copt, fațete coapte cu sclipiri live, `light.frag` aditiv (stele WuWa, filament, mărgele, rază, streak, praf, raze); înlocuiesc crystal.frag și extind ambience.frag; toate compilate cu `qsb --qt6` și verificate cu `qsb -d` | shaders/*, tools/build-shaders.sh, common/Crystal.qml → common/IcePlate.qml, nou common/Light.qml | rama se vede pe wallpaper întunecat și luminos; frost ≤22% alfa; ≤3 sclipiri simultan; cost live ≤700 ALU/px doar în explozii | 4–5 zile |
| **P5** Sunet, semnături, finisaj | emblema-undă XinHen pe linia de sub ceas (benzi de lumină care curg din centru, intensități 0,32/0,23, viteză 0,1, deplasare ≤2 px), netezire `1 − 0.7^(Δt/16.7)`, bătăi pe două niveluri, atenuare la 40% sub panou; cele șase moduri existente mutate pe „orizont” (rezonanță, constelație, inele, raze, cristale, spectru); moduri „mai puțină mișcare”, „contrast ridicat”, „mai puțină transparență”; comenzi IPC pentru A/B; cardul de recomandări pentru desktop; texte RO/EN/JA; metadatele din magazin („Frost crystal islands” devine o descriere de meniu); măsurarea finală și 0.3.0 | services/Cava.qml, common/Ambience.qml, common/I18n.qml, settings/*, tools/store-entry.json | măsurătorile din P0 repetate cu muzică: ambientul de 20 fps pe un monitor costă cel mult o treime din 0.2.0 la 60 fps pe două | 3 zile |

Primul pas concret din P0 este o modificare de un rând în [Hypr.qml](../services/Hypr.qml), în care regulile devin:

```lua
hl.layer_rule({ name = "sparkfrost:glass", match = { namespace = "sparkfrost-.*" },
                blur = true, xray = true, ignore_alpha = 0.25, no_anim = true })
hl.layer_rule({ name = "sparkfrost:fx", match = { namespace = "sparkfrost-fx" },
                blur = false, no_anim = true })   -- registered later, so it wins for fx
```

`xray` pe panouri înseamnă că, în zonele translucide, se vede wallpaper-ul blurat și nu ferestrele de dedesubt; cu plăci de 0,88 diferența e mică, iar alegerea se potrivește chiar cu lumea înghețată din spatele meniurilor jocului [P]. Pentru fereastra de setări, care acoperă tot monitorul cu un scrim, se poate păstra blur-ul live cu o regulă `xray = false` înregistrată ulterior, cu condiția ca setările să nu aibă animație continuă [P].

### Bugetul de resurse pe suprafață

| Suprafață [P] | Mărime | Blur | Repaus | Ambient | Explozii |
|---|---|---|---|---|---|
| `sparkfrost-bar` (câte una pe monitor) | 1920×40 | `xray`, regiune = banda | 0 fps | 15–20 fps doar pe monitorul cu focus; oprit sub panou | ≤60 fps, ≤1,4 s (workspace, bătaie, sweep) |
| `sparkfrost-panel` | lățimea panoului + 48 px, înălțimea conținutului + 48 px | `xray`, regiune = rama | 0 fps între sclipiri | 15 fps (stele, raze lente) | 60 fps la deschidere (≤1,6 s cu frost), sclipiri ≤0,8 s la 4–8 s |
| `sparkfrost-notifs` | cardul + 24 px | `xray`, regiune = cardul | 0 fps | — | intrare 500 ms, ieșire 250 ms |
| `sparkfrost-settings` | tot monitorul | live (lumea blurată de sub meniu) sau `xray` | 0 fps | fără ambient | deschidere ≤1 s |
| `sparkfrost-fx` (opțional) | doar zona animată | fără blur, `no_anim` | — | ambientul barei, dacă e mult mai mic decât banda | — |

## Concluzie

Cercetarea schimbă felul în care trebuie citite plângerile proprietarului: lizibilitatea slabă și efectele invizibile nu sunt două probleme care se trag în direcții opuse, ci aceeași problemă. Pe o sticlă de 57%, textul se pierde peste o fereastră albă, iar ramele de 1 px și raza de 16% se pierd peste orice; pe o placă de 88%, textul trece de 9:1, iar aceleași rame, frost-ul de pe muchii și sclipirile devin cele mai luminoase lucruri de pe ecran. Wuthering Waves face exact asta: „sticla” lui este întuneric, iar lumina lui trăiește pe linii, pe selecție și în tranziții. Iar identitatea care o separă de insule nu e un efect anume, ci o gramatică (bandă de la margine la margine, linie care se termină în puncte, auriu doar pentru ce e activ, ramă în loc de umplere, romburi în loc de cercuri), pe care un clon de insule n-o poate obține adăugând strălucire.

A doua lecție este că „multă mișcare” și „consum mic” încetează să fie un compromis când bugetul se numără în cadre, nu în efecte. Jocul are bogăție de mișcare pentru că o leagă de intenție (Start, selecție, bătaie), ține AutoLoop-ul discret și îngheață lumea din spatele meniurilor; Qt și Hyprland răsplătesc exact același tipar, prin Animator-e pentru explozii, zero cadre în repaus și `xray` ca echivalent al lumii înghețate. Succesul lui 0.3 se poate verifica prin cifre, nu prin impresii: contrast ≥4,5:1 peste o fereastră albă, 0 fps în repaus, nicio linie „animation driver switched to timer mode”, deschiderea unui panou sub 450 ms fără cadre pierdute, și un A/B în care proprietarul nu mai vede insule. Rămân necunoscute duratele exacte ale secvențelor Start și Close (bloc binar, de reglat după filmări needitate), comportamentul frecvențelor NVIDIA pe această placă, efectul real al stratului aditiv cu alfa 0 în Hyprland și aspectul pe ecran al rețetelor noi, care trebuie compilate cu `qsb` 6.12.1 și privite înainte de orice reglaj fin.
