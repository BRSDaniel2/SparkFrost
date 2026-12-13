# De făcut (notat pe 13 decembrie, pentru ziua următoare)

Lista cerută de tine, cu ce s-a văzut deja pe PC. Tot ce e aici se face și se
verifică pe PC înainte să fie bifat.

## 1. Simetrie și suprapuneri în shell

- **Bara (stilul Linie):** grupul din dreapta (procesor, temperatură, RAM,
  GPU, rețea, ce cântă, volum, tava, rețea, clopoțel) crește spre stânga fără
  limită și ajunge peste ceas.
  - În captura de la 02:20, iconița procesorului stă peste rombul și arcul
    din dreapta ale ceasului, iar „5%” apare de două ori, unul peste altul.
  - De făcut: o distanță minimă garantată de o parte și de alta a ceasului,
    egală stânga–dreapta.
  - Când nu e loc, grupul se strânge pe etape:
    1. titlul melodiei mai scurt;
    2. cifrele fără separatoare;
    3. renunță întâi la GPU și la temperatură.
  - Același lucru pentru titlul ferestrei din stânga.
- **Restul shell-ului:** de trecut prin toate panourile și setările după
  elemente suprapuse sau nealiniate. Tu ai zis că „sunt toate suprapuse și
  nimic nu merge”, deci trebuie verificat fiecare ecran, nu doar bara.

## 2. Egalizatorul: poza

- Poza din jumătatea de artă (jocul sau melodia) nu e sincronizată cu ce
  rulează de fapt. Nici imaginea nu arată cum trebuie (încadrare, calitate).
- De verificat: cum se alege sursa între artă de joc și coperta melodiei,
  memorarea pozei, încadrarea, rezoluția.

## 3. Profil și banner

- De refăcut sistemul de profil (nume, avatar, banner) din meniul Terminal.
  Ai spus că trebuia refăcut azi și a rămas.
- Alegerea pozelor: reparat pe 13 decembrie (setările se dau la o parte cât
  e deschis selectorul). De verificat cu un clic real pe PC.

## 4. Tag-uri și personalizare

- Sistemul de tag-uri (eticheta de sub nume) mult mai personalizabil. Ce s-ar
  putea schimba: textul, forma, culorile (inclusiv din wallpaper), animația
  (strălucire, puls, curgere), viteza, intensitatea.
- Același nivel de personalizare și pentru alte părți, mai ales animațiile.
- Întrebare pentru tine: la ce tag te referi exact și ce anume vrei să poți
  schimba la el.

## 5. Culorile după wallpaper

- Făcut pe 13 decembrie: tot shell-ul ia paleta wallpaperului din Ryoku
  (`~/.cache/ryoku/colors.json`), cu intensitate reglabilă din Setări → Aspect.
- De verificat cu tine pe mai multe wallpapere că se schimbă tot: panourile,
  textul, iconițele, ramele. De găsit ce a rămas cu culori fixe (iconițe din
  alte surse, efecte).

## 6. Rețeaua

- Făcut pe 13 decembrie:
  - vitezele imposibile din bară (2.7 GB/s);
  - viteza legăturii „—” la prima deschidere;
  - actualizarea imediată;
  - butonul „Cablu” în locul celui de Wi-Fi;
  - Tailscale în panou.
- De aflat de la tine ce anume încă nu merge cum trebuie.

## 7. De verificat cu un joc pornit

- Modul joc oprit din comutatorul lui Ryoku: animațiile trebuie să revină
  imediat.
- Egalizatorul: jocul recunoscut și presetul genului aplicat singur, apoi
  presetul tău înapoi la închiderea jocului.

## Altele

- Quickshell 0.3.2 e compilat pentru Qt 6.12.0 și rulează pe 6.12.1. Merită
  recompilat când apare pachetul refăcut.
