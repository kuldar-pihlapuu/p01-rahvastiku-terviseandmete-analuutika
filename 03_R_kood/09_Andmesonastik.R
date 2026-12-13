# ============================================================
# P01 - Rahvastiku terviseandmete analüütika
# 09_Andmesonastik.R
#
# Versioon: 1.0
# Kuupäev: 13.12.2026
#
# Eesmärk:
# NHANES 2017-2018 analüüsiandmestiku andmesõnastiku
# koostamine, kontrollimine ja eksportimine.
# ============================================================


# ============================================================
# 1. Ettevalmistus
# ============================================================

# 1.1. Vajalik tarkvarapakett

if (!requireNamespace("openxlsx", quietly = TRUE)) {
  install.packages("openxlsx")
}

library(openxlsx)


# 1.2. Sisendandmestik

andmesonastiku_sisend <- file.path(
  "02_Andmed",
  "02_Vaheandmed",
  "NHANES_2017_2018_analyys.rds"
)

stopifnot(file.exists(andmesonastiku_sisend))

andmesonastiku_andmed <- readRDS(
  andmesonastiku_sisend
)


# 1.3. Analüüsivalim

andmesonastiku_valim <- subset(
  andmesonastiku_andmed,
  Analyysivalim
)


# 1.4. Sisendandmete kontroll

stopifnot(
  nrow(andmesonastiku_andmed) == 9254,
  ncol(andmesonastiku_andmed) == 31,
  nrow(andmesonastiku_valim) == 4614
)

cat("Andmesõnastiku sisendandmed kontrollitud.\n")
cat("Tunnuseid:", ncol(andmesonastiku_andmed), "\n")
cat("Analüüsivalim:", nrow(andmesonastiku_valim), "\n")

# ============================================================
# 2. Andmesõnastiku tehniline struktuur
# ============================================================

# 2.1. Tunnuste tehniline metainfo

andmesonastik <- data.frame(
  Tunnus = names(andmesonastiku_andmed),
  
  Tunnuse_liik = ifelse(
    names(andmesonastiku_andmed) %in% c(
      "Haridus",
      "Sugu",
      "Vanuseruhm",
      "Raseduse_valistus",
      "Analyysivalim",
      "KMI_klass",
      "Energia_kontroll"
    ),
    "Tuletatud",
    "Algne"
  ),
  
  Andmetuup = vapply(
    andmesonastiku_andmed,
    function(x) paste(class(x), collapse = ", "),
    character(1)
  ),
  
  NHANES_kirjeldus = vapply(
    andmesonastiku_andmed,
    function(x) {
      kirjeldus <- attr(x, "label")
      
      if (is.null(kirjeldus)) {
        return("")
      }
      
      as.character(kirjeldus)
    },
    character(1)
  ),
  
  Puuduvad_koguandmestikus = vapply(
    andmesonastiku_andmed,
    function(x) sum(is.na(x)),
    integer(1)
  ),
  
  Puuduvad_analuusivalimis = vapply(
    andmesonastiku_valim,
    function(x) sum(is.na(x)),
    integer(1)
  ),
  
  row.names = NULL,
  stringsAsFactors = FALSE
)


# 2.2. Tehnilise struktuuri kontroll

stopifnot(
  nrow(andmesonastik) == 31,
  sum(andmesonastik$Tunnuse_liik == "Algne") == 24,
  sum(andmesonastik$Tunnuse_liik == "Tuletatud") == 7,
  !anyDuplicated(andmesonastik$Tunnus),
  identical(
    andmesonastik$Tunnus,
    names(andmesonastiku_andmed)
  )
)

print(table(andmesonastik$Tunnuse_liik))

cat("Andmesõnastiku tehniline struktuur loodud.\n")

View(andmesonastik)

# ============================================================
# 3. Tunnuste sisuline metainfo
# ============================================================

# 3.1. Allikandmestikud

andmesonastik$Allikandmestik <- c(
  rep("DEMO_J", 7),
  rep("BMX_J", 4),
  rep("DR1TOT_J", 10),
  rep("DEMO_J", 2),
  "DR1TOT_J",
  rep("DEMO_J", 4),
  "DEMO_J; BMX_J; DR1TOT_J",
  "BMX_J; Analyysivalim",
  "DR1TOT_J"
)


# 3.2. Algsed NHANES-i tunnusekoodid

andmesonastik$NHANES_kood <- c(
  names(andmesonastiku_andmed)[1:24],
  "DMDEDUC2",
  "RIAGENDR",
  "RIDAGEYR",
  "RIAGENDR; RIDAGEYR; RIDEXPRG",
  "RIDAGEYR; DR1DRSTZ; WTDRD1; BMXBMI; RIAGENDR; RIDEXPRG",
  "BMXBMI",
  "DR1TKCAL"
)


# 3.3. Eestikeelsed kirjeldused

andmesonastik$Kirjeldus <- c(
  "Uuringus osaleja unikaalne tunnus",
  "Vanus esmasel küsitlusel",
  "Sugu",
  "Rassiline ja etniline kuuluvus NHANES-i klassifikatsioonis",
  "Rasedusseisund terviseuuringu ajal",
  "Täiskasvanu haridustase",
  "Perekonna sissetuleku suhe vaesuspiiri",
  "Kehakaal",
  "Kehapikkus seistes",
  "Kehamassiindeks",
  "Vööümbermõõt",
  "Esimese päeva energiatarbimine",
  "Esimese päeva valgutarbimine",
  "Esimese päeva süsivesikute tarbimine",
  "Esimese päeva rasvatarbimine",
  "Esimese päeva suhkrute kogutarbimine",
  "Esimese päeva kiudainete tarbimine",
  "Esimese päeva küllastunud rasvhapete tarbimine",
  "Esimese päeva naatriumitarbimine",
  "Esimese päeva alkoholitarbimine",
  "Esimese päeva toitumisuuringu valimikaal",
  "Varjatud dispersioonihindamise pseudo-PSU",
  "Varjatud dispersioonihindamise pseudostratum",
  "Esimese päeva toitumisintervjuu staatus",
  "Puhastatud haridustaseme tunnus",
  "Soo kategooriline tunnus",
  "Täiskasvanute vanuserühm",
  "Rasedusega seotud välistamiskriteerium",
  "Lõplikku analüüsivalimisse kuulumine",
  "Täiskasvanute kehamassiindeksi kategooria",
  "Äärmusliku energiatarbimise kontrolltunnus"
)


# 3.4. Mõõtühikud

andmesonastik$Mootuhik <- c(
  "Puudub",
  "aasta",
  "Kategooria",
  "Kategooria",
  "Kategooria",
  "Kategooria",
  "Suhtarv",
  "kg",
  "cm",
  "kg/m2",
  "cm",
  "kcal",
  rep("g", 6),
  "mg",
  "g",
  "Valimikaal",
  "Kood",
  "Kood",
  "Kategooria",
  rep("Kategooria", 3),
  "TRUE/FALSE",
  "TRUE/FALSE",
  "Kategooria",
  "TRUE/FALSE"
)


# 3.5. Kontroll

stopifnot(
  nrow(andmesonastik) == 31,
  ncol(andmesonastik) == 10,
  !anyNA(andmesonastik$Kirjeldus),
  all(nzchar(andmesonastik$Kirjeldus)),
  all(nzchar(andmesonastik$NHANES_kood)),
  all(nzchar(andmesonastik$Allikandmestik))
)

print(
  andmesonastik[, c(
    "Tunnus",
    "Allikandmestik",
    "Kirjeldus",
    "Mootuhik"
  )],
  row.names = FALSE
)

cat("Sisuline metainfo lisatud.\n")

dim(andmesonastik)

# ============================================================
# 4. Tunnuste kodeeringud ja teisendusreeglid
# ============================================================

# 4.1. Kategooriad ja kodeeringud

kodeeringud <- c(
  SEQN = "Unikaalne osaleja identifikaator",
  RIDAGEYR = "0-79; 80 = 80-aastane või vanem",
  RIAGENDR = "1 = Mees; 2 = Naine",
  RIDRETH3 = paste(
    "1 = Mehhiko päritolu ameeriklane;",
    "2 = Muu hispaania päritolu;",
    "3 = Mittehispaanlasest valge;",
    "4 = Mittehispaanlasest mustanahaline;",
    "6 = Mittehispaanlasest Aasia päritolu;",
    "7 = Muu, sh mitmerassiline"
  ),
  RIDEXPRG = paste(
    "1 = Rase;",
    "2 = Ei ole rase;",
    "3 = Rasedusseisund teadmata"
  ),
  DMDEDUC2 = paste(
    "1 = Alla 9. klassi;",
    "2 = 9.-11. klass;",
    "3 = Keskkool või GED;",
    "4 = Mõningane kolledžiharidus või associate degree;",
    "5 = Kolledži lõpetanud või kõrgem;",
    "7 = Keeldus vastamast;",
    "9 = Ei tea"
  ),
  INDFMPIR = "Suhtarv 0-5; 5 = 5 või rohkem",
  WTDRD1 = "Positiivne kaal; 0 = nullkaal",
  SDMVPSU = "1; 2",
  SDMVSTRA = "134-148",
  DR1DRSTZ = paste(
    "1 = Usaldusväärne ja nõuetele vastav;",
    "2 = Ebausaldusväärne või nõuetele mittevastav;",
    "4 = Andmeid ei saadud;",
    "5 = Ei osalenud"
  ),
  Haridus = "DMDEDUC2 kehtivad koodid 1-5",
  Sugu = "Mees; Naine",
  Vanuseruhm = "20-39; 40-59; 60+",
  Raseduse_valistus = "TRUE = Välistada; FALSE = Mitte välistada",
  Analyysivalim = "TRUE = Kuulub valimisse; FALSE = Ei kuulu",
  KMI_klass = paste(
    "Alakaal: [0;18.5);",
    "Normaalkaal: [18.5;25);",
    "Ulekaal: [25;30);",
    "Rasvumine: 30 või rohkem"
  ),
  Energia_kontroll = "TRUE = Alla 500 või üle 5000 kcal; FALSE = Muu"
)

andmesonastik$Kodeering <- "Arvuline mõõdetud või hinnatud väärtus"

indeks <- match(
  names(kodeeringud),
  andmesonastik$Tunnus
)

stopifnot(!anyNA(indeks))

andmesonastik$Kodeering[indeks] <- unname(kodeeringud)


# 4.2. Puuduvate väärtuste käsitlus

puuduvate_kasitlus <- c(
  RIDEXPRG = paste(
    "NA võib olla struktuurne.",
    "20-44-aastastel naistel põhjustab NA",
    "analüüsivalimist välistamise."
  ),
  DMDEDUC2 = "Algsed koodid säilitatud; puhastamine tunnuses Haridus.",
  INDFMPIR = "NA säilitatud; ei ole valimi välistamiskriteerium.",
  BMXBMI = "Puuduv KMI välistab põhianalüüsist.",
  BMXWAIST = "NA säilitatud; ei ole valimi välistamiskriteerium.",
  WTDRD1 = "Puuduv või mittepositiivne kaal välistab analüüsist.",
  DR1DRSTZ = "Analüüsi kaasatakse ainult kood 1.",
  Haridus = "Kõik väärtused peale koodide 1-5 teisendatakse NA-ks.",
  Vanuseruhm = "Alla 20-aastastel NA.",
  Raseduse_valistus = "Puuduv rasedusseisund sisaldub välistamisreeglis.",
  Analyysivalim = "Loogiline tunnus; puuduvad väärtused puuduvad.",
  KMI_klass = "Väljaspool lõplikku analüüsivalimit NA.",
  Energia_kontroll = "Puuduva energiatarbimise korral NA."
)

andmesonastik$Puuduvate_kasitlus <-
  "NA säilitatud; imputatsiooni ei rakendatud."

indeks <- match(
  names(puuduvate_kasitlus),
  andmesonastik$Tunnus
)

stopifnot(!anyNA(indeks))

andmesonastik$Puuduvate_kasitlus[indeks] <-
  unname(puuduvate_kasitlus)


# 4.3. Arvutused ja teisendused

teisendused <- c(
  BMXBMI = "NHANES-i arvutatud KMI; projektis uuesti ei arvutatud.",
  Haridus = "DMDEDUC2: säilitatakse koodid 1-5, muud väärtused NA.",
  Sugu = "RIAGENDR teisendatakse faktoriks: 1 = Mees, 2 = Naine.",
  Vanuseruhm = "cut(RIDAGEYR, breaks = c(20,40,60,Inf), right = FALSE)",
  Raseduse_valistus = paste(
    "RIAGENDR == 2 &",
    "RIDAGEYR >= 20 & RIDAGEYR <= 44 &",
    "(is.na(RIDEXPRG) | RIDEXPRG != 2)"
  ),
  Analyysivalim = paste(
    "RIDAGEYR >= 20 & DR1DRSTZ %in% 1 &",
    "!is.na(WTDRD1) & WTDRD1 > 0 &",
    "!is.na(BMXBMI) & !Raseduse_valistus"
  ),
  KMI_klass = paste(
    "cut(if_else(Analyysivalim, BMXBMI, NA_real_),",
    "breaks = c(0,18.5,25,30,Inf), right = FALSE)"
  ),
  Energia_kontroll = "DR1TKCAL < 500 | DR1TKCAL > 5000"
)

andmesonastik$Teisendus <-
  "Algne NHANES-i väärtus; projektis ümber ei kodeeritud."

indeks <- match(
  names(teisendused),
  andmesonastik$Tunnus
)

stopifnot(!anyNA(indeks))

andmesonastik$Teisendus[indeks] <-
  unname(teisendused)


# 4.4. Täiendatud andmesõnastiku kontroll

stopifnot(
  nrow(andmesonastik) == 31,
  ncol(andmesonastik) == 13,
  all(nzchar(andmesonastik$Kodeering)),
  all(nzchar(andmesonastik$Puuduvate_kasitlus)),
  all(nzchar(andmesonastik$Teisendus))
)

cat("Kodeeringud ja teisendusreeglid lisatud.\n")

dim(andmesonastik)

# ============================================================
# 5. Analüütilised rollid ja allikaviited
# ============================================================

# 5.1. Analüütilised rollid

rollid <- c(
  SEQN = "Identifikaator; andmestike ühendamise võti",
  RIDAGEYR = "Valimi kaasamiskriteerium; vanuserühma alus",
  RIAGENDR = "Rühmitamistunnuse ja välistamisreegli alus",
  RIDRETH3 = "Rahvastikurühmade võrdlemise alus",
  RIDEXPRG = "Valimi välistamiskriteeriumi alus",
  DMDEDUC2 = "Haridustaseme algtunnus",
  INDFMPIR = "Sotsiaalmajanduslik taust; I tasemel varutunnus",
  BMXWT = "Kirjeldava statistika tulemusnäitaja",
  BMXHT = "Antropomeetriline varutunnus",
  BMXBMI = "Peamine tervisenäitaja; kaasamiskriteerium",
  BMXWAIST = "Antropomeetriline varutunnus",
  DR1TKCAL = "Toitumisnäitaja; energiatarbimise kontroll",
  DR1TPROT = "Toitumisnäitaja",
  DR1TCARB = "Toitumisnäitaja",
  DR1TTFAT = "Toitumisnäitaja",
  DR1TSUGR = "Toitumisnäitaja",
  DR1TFIBE = "Toitumisnäitaja",
  DR1TSFAT = "Toitumisnäitaja",
  DR1TSODI = "Toitumisnäitaja",
  DR1TALCO = "Toitumisnäitaja",
  WTDRD1 = "Valimikaal; kaalutud rahvastikuhinnangud",
  SDMVPSU = "Valimidisaini klastertunnus",
  SDMVSTRA = "Valimidisaini kihistamistunnus",
  DR1DRSTZ = "Valimi kaasamiskriteerium",
  Haridus = "Haridusrühmade moodustamise alus",
  Sugu = "Rahvastikurühmade rühmitamistunnus",
  Vanuseruhm = "Rahvastikurühmade rühmitamistunnus",
  Raseduse_valistus = "Valimi välistamistunnus",
  Analyysivalim = "Lõpliku analüüsivalimi määratlus",
  KMI_klass = "KMI kategooriate osakaalude hindamine",
  Energia_kontroll = "Kvaliteedikontroll; ei välista valimist"
)

stopifnot(
  setequal(names(rollid), andmesonastik$Tunnus)
)

andmesonastik$Analyutiline_roll <-
  unname(rollid[andmesonastik$Tunnus])


# 5.2. Ametlikud metainfo allikad

allikad <- c(
  DEMO_J = paste0(
    "https://wwwn.cdc.gov/Nchs/Data/Nhanes/",
    "Public/2017/DataFiles/DEMO_J.htm"
  ),
  BMX_J = paste0(
    "https://wwwn.cdc.gov/Nchs/Data/Nhanes/",
    "Public/2017/DataFiles/BMX_J.htm"
  ),
  DR1TOT_J = paste0(
    "https://wwwn.cdc.gov/Nchs/Data/Nhanes/",
    "Public/2017/DataFiles/DR1TOT_J.htm"
  )
)

andmesonastik$Metainfo_allikas <- vapply(
  andmesonastik$Allikandmestik,
  function(x) {
    failid <- trimws(strsplit(x, ";")[[1]])
    failid <- intersect(failid, names(allikad))
    paste(unname(allikad[failid]), collapse = "; ")
  },
  character(1)
)


# 5.3. Projekti lähtekoodi viited

andmesonastik$Lahtekood <- ifelse(
  andmesonastik$Tunnuse_liik == "Tuletatud",
  "03_R_kood/05_Analyysiandmestik.R",
  paste(
    "03_R_kood/02_Andmete_importimine.R;",
    "03_R_kood/04_Andmete_uhendamine.R;",
    "03_R_kood/05_Analyysiandmestik.R"
  )
)

disaini_indeks <- andmesonastik$Tunnus %in%
  c("WTDRD1", "SDMVPSU", "SDMVSTRA")

andmesonastik$Lahtekood[disaini_indeks] <- paste(
  andmesonastik$Lahtekood[disaini_indeks],
  "03_R_kood/06_Valimidisain.R",
  sep = "; "
)


# 5.4. Metoodilised täpsustused

andmesonastik$Metoodiline_markus <-
  "Eraldi metoodiline märkus puudub."

markused <- c(
  SEQN = "Ühendamisvõti kõigis kolmes algandmestikus.",
  RIDAGEYR = "80-aastaste ja vanemate täpne vanus ei ole avalik.",
  RIDEXPRG = "Avalik rasedusseisund on esitatud 20-44-aastastel naistel.",
  Haridus = "Hariduspõhises analüüsis kasutatakse 4607 osalejat.",
  BMXBMI = "NHANES arvutas KMI: kaal kg / pikkus m ruudus; ümardatud ühe kümnendkohani.",
  WTDRD1 = "Kasutatakse esimese päeva toitumisandmete valimikaalu.",
  SDMVPSU = "Kasutatakse koos kihistamistunnusega SDMVSTRA.",
  SDMVSTRA = "15 kihti; igas kihis kaks pseudo-PSU-d.",
  Raseduse_valistus = paste(
    "Viimases valikuetapis välistati 77 naist:",
    "48 rasedat ja 29 teadmata rasedusseisundiga."
  ),
  Analyysivalim = "Lõplik kaalumata valimimaht 4614.",
  Energia_kontroll = paste(
    "Äärmuslikud väärtused märgistati, kuid säilitati.",
    "Tundlikkusanalüüs jääb järgmistesse analüüsietappidesse."
  )
)

andmesonastik$Metoodiline_markus[
  match(names(markused), andmesonastik$Tunnus)
] <- unname(markused)

toitumise_indeks <- grepl(
  "^DR1T",
  andmesonastik$Tunnus
)

andmesonastik$Metoodiline_markus[toitumise_indeks] <-
  paste(
    "Ühe 24 tunni toitumisintervjuu põhjal hinnatud",
    "tarbimine toidust ja joogist;",
    "ei väljenda individuaalset tavapärast tarbimist."
  )


# 5.5. Sisulise metainfo kontroll

stopifnot(
  nrow(andmesonastik) == 31,
  ncol(andmesonastik) == 17,
  !anyNA(andmesonastik$Analyutiline_roll),
  all(nzchar(andmesonastik$Analyutiline_roll)),
  all(nzchar(andmesonastik$Metainfo_allikas)),
  all(nzchar(andmesonastik$Lahtekood))
)

cat("Analüütilised rollid ja allikaviited lisatud.\n")

dim(andmesonastik)

# ============================================================
# 6. Täiendavad analüüsitunnused
# ============================================================

abitunnused <- data.frame(
  Tunnus = c(
    "Haridustase",
    "Etniline_ryhm",
    "KMI_indikaator"
  ),
  
  Algtunnus = c(
    "Haridus",
    "RIDRETH3",
    "KMI_klass"
  ),
  
  Andmetuup = c(
    "factor",
    "factor",
    "numeric"
  ),
  
  Kirjeldus = c(
    "Haridustaseme kategooriline tunnus",
    "Etnilise ja rassilise kuuluvuse kategooriline tunnus",
    "Valitud KMI kategooriasse kuulumise indikaator"
  ),
  
  Kodeering = c(
    paste(
      "1 = Alla 9. klassi;",
      "2 = Lõpetamata keskkool;",
      "3 = Keskharidus või GED;",
      "4 = Osaline kõrgharidus või AA;",
      "5 = Lõpetatud kõrgharidus või kõrgem"
    ),
    
    paste(
      "1 = Mehhiko päritolu ameeriklased;",
      "2 = Muu hispaania päritolu;",
      "3 = Mittehispaania päritolu valged;",
      "4 = Mittehispaania päritolu mustanahalised;",
      "6 = Mittehispaania päritolu aasialased;",
      "7 = Muud ja mitmerassilised"
    ),
    
    "0 = Ei kuulu valitud kategooriasse; 1 = Kuulub"
  ),
  
  Puuduvate_kasitlus = c(
    "Puuduv haridustase jääb NA-ks; haridusrühmade analüüsist välja",
    "Puuduv või kodeeringuväline väärtus muutub NA-ks",
    "Puuduv KMI kategooria annab NA"
  ),
  
  Analyutiline_roll = c(
    "Rühmitamistunnus",
    "Rühmitamistunnus",
    "Osakaalu ja standardvea hindamise abitunnus"
  ),
  
  Lahtekood = rep(
    "03_R_kood/07_Kirjeldav_statistika.R",
    3
  ),
  
  stringsAsFactors = FALSE
)


# 6.1. Abitunnuste kontroll

stopifnot(
  nrow(abitunnused) == 3,
  ncol(abitunnused) == 8,
  !anyNA(abitunnused),
  !anyDuplicated(abitunnused$Tunnus),
  all(abitunnused$Algtunnus %in%
        andmesonastik$Tunnus)
)

cat("Täiendavad analüüsitunnused dokumenteeritud.\n")

dim(abitunnused)

# ============================================================
# 7. Andmesõnastiku eksportimine
# ============================================================

# 7.1. Väljundkaust ja failinimed

metainfo_kaust <- "04_Metainfo"

dir.create(
  metainfo_kaust,
  recursive = TRUE,
  showWarnings = FALSE
)

andmesonastiku_csv <- file.path(
  metainfo_kaust,
  "P01_Andmesonastik_v1.0.csv"
)

abitunnuste_csv <- file.path(
  metainfo_kaust,
  "P01_Andmesonastik_abitunnused_v1.0.csv"
)

andmesonastiku_xlsx <- file.path(
  metainfo_kaust,
  "P01_Andmesonastik_v1.0.xlsx"
)


# 7.2. CSV-failide eksportimine

write.csv2(
  andmesonastik,
  andmesonastiku_csv,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

write.csv2(
  abitunnused,
  abitunnuste_csv,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)


# 7.3. Exceli töövihiku loomine

wb <- createWorkbook()

addWorksheet(wb, "Andmesõnastik")
addWorksheet(wb, "Abitunnused")

writeDataTable(
  wb,
  "Andmesõnastik",
  andmesonastik,
  tableStyle = "TableStyleMedium2"
)

writeDataTable(
  wb,
  "Abitunnused",
  abitunnused,
  tableStyle = "TableStyleMedium2"
)


# 7.4. Exceli vormistamine

tekstistiil <- createStyle(
  wrapText = TRUE,
  valign = "top"
)

paise_stiil <- createStyle(
  wrapText = TRUE,
  valign = "center",
  textDecoration = "bold",
  fontColour = "#FFFFFF",
  fgFill = "#4472C4"
)

# Veergude laiused vastavalt sisule

laiused_pohitabel <- c(
  24, 16, 16, 42, 23, 23,
  22, 20, 45, 16, 65, 65,
  65, 45, 55, 55, 65
)

laiused_abitunnused <- c(
  24, 20, 16, 45, 65, 55, 45, 55
)

for (leht in c("Andmesõnastik", "Abitunnused")) {
  
  tabel <- if (leht == "Andmesõnastik") {
    andmesonastik
  } else {
    abitunnused
  }
  
  laiused <- if (leht == "Andmesõnastik") {
    laiused_pohitabel
  } else {
    laiused_abitunnused
  }
  
  stopifnot(length(laiused) == ncol(tabel))
  
  # Päiserea ja esimese veeru fikseerimine
  
  freezePane(
    wb,
    leht,
    firstRow = TRUE,
    firstCol = TRUE
  )
  
  # Veergude laiused
  
  setColWidths(
    wb,
    leht,
    cols = seq_len(ncol(tabel)),
    widths = laiused
  )
  
  # Päiserea vormistamine
  
  addStyle(
    wb,
    leht,
    style = paise_stiil,
    rows = 1,
    cols = seq_len(ncol(tabel)),
    gridExpand = TRUE,
    stack = TRUE
  )
  
  setRowHeights(
    wb,
    leht,
    rows = 1,
    heights = 36
  )
  
  # Andmeridade vormistamine
  
  addStyle(
    wb,
    leht,
    style = tekstistiil,
    rows = 2:(nrow(tabel) + 1),
    cols = seq_len(ncol(tabel)),
    gridExpand = TRUE,
    stack = TRUE
  )
  
  # Ridade kõrguse hindamine teksti pikkuse järgi
  
  rea_korgused <- vapply(
    seq_len(nrow(tabel)),
    function(i) {
      
      tekstid <- as.character(
        unlist(tabel[i, ], use.names = FALSE)
      )
      
      tekstid[is.na(tekstid)] <- ""
      
      ridade_arv <- vapply(
        seq_along(tekstid),
        function(j) {
          max(
            1,
            length(
              strwrap(
                tekstid[j],
                width = max(
                  5,
                  floor(laiused[j] * 0.8)
                )
              )
            )
          )
        },
        numeric(1)
      )
      
      max(30, max(ridade_arv) * 16 + 10)
    },
    numeric(1)
  )
  
  setRowHeights(
    wb,
    leht,
    rows = 2:(nrow(tabel) + 1),
    heights = rea_korgused
  )
}

# Vormistatud Exceli faili salvestamine

saveWorkbook(
  wb,
  andmesonastiku_xlsx,
  overwrite = TRUE
)

cat("Exceli vormistus optimeeritud.\n")


# 7.5. Väljundfailide esmane kontroll

andmesonastiku_failid <- c(
  andmesonastiku_csv,
  abitunnuste_csv,
  andmesonastiku_xlsx
)

stopifnot(
  all(file.exists(andmesonastiku_failid)),
  all(file.info(andmesonastiku_failid)$size > 0)
)

print(
  file.info(andmesonastiku_failid)[, "size", drop = FALSE]
)

cat("\nAndmesõnastiku kolm väljundfaili loodud.\n")

# ============================================================
# 8. Andmesõnastiku kvaliteedikontroll
# ============================================================

# 8.1. CSV-failide tagasilugemine

andmesonastik_csv_kontroll <- read.csv2(
  andmesonastiku_csv,
  fileEncoding = "UTF-8",
  stringsAsFactors = FALSE,
  colClasses = "character",
  na.strings = NULL
)

abitunnused_csv_kontroll <- read.csv2(
  abitunnuste_csv,
  fileEncoding = "UTF-8",
  stringsAsFactors = FALSE,
  colClasses = "character",
  na.strings = NULL
)


# 8.2. Exceli töölehtede tagasilugemine

andmesonastik_xlsx_kontroll <- read.xlsx(
  andmesonastiku_xlsx,
  sheet = "Andmesõnastik",
  skipEmptyRows = FALSE,
  skipEmptyCols = FALSE
)

abitunnused_xlsx_kontroll <- read.xlsx(
  andmesonastiku_xlsx,
  sheet = "Abitunnused",
  skipEmptyRows = FALSE,
  skipEmptyCols = FALSE
)


# 8.3. Tabelite võrdlemise funktsioon

vordle_tabeleid <- function(originaal, eksporditud) {
  
  normaliseeri <- function(tabel) {
    tabel[] <- lapply(tabel, function(x) {
      x <- as.character(x)
      x[is.na(x)] <- ""
      enc2utf8(x)
    })
    tabel
  }
  
  c(
    Mootmed = identical(
      dim(originaal),
      dim(eksporditud)
    ),
    
    Veerunimed = identical(
      names(originaal),
      names(eksporditud)
    ),
    
    Sisu = identical(
      normaliseeri(originaal),
      normaliseeri(eksporditud)
    )
  )
}


# 8.4. Kõigi väljundtabelite kontroll

andmesonastiku_ekspordi_kontroll <- rbind(
  
  Pohitabel_CSV = vordle_tabeleid(
    andmesonastik,
    andmesonastik_csv_kontroll
  ),
  
  Abitunnused_CSV = vordle_tabeleid(
    abitunnused,
    abitunnused_csv_kontroll
  ),
  
  Pohitabel_XLSX = vordle_tabeleid(
    andmesonastik,
    andmesonastik_xlsx_kontroll
  ),
  
  Abitunnused_XLSX = vordle_tabeleid(
    abitunnused,
    abitunnused_xlsx_kontroll
  )
)

print(andmesonastiku_ekspordi_kontroll)

stopifnot(
  all(andmesonastiku_ekspordi_kontroll)
)

cat("\nKõik andmesõnastiku ekspordikontrollid läbitud.\n")