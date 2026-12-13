# ============================================================
# Projekt: P01 - Rahvastiku terviseandmete analüütika
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# Skript: 03_Andmete_kontroll.R
# Eesmärk: Andmete struktuuri ja kvaliteedi kontroll
# ============================================================

# 1. Andmete importimine

source("03_R_kood/02_Andmete_importimine.R")

# 2. Andmestike tunnuste nimetused

names(demo)
names(toitumine)
names(kehamoodud)

# 3. Osalejate identifikaatori olemasolu

"SEQN" %in% names(demo)
"SEQN" %in% names(toitumine)
"SEQN" %in% names(kehamoodud)

# 4. Puuduvad identifikaatorid

sum(is.na(demo$SEQN))
sum(is.na(toitumine$SEQN))
sum(is.na(kehamoodud$SEQN))

# 5. Korduvad identifikaatorid

sum(duplicated(demo$SEQN))
sum(duplicated(toitumine$SEQN))
sum(duplicated(kehamoodud$SEQN))

# 6. Osalejate kattuvus andmestikes

length(intersect(toitumine$SEQN, kehamoodud$SEQN))