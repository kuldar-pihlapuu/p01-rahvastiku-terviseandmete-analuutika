
# ============================================================
# P01 - Rahvastiku terviseandmete analüütika
# 05 - Analüüsiandmestiku koostamine
# Andmeallikas: NHANES 2017-2018
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# ============================================================


# 1. Ühendatud andmestiku laadimine ----------------------------

sisendfail <- "02_Andmed/02_Vaheandmed/NHANES_2017_2018_uhendatud.rds"

# Kontrollime sisendfaili olemasolu
stopifnot(file.exists(sisendfail))

# Laadime ühendatud andmestiku
nhanes_uhendatud <- readRDS(sisendfail)

# Kontrollime andmestiku mõõtmeid
dim(nhanes_uhendatud)


# 2. Analüüsiks vajalike tunnuste valimine ---------------------

library(dplyr)

# Määratleme vajalikud tunnused
valitud_tunnused <- c(
  
  # Identifikaator
  "SEQN",
  
  # Demograafilised tunnused
  "RIDAGEYR", "RIAGENDR", "RIDRETH3", "RIDEXPRG",
  
  # Sotsiaalmajanduslikud tunnused
  "DMDEDUC2", "INDFMPIR",
  
  # Kehamõõtmised
  "BMXWT", "BMXHT", "BMXBMI", "BMXWAIST",
  
  # Toitumisnäitajad
  "DR1TKCAL", "DR1TPROT", "DR1TCARB",
  "DR1TTFAT", "DR1TSUGR", "DR1TFIBE",
  "DR1TSFAT", "DR1TSODI", "DR1TALCO",
  
  # Valimidisain ja andmekvaliteet
  "WTDRD1", "SDMVPSU", "SDMVSTRA", "DR1DRSTZ"
)

# Kontrollime valitud tunnuste arvu
length(valitud_tunnused)

# Kontrollime, kas kõik tunnused on andmestikus olemas
puuduvad_tunnused <- setdiff(
  valitud_tunnused,
  names(nhanes_uhendatud)
)

print(puuduvad_tunnused)

# Peatame skripti, kui mõni tunnus puudub
stopifnot(length(puuduvad_tunnused) == 0)

# Moodustame analüüsiandmestiku
nhanes_analyys <- nhanes_uhendatud %>%
  select(all_of(valitud_tunnused))

# Kontrollime analüüsiandmestiku mõõtmeid
dim(nhanes_analyys)


# 3. Andmestruktuuri ja puuduvate väärtuste kontroll ----------

# Kontrollime andmestiku struktuuri
str(nhanes_analyys)

# Koostame puuduvate väärtuste ülevaate
puuduvate_vaartuste_tabel <- data.frame(
  Tunnus = names(nhanes_analyys),
  Puuduvad = colSums(is.na(nhanes_analyys)),
  Olemas = colSums(!is.na(nhanes_analyys)),
  Puuduvad_protsent = round(
    colMeans(is.na(nhanes_analyys)) * 100, 2
  )
)

# Kuvame puuduvate väärtuste tabeli
print(puuduvate_vaartuste_tabel, row.names = FALSE)


# 4. Uurimisküsimus ja analüüsivalim --------------------------

# Projekti üldine uurimisküsimus:
# Kuidas on rahvastiku toitumine seotud tervisenäitajatega
# ning kuidas erinevad need seosed demograafiliste ja
# sotsiaalmajanduslike rühmade vahel?

# Esimese portfelliversiooni uurimisküsimus:
# Kuidas on USA vähemalt 20-aastaste täiskasvanute esimese
# päeva toitumisintervjuul hinnatud energia- ja toitainete
# tarbimine seotud kehamassiindeksiga, arvestades
# demograafilisi ja sotsiaalmajanduslikke tegureid?


# Esialgse analüüsivalimi moodustamine

# 1. Vähemalt 20-aastased osalejad
valim_1 <- nhanes_analyys %>%
  filter(RIDAGEYR >= 20)

# 2. Usaldusväärne toitumisintervjuu
valim_2 <- valim_1 %>%
  filter(DR1DRSTZ == 1)

# 3. Positiivne toitumise valimikaal
valim_3 <- valim_2 %>%
  filter(!is.na(WTDRD1), WTDRD1 > 0)

# 4. Kehamassiindeksi olemasolu
valim_4 <- valim_3 %>%
  filter(!is.na(BMXBMI))


# Analüüsivalimi kujunemise tabel

valimi_kujunemine <- data.frame(
  Etapp = c(
    "Kõik osalejad",
    "Vanus 20+",
    "Usaldusväärne toitumisintervjuu",
    "Positiivne valimikaal",
    "KMI olemas"
  ),
  Osalejaid = c(
    nrow(nhanes_analyys),
    nrow(valim_1),
    nrow(valim_2),
    nrow(valim_3),
    nrow(valim_4)
  )
)

# Arvutame igas etapis välja jäänud osalejate arvu
valimi_kujunemine$Valja_jaanud <- c(
  0, -diff(valimi_kujunemine$Osalejaid)
)

# Arvutame allesjäänud osalejate osakaalu
valimi_kujunemine$Alles_protsent <- round(
  valimi_kujunemine$Osalejaid /
    nrow(nhanes_analyys) * 100, 2
)

# Kuvame tulemused
print(valimi_kujunemine, row.names = FALSE)


# 5. Andmete puhastamine ja kodeeringud ----------------------

# 5.1. Kategooriliste tunnuste kontroll

# Sugu
print(table(valim_4$RIAGENDR, useNA = "always"))

# Rahvastikurühm
print(table(valim_4$RIDRETH3, useNA = "always"))

# Haridustase
print(table(valim_4$DMDEDUC2, useNA = "always"))

# Raseduse staatus
print(table(valim_4$RIDEXPRG, useNA = "always"))

# Raseduse staatus 20-44-aastastel naistel
print(
  valim_4 %>%
    filter(
      RIAGENDR == 2,
      RIDAGEYR >= 20,
      RIDAGEYR <= 44
    ) %>%
    count(RIDEXPRG)
)


# 5.2. Arvuliste tunnuste väärtusvahemike kontroll

print(
  summary(
    valim_4 %>%
      select(
        RIDAGEYR, INDFMPIR,
        BMXWT, BMXHT, BMXBMI, BMXWAIST,
        DR1TKCAL, DR1TPROT, DR1TCARB,
        DR1TTFAT, DR1TSUGR, DR1TFIBE,
        DR1TSFAT, DR1TSODI, DR1TALCO
      )
  )
)


# 5.3. Andmete puhastamine ja tuletatud tunnused

nhanes_puhastatud <- nhanes_analyys %>%
  mutate(
    
    # Haridustaseme erikoodide puhastamine
    Haridus = if_else(
      DMDEDUC2 %in% c(1, 2, 3, 4, 5),
      DMDEDUC2,
      NA_real_
    ),
    
    # Soo kodeerimine
    Sugu = factor(
      RIAGENDR,
      levels = c(1, 2),
      labels = c("Mees", "Naine")
    ),
    
    # Vanuserühmade moodustamine
    Vanuseruhm = cut(
      RIDAGEYR,
      breaks = c(20, 40, 60, Inf),
      labels = c("20-39", "40-59", "60+"),
      right = FALSE
    ),
    
    # Rasedusega seotud välistamiskriteerium
    Raseduse_valistus =
      RIAGENDR == 2 &
      between(RIDAGEYR, 20, 44) &
      (is.na(RIDEXPRG) | RIDEXPRG != 2),
    
    # KMI põhianalüüsi esialgne valim
    Analyysivalim =
      RIDAGEYR >= 20 &
      DR1DRSTZ %in% 1 &
      !is.na(WTDRD1) &
      WTDRD1 > 0 &
      !is.na(BMXBMI) &
      !Raseduse_valistus,
    
    # Täiskasvanute KMI kategooriad
    KMI_klass = cut(
      if_else(Analyysivalim, BMXBMI, NA_real_),
      breaks = c(0, 18.5, 25, 30, Inf),
      labels = c(
        "Alakaal",
        "Normaalkaal",
        "Ulekaal",
        "Rasvumine"
      ),
      right = FALSE
    )
  )


# 5.4. Puhastatud andmestiku kontroll

# Andmestiku mõõtmed
print(dim(nhanes_puhastatud))

# Analüüsivalimisse kuulumine
print(table(nhanes_puhastatud$Analyysivalim))

# Moodustame kontrollimiseks analüüsivalimi
nhanes_valim <- nhanes_puhastatud %>%
  filter(Analyysivalim)

# Haridustase
print(table(nhanes_valim$Haridus, useNA = "always"))

# Vanuserühmad
print(table(nhanes_valim$Vanuseruhm))

# KMI kategooriad
print(table(nhanes_valim$KMI_klass))

# Äärmuslike energiaväärtuste kontroll
# Piirid on kontrollimiseks, mitte välistamiseks
print(
  nhanes_valim %>%
    filter(DR1TKCAL < 500 | DR1TKCAL > 5000) %>%
    summarise(
      Alla_500 = sum(DR1TKCAL < 500),
      Null = sum(DR1TKCAL == 0),
      Ule_5000 = sum(DR1TKCAL > 5000)
    )
)


# 6. Analüüsiandmestiku kontroll ja salvestamine -------------

# Märgistame äärmuslikud energiaväärtused
# Väärtusi ei eemaldata põhianalüüsist

nhanes_puhastatud <- nhanes_puhastatud %>%
  mutate(
    Energia_kontroll =
      DR1TKCAL < 500 | DR1TKCAL > 5000
  )

# Moodustame uuendatud analüüsivalimi
nhanes_valim <- nhanes_puhastatud %>%
  filter(Analyysivalim)

# Täiendame valimi kujunemise tabelit
valimi_kujunemine <- rbind(
  valimi_kujunemine,
  data.frame(
    Etapp = "Raseduse kriteerium",
    Osalejaid = nrow(nhanes_valim),
    Valja_jaanud = nrow(valim_4) - nrow(nhanes_valim),
    Alles_protsent = round(
      nrow(nhanes_valim) /
        nrow(nhanes_analyys) * 100, 2
    )
  )
)

# Automaatsed kvaliteedikontrollid
stopifnot(
  nrow(nhanes_puhastatud) == nrow(nhanes_analyys),
  !anyNA(nhanes_puhastatud$SEQN),
  anyDuplicated(nhanes_puhastatud$SEQN) == 0,
  !anyNA(nhanes_puhastatud$Analyysivalim),
  all(nhanes_valim$RIDAGEYR >= 20),
  all(nhanes_valim$DR1DRSTZ == 1),
  all(nhanes_valim$WTDRD1 > 0),
  !anyNA(nhanes_valim$BMXBMI),
  !anyNA(nhanes_valim$KMI_klass),
  !any(nhanes_valim$Raseduse_valistus)
)

# Määrame väljundfaili asukoha
valjundfail <- paste0(
  "02_Andmed/02_Vaheandmed/",
  "NHANES_2017_2018_analyys.rds"
)

# Salvestame kogu puhastatud alusandmestiku
saveRDS(nhanes_puhastatud, valjundfail)

# Salvestame valimi kujunemise tabeli
write.csv(
  valimi_kujunemine,
  "02_Andmed/02_Vaheandmed/Valimi_kujunemine.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# Kontrollime salvestatud faili
stopifnot(
  file.exists(valjundfail),
  isTRUE(
    all.equal(
      readRDS(valjundfail),
      nhanes_puhastatud,
      tolerance = 0
    )
  )
)

# Lõpptulemused
print(dim(nhanes_puhastatud))
print(nrow(nhanes_valim))
print(valimi_kujunemine, row.names = FALSE)

cat("\nKõik kvaliteedikontrollid läbitud.\n")
cat("Analüüsiandmestik edukalt salvestatud.\n")

