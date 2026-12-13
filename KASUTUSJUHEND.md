# Analüüsi kordamise juhend

## 1. Eesmärk

Juhend kirjeldab P01 projekti I taseme statistilise analüüsi kordamist NHANES 2017–2018 andmetel.

Töövoog hõlmab andmete hankimist, ettevalmistamist, kompleksse valimidisaini rakendamist, kirjeldavat statistikat, visualiseerimist ja andmesõnastiku koostamist.

## 2. Vajalik tarkvara

- R
- RStudio (soovituslik)
- Internetiühendus algandmete ja R-i pakettide hankimiseks

R-i ametlik allalaadimine:

https://cran.r-project.org/

RStudio:

https://posit.co/download/rstudio-desktop/

## 3. Vajalikud R-i paketid

Paigalda R-i konsoolis järgmised paketid:

```r
install.packages(c(
  "haven",
  "dplyr",
  "survey",
  "ggplot2",
  "openxlsx"
))
```

Kasutatud tarkvara ja pakettide versioonid on dokumenteeritud metainfo failides.

## 4. Projekti allalaadimine

GitHubi repositooriumi avalehel vali:

Code → Download ZIP

Paki ZIP-fail lahti ning määra RStudio töökataloogiks projekti juurkaust.

Töökataloogi kontrollimiseks kasuta:

```r
getwd()
list.files()
```

Töökataloog peab sisaldama kausta `03_R_kood`.

## 5. Andmekaustade ettevalmistamine

Analüüs kasutab suhtelisi failiteid.

Enne skriptide käivitamist loo vajalikud andmekaustad:

```r
dir.create(
  "02_Andmed/01_Algandmed",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "02_Andmed/02_Vaheandmed",
  recursive = TRUE,
  showWarnings = FALSE
)
```

Algandmed ja analüüsi vaheandmed hoitakse eraldi.

Algandmeid ei muudeta käsitsi.

## 6. Analüüsi käivitamine

Käivita skriptid projekti juurkaustast järgmises järjekorras.

```r
source("03_R_kood/01_Andmete_hankimine.R")
source("03_R_kood/02_Andmete_importimine.R")
source("03_R_kood/03_Andmete_kontroll.R")
source("03_R_kood/04_Andmete_uhendamine.R")
source("03_R_kood/05_Analyysiandmestik.R")
source("03_R_kood/06_Valimidisain.R")
source("03_R_kood/07_Kirjeldav_statistika.R")
source("03_R_kood/08_Visualiseerimine.R")
source("03_R_kood/09_Andmesonastik.R")
```

Esimesel kordamisel on soovitatav käivitada skriptid ükshaaval ning kontrollida iga etapi konsooliväljundit.

Vea ilmnemisel tuleb enne järgmise skripti käivitamist tuvastada ja lahendada selle põhjus.

## 7. Analüüsi töövoog

| Etapp | Tegevus |
|---|---|
| 01 | NHANES-i algandmete hankimine |
| 02 | Andmete importimine R-i |
| 03 | Andmete esmane kontroll |
| 04 | Andmestike ühendamine |
| 05 | Analüüsiandmestiku moodustamine |
| 06 | Kompleksse valimidisaini rakendamine |
| 07 | Kaalutud kirjeldav statistika |
| 08 | Statistilised visualiseeringud |
| 09 | Andmesõnastiku koostamine ja eksport |

## 8. Oodatavad kontrolltulemused

| Kontrollitav näitaja | Oodatav tulemus |
|---|---:|
| Algandmestiku osalejad | 9254 |
| Lõplik analüüsivalim | 4614 |
| Analüüsiandmestiku tunnused | 31 |
| Dokumenteeritud abitunnused | 3 |
| Andmesõnastikus dokumenteeritud tunnused kokku | 34 |
| Statistilised joonised | 3 |
| Andmesõnastiku ekspordikontrollid | 12 |

Võrdle genereeritud statistilisi tulemusi repositooriumis avaldatud kontrollitud väljunditega.

## 9. Väljundfailid

Analüüsi käigus luuakse järgmised väljundid:

- puhastatud analüüsiandmestik;
- valimi kujunemise dokumentatsioon;
- valimidisaini objektid;
- kaalutud statistiliste hinnangute tabelid;
- statistiliste hinnangute kvaliteedikontrolli tabelid;
- statistilised joonised;
- andmesõnastik CSV- ja Exceli-vormingus.

Andmesõnastik genereeritakse skriptiga
`09_Andmesonastik.R`.

Andmesõnastiku väljundid salvestatakse kausta
`04_Metainfo`.

Statistilised tulemused ja joonised salvestatakse
kausta `05_Tulemused` vastavatesse alamkaustadesse.

## 10. Tarkvarakeskkonna kontroll

Kasutatud R-i ja pakettide versioonide kontrollimiseks:

```r
sessionInfo()
```

Erinevad tarkvaraversioonid võivad mõjutada analüüsi tehnilist käitumist, arvutustäpsust ja jooniste vormistust.

## 11. Korratavuse ja valideerimise hetkeseis

Skriptide korduskäivitamist on kontrollitud projekti algses töökeskkonnas.

Tervikliku töövoo sõltumatu kordamine teises arvutis on veel tegemata.

Samuti vajavad sõltumatut kontrolli statistiliste meetodite rakendamine, avaldamiskriteeriumid ja andmesõnastiku sisuline vastavus NHANES-i originaaldokumentatsioonile.

Käesolev juhend ei tähenda sõltumatu valideerimise lõpetamist.

## 12. Tulemuste tõlgendamine

Tulemused on kaalutud kirjeldavad statistilised hinnangud.

Rahvastikurühmade erinevuste statistilist olulisust ei ole I analüüsitasemel testitud.

USA rahvastiku tulemusi ei saa otseselt üldistada Eesti rahvastikule.

Täiendavad metoodilised piirangud on kirjeldatud README-s ja teaduslikus analüüsiaruandes.
