# P01 – Rahvastiku terviseandmete analüütika

## NHANES 2017–2018 | USA täiskasvanud rahvastiku toitumis- ja tervisenäitajad

**Autor:** Kuldar Pihlapuu  
**Analüüsitase:** I – kirjeldav rahvastikuanalüüs  
**Avaldatud versioon:** V1.0
**Viimati uuendatud:** 14.12.2026
**Töövahendid:** R, RStudio, GitHub

---
## Projekti hetkeseis – 14.12.2026

**Avaldatud versioon:** [V1.0 – kirjeldav rahvastikuanalüüs](https://github.com/kuldar-pihlapuu/p01-rahvastiku-terviseandmete-analuutika/releases/tag/v1.0.0)

**Arendamisel:** V1.1 – metoodilised täiendused ja kvaliteedikontroll.

14.12.2026 rakendati täiendavalt järgmised meetodid:

- Pika ja laia andmeformaadi (long/wide) teisendamine.
- Kehamassiindeksi (KMI) arvutamine algtunnustest ja vastavuse kontroll 4614 uuringuosalejal.
- Puhkeoleku energiakulu (REE) hindamine.
- Kolme kaalutud arvutusmeetodi omavahelise vastavuse kontroll.

Tehnilises teostuses kasutati tehisaru töövahendina. Teaduslik valideerimine, korratavuse kontroll ja iseseisva rakendamisoskuse hindamine jätkuvad.

V1.1 tulemusi ei käsitleta veel lõplike valideeritud uurimistulemustena. Projekti ametlik avalik väljalase on jätkuvalt v1.0.0.

---
## 1. Projekti eesmärk

Projekti eesmärk on viia tegelikel rahvastiku tervise- ja toitumisandmetel läbi teaduslikult põhjendatud, dokumenteeritud ja korratav statistiline analüüs.

Projekt ühendab rahvatervishoiu, statistika, andmetöötluse, programmeerimise ja teadusliku aruandluse.

Esimene analüüsitase keskendub kaalutud kirjeldavale statistikale ning loob aluse edasiseks mitmetunnuseliseks ja epidemioloogiliseks analüüsiks.

## 2. Andmeallikad

Analüüs põhineb USA riikliku tervise- ja toitumisuuringu National Health and Nutrition Examination Survey (NHANES) 2017–2018 andmetel.

| Andmestik | Sisu |
|---|---|
| DEMO_J | Demograafilised andmed |
| BMX_J | Antropomeetrilised mõõtmised |
| DR1TOT_J | Esimese päeva toitumisintervjuu |

Ametlik dokumentatsioon:

- [NHANES – CDC](https://www.cdc.gov/nchs/nhanes/)
- [Demograafilised andmed](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DEMO_J.htm)
- [Antropomeetrilised andmed](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/BMX_J.htm)
- [Toitumisandmed](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DR1TOT_J.htm)

## 3. Projekti põhinäitajad

| Näitaja | Tulemus |
|---|---:|
| Algandmestiku osalejad | 9 254 |
| Lõplik analüüsivalim | 4 614 |
| Valimikihid | 15 |
| Esmased valimiüksused | 30 |
| Keskmiste statistilised hinnangud | 176 |
| KMI kategooriate osakaalude hinnangud | 64 |
| Statistilised joonised | 3 |
| Dokumenteeritud tunnused | 34 |
| R-i skriptid | 9 |

## 4. Statistiline metoodika

- Andmete importimine, ühendamine ja puhastamine.
- Analüüsivalimi moodustamine.
- Kompleksse valimidisaini rakendamine.
- Valimikaalude kasutamine (WTDRD1).
- Kaalutud keskmiste ja osakaalude arvutamine.
- Standardvigade ja 95% usaldusvahemike hindamine.
- Statistiliste hinnangute kvaliteedikontroll.
- Rahvastikurühmade kirjeldavad võrdlused.
- Statistiliste tulemuste visualiseerimine.

## 5. Peamised statistilised tulemused

| Näitaja | Kaalutud keskmine |
|---|---:|
| Energia | 2154,6 kcal/päev |
| Valgud | 81,9 g/päev |
| Süsivesikud | 247,9 g/päev |
| Rasvad | 88,1 g/päev |
| Suhkrud kokku | 107,2 g/päev |
| Kiudained | 16,8 g/päev |
| Küllastunud rasvhapped | 28,7 g/päev |
| Naatrium | 3526,7 mg/päev |
| Alkohol | 10,1 g/päev |
| Kehamassiindeks | 29,82 kg/m² |

Tegemist on kaalutud kirjeldavate hinnangutega. Rahvastikurühmade erinevuste statistilist olulisust ei ole selles analüüsietapis testitud.

## 6. Projekti struktuur

Planeeritud V1.0 repositooriumi struktuur:

```text
P01/
├── README.md
├── KASUTUSJUHEND.md
├── CHANGELOG.md
├── .gitignore
├── 03_R_kood/
├── 04_Metainfo/
├── 05_Tulemused/
│   ├── 01_Kirjeldav_statistika/
│   └── 02_Visualiseeringud/
└── 07_Aruanne/
```

### R-i analüüsiskriptid

| Skript | Ülesanne |
|---|---|
| 01 | Andmete hankimine |
| 02 | Andmete importimine |
| 03 | Andmete kontroll |
| 04 | Andmete ühendamine |
| 05 | Analüüsiandmestiku moodustamine |
| 06 | Valimidisaini rakendamine |
| 07 | Kirjeldav statistika |
| 08 | Statistiline visualiseerimine |
| 09 | Andmesõnastiku automatiseeritud koostamine |

## 7. Andmesõnastik

Andmesõnastik dokumenteerib 34 tunnust:

- 24 algset tunnust;
- 7 tuletatud tunnust;
- 3 täiendavat analüütilist abitunnust.

Dokumenteeritud on tunnuste päritolu, kirjeldused, mõõtühikud, andmetüübid, kodeeringud, puuduvate väärtuste käsitlus, teisendused ja analüütilised rollid.

Andmesõnastik genereeritakse automatiseeritult R-skriptiga ning eksporditakse CSV- ja Exceli-vormingusse.

Kõik 12 ekspordikontrolli läbiti edukalt. Skripti korduskäivitatavus on kontrollitud.

## 8. Korratavus ja kvaliteedikontroll

Projekti töövoog põhineb järgmistel põhimõtetel:

- algandmete säilitamine muutmata kujul;
- modulaarne ja kommenteeritud lähtekood;
- dokumenteeritud andmetöötlusotsused;
- automatiseeritud kvaliteedikontroll;
- statistilise ebakindluse kajastamine;
- tarkvarakeskkonna dokumenteerimine;
- tulemuste salvestamise ja tagasilugemise kontroll.

Analüüsi-, visualiseerimis- ja andmesõnastiku skriptide korduskäivitamist on kontrollitud kohalikus töökeskkonnas.

Täielik sõltumatu metoodiline valideerimine ning korratavuse kontroll teises arvutis on veel tegemata.

## 9. Metoodilised piirangud

- Tegemist on läbilõikelise uuringuga.
- Kirjeldavad erinevused ei tõenda põhjuslikke seoseid.
- Ühe päeva toitumisintervjuu ei kirjelda inimese tavapärast pikaajalist toitumist.
- Võimalikud on meenutus- ja alaraporteerimisvead.
- Analüüsivalimi piirangud võivad põhjustada valikunihet.
- Äärmuslike energiaväärtuste tundlikkusanalüüs on tegemata.
- Statistiliste avaldamiskriteeriumide rakendamine vajab sõltumatut valideerimist.
- Andmesõnastiku täielik sõltumatu sisuline audit on tegemata.
- USA rahvastiku tulemusi ei saa otseselt üldistada Eesti rahvastikule.

## 10. Tehisaru kasutamine

Tehisaru kasutati analüüsi kavandamise, statistiliste meetodite õppimise, programmeerimise, kvaliteedikontrolli ja dokumenteerimise toetamiseks.

Analüüs viidi läbi tehisaru juhendamisel. Tehisaru kasutamine ei asenda analüütilist vastutust ega sõltumatut teaduslikku valideerimist.

## 11. Projekti edasine areng

| Tase | Analüütiline fookus | Staatus |
|---|---|---|
| I – V1.0 | Kirjeldav rahvastikuanalüüs | Avaldamise ettevalmistamisel |
| II – V2.0 | Mitmetunnuseline statistiline analüüs | Planeeritud |
| III – V3.0 | Epidemioloogiline analüüs | Planeeritud |
| IV – V4.0 | Integreeritud terviseandmete analüüs | Planeeritud |

## 12. Autor

**Kuldar Pihlapuu**

Iseseisev professionaalse arengu ja rahvastiku terviseandmete analüüsi portfoolioprojekt.

Projekt ei ole Tervise Arengu Instituudi tellitud uuring ega eelretsenseeritud teaduspublikatsioon.


---

## Analüütiline töömetoodika

Projekt demonstreerib terviklikku andmeanalüüsi tööprotsessi:

1. Andmeallikate tuvastamine ja andmete hankimine.
2. Andmekvaliteedi kontroll ja andmete ettevalmistamine.
3. Statistilise metoodika valimine ja rakendamine.
4. Tulemuste usaldusväärsuse hindamine.
5. Visualiseerimine ja sisuline tõlgendamine.
6. Dokumenteerimine ja versioonihaldus.

Rakendatud töömetoodika on ülekantav ka majandus-, sotsiaal- ja teiste valdkondade andmeanalüüsi.

## Projekti visualiseeringud

### 1. Keskmine kehamassiindeks

![Keskmine kehamassiindeks](05_Tulemused/02_Visualiseeringud/01_KMI_keskmine.png)

### 2. Rasvumise osakaal

![Rasvumise osakaal](05_Tulemused/02_Visualiseeringud/02_Rasvumise_osakaal.png)

### 3. Energiatarbimine

![Energiatarbimine](05_Tulemused/02_Visualiseeringud/03_Energiatarbimine.png)

## Analüüsiaruanne ja projektimaterjalid

- [Teaduslik analüüsiaruanne V1.0 (PDF)](07_Aruanne/P01_Analyysiaruanne_v1.0.pdf)
- [R-i lähtekood](03_R_kood/)
- [Andmesõnastik ja metoodiline dokumentatsioon](04_Metainfo/)
- [Statistilised tulemused](05_Tulemused/01_Kirjeldav_statistika/)
- [Analüüsi kordamise juhend](KASUTUSJUHEND.md)

