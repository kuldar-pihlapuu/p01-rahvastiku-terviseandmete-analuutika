# ============================================================
# Projekt: P01 – Rahvastiku terviseandmete analüütika
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# Skript: 01_Andmete_hankimine.R
# Eesmärk: NHANES 2017–2018 algandmete hankimine
# ============================================================

# 1. Vajalike pakettide laadimine

library(haven)
library(dplyr)
library(survey)
library(ggplot2)

# 2. Töökataloogi kontroll

getwd()

# 3. Algandmete kausta kontroll

dir.exists("02_Andmed/01_Algandmed")

# 4. NHANES-i andmeallika määramine

allikas <- paste0(
  "https://wwwn.cdc.gov/Nchs/Data/Nhanes/",
  "Public/2017/DataFiles/"
)

failid <- c("DEMO_J.xpt",
            "DR1TOT_J.xpt",
            "BMX_J.xpt")

algandmete_kaust <- "02_Andmed/01_Algandmed"

# 5. Algandmete allalaadimine

for (fail in failid) {
  
  sihtfail <- file.path(algandmete_kaust, fail)
  
  if (!file.exists(sihtfail)) {
    download.file(
      url = paste0(allikas, fail),
      destfile = sihtfail,
      mode = "wb"
    )
  }
}

# 6. Allalaaditud failide kontroll

list.files(algandmete_kaust)

file.info(file.path(algandmete_kaust, failid))$size