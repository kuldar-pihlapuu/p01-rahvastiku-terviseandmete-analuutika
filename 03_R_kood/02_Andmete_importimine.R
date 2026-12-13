# ============================================================
# Projekt: P01 - Rahvastiku terviseandmete analüütika
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# Skript: 02_Andmete_importimine.R
# Eesmärk: NHANES 2017-2018 andmete import ja esmane kontroll
# ============================================================

# 1. Vajaliku paketi laadimine

library(haven)

# 2. Algandmete kausta määramine

algandmete_kaust <- "02_Andmed/01_Algandmed"

# 3. Andmete importimine

demo <- read_xpt(
  file.path(algandmete_kaust, "DEMO_J.xpt")
)

toitumine <- read_xpt(
  file.path(algandmete_kaust, "DR1TOT_J.xpt")
)

kehamoodud <- read_xpt(
  file.path(algandmete_kaust, "BMX_J.xpt")
)

# 4. Andmestike mõõtmete kontroll

dim(demo)
dim(toitumine)
dim(kehamoodud)

# 5. Andmeobjektide olemasolu kontroll

ls()