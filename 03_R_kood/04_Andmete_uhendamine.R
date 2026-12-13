# ============================================================
# Projekt: P01 - Rahvastiku terviseandmete analüütika
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# Skript: 04_Andmete_uhendamine.R
# Eesmärk: NHANES-i andmestike ühendamine
# ============================================================

# 1. Vajalikud paketid ja andmed

library(dplyr)

source("03_R_kood/02_Andmete_importimine.R")

# 2. Identifikaatorite kontroll

stopifnot(
  all(c("SEQN") %in% names(demo)),
  all(c("SEQN") %in% names(toitumine)),
  all(c("SEQN") %in% names(kehamoodud)),
  !anyNA(demo$SEQN),
  !anyNA(toitumine$SEQN),
  !anyNA(kehamoodud$SEQN),
  anyDuplicated(demo$SEQN) == 0,
  anyDuplicated(toitumine$SEQN) == 0,
  anyDuplicated(kehamoodud$SEQN) == 0
)

# 3. Osalejate kattuvuse kontroll

stopifnot(
  all(toitumine$SEQN %in% demo$SEQN),
  all(kehamoodud$SEQN %in% demo$SEQN)
)

# 4. Andmestike ühendamine

andmed <- demo |>
  left_join(toitumine, by = "SEQN") |>
  left_join(kehamoodud, by = "SEQN")

# 5. Ühendatud andmestiku kontroll

dim(andmed)

sum(duplicated(andmed$SEQN))

stopifnot(nrow(andmed) == nrow(demo))

# 6. Vaheandmete salvestamine

saveRDS(
  andmed,
  "02_Andmed/02_Vaheandmed/NHANES_2017_2018_uhendatud.rds"
)

# 7. Salvestamise kontroll

file.exists(
  "02_Andmed/02_Vaheandmed/NHANES_2017_2018_uhendatud.rds"
)