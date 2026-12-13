# P01 – Kirjeldava statistika mooduli kokkuvõte

Versioon: 1.0
Kuupäev: 12.12.2026
Analüüsitase: I
Kontrollpunkt: 07.09

## 1. Eesmärk

USA täiskasvanud rahvastiku toitumis- ja tervisenäitajate
kaalutud kirjeldav statistiline analüüs.

## 2. Andmeallikad

- NHANES 2017–2018
- DEMO_J: demograafilised andmed
- BMX_J: antropomeetrilised andmed
- DR1TOT_J: esimese päeva toitumisintervjuu

## 3. Analüüsivalim

- Algandmestik: 9254 osalejat
- Vähemalt 20-aastased: 5569
- Usaldusväärne toitumisintervjuu: 4742
- Positiivne valimikaal: 4742
- KMI olemasolu: 4691
- Lõplik analüüsivalim: 4614
- Haridustaseme analüüsivalim: 4607

## 4. Statistiline metoodika

- Kompleksne valimidisain
- Valimikaal: WTDRD1
- Valimikihid: SDMVSTRA
- Esmased valimiüksused: SDMVPSU
- Valimikihte: 15
- Esmaseid valimiüksusi: 30
- Disaini vabadusastmeid: 15
- Kaalutud kirjeldav statistika
- Standardvead ja 95% usaldusvahemikud
- Suhtelise standardvea hindamine
- KMI osakaalude avaldamiskõlblikkuse hindamine

## 5. Peamised tulemused

- Energia: 2154,6 kcal päevas
- Valgud: 81,9 g päevas
- Süsivesikud: 247,9 g päevas
- Rasvad: 88,1 g päevas
- Suhkrud kokku: 107,2 g päevas
- Kiudained: 16,8 g päevas
- Küllastunud rasvhapped: 28,7 g päevas
- Naatrium: 3526,7 mg päevas
- Alkohol: 10,1 g päevas
- KMI kaalutud keskmine: 29,816 kg/m2

## 6. Statistiliste hinnangute kvaliteet

- Keskmiste hinnanguid: 176
- KMI osakaalude hinnanguid: 64
- Rakendatud arvulistele avaldamiskriteeriumidele vastas 63
- Mitteavaldatavaks märgistatud hinnanguid: 1
- Kõrgema suhtelise standardveaga hinnangud
  esinesid alkoholi tarbimise näitajates.

## 7. Loodud R-i skriptid

- 01_Andmete_hankimine.R
- 02_Andmete_importimine.R
- 03_Andmete_kontroll.R
- 04_Andmete_uhendamine.R
- 05_Analyysiandmestik.R
- 06_Valimidisain.R
- 07_Kirjeldav_statistika.R

## 8. Loodud tulemuste failid

Asukoht: 05_Tulemused/01_Kirjeldav_statistika

- 01_Toitumisnaitajad.csv
- 02_Rahvastikuryhmade_statistika.csv
- 03_KMI_kategooriad.csv
- 04_Rahvastikuryhmade_usaldusvahemikud.csv
- 05_KMI_osakaalude_usaldusvahemikud.csv
- 06_Keskmiste_usaldusvaarsus.csv
- 07_KMI_avaldamiskolblikkus.csv

## 9. Korratavus ja kvaliteedikontroll

- Skriptid 02–07 korduskäivitati 11.12.2026.
- R-i globaalne töökeskkond tühjendati enne korduskäivitamist.
- Kasutati kohalikke algandmeid.
- Peamised kontrollnäitajad kordusid.
- Kõik seitse tulemuste faili loodi uuesti.
- CSV-failide salvestamist ja tagasilugemist kontrolliti.
- Tarkvarakeskkond dokumenteeriti eraldi failis.

## 10. Metoodilised piirangud

- Tegemist on läbilõikelise uuringuga.
- Statistiline seos ei tõenda põhjuslikku mõju.
- Ühe päeva toitumisintervjuu ei kirjelda inimese
  tavapärast pikaajalist toitumist.
- Võimalikud on meenutus- ja alaraporteerimisvead.
- Analüüsivalimi piirangud võivad põhjustada valikunihet.
- Äärmuslikke energiaväärtusi ei eemaldatud automaatselt.
- Äärmuslike väärtuste tundlikkusanalüüs on tegemata.
- NCHS-i avaldamiskriteeriumide rakendamine vajab
  sõltumatut metoodilist valideerimist.
- Suhtelise standardvea kategooriad on sisemised
  diagnostilised kriteeriumid.
- Algandmete uuesti allalaadimist ei kontrollitud.
- Varasemate ja uute väljundite täielikku väärtuspõhist
  identsust ei ole eraldi tõendatud.
- Tulemusi ei saa otseselt üldistada Eesti rahvastikule.

## 11. Kompetentside tõendid

- Andmete importimine, ühendamine ja puhastamine
- Analüüsivalimi moodustamine
- Kompleksse valimidisaini rakendamine R-is
- Kaalutud statistiliste hinnangute arvutamine
- Usaldusvahemike ja hinnangute täpsuse hindamine
- Modulaarne programmeerimine
- Automaatne kvaliteedikontroll
- Tulemuste eksportimine ja korratavuse kontroll

Tegevused viidi läbi tehisaru juhendamisel.
Iseseisvat kompetentsitaset hinnatakse vestluses 02.

## 12. Järgmised tegevused

- Statistilised visualiseeringud: vestlus 01
- Kompetentside hindamine: vestlus 02
- Teaduslik aruanne ja avalik portfoolio: vestlus 03
- Kandideerimispakett: vestlus 04
- II taseme statistilised analüüsid: vestlus 01
