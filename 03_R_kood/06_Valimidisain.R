# ============================================================
# P01 - Rahvastiku terviseandmete analüütika
# 06 - Kompleksse valimidisaini loomine
# Andmeallikas: NHANES 2017-2018
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# ============================================================


# 1. Analüüsiandmestiku laadimine ----------------------------

sisendfail <- "02_Andmed/02_Vaheandmed/NHANES_2017_2018_analyys.rds"

# Kontrollime sisendfaili olemasolu
stopifnot(file.exists(sisendfail))

# Laadime puhastatud alusandmestiku
nhanes_puhastatud <- readRDS(sisendfail)

# Kontrollime andmestiku mõõtmeid
print(dim(nhanes_puhastatud))

# Kontrollime analüüsivalimi suurust
print(table(nhanes_puhastatud$Analyysivalim))

# 2. Valimidisaini tunnuste kontrollimine ----------------

# Määratleme valimidisaini tunnused
disaini_tunnused <- c(
  "WTDRD1",
  "SDMVPSU",
  "SDMVSTRA"
)

# Kontrollime tunnuste olemasolu
stopifnot(
  all(disaini_tunnused %in% names(nhanes_puhastatud))
)

# Kontrollime tunnuste struktuuri
str(nhanes_puhastatud[disaini_tunnused])

# Kontrollime puuduvate väärtuste arvu
print(colSums(is.na(
  nhanes_puhastatud[disaini_tunnused]
)))

# Kontrollime valimikaalude jaotust
print(summary(nhanes_puhastatud$WTDRD1))

# Kontrollime valimikihtide arvu
print(length(unique(nhanes_puhastatud$SDMVSTRA)))

# Kontrollime valimiüksusi kihtide kaupa
print(with(
  nhanes_puhastatud,
  table(SDMVSTRA, SDMVPSU)
))

# 3. Valimidisaini paketi laadimine -------------------

library(survey)

# Kontrollime paketi versiooni
print(packageVersion("survey"))

# 4. Valimikaalude täiendav kontroll -------------------

# Valimikaalude jaotus kehtivuse järgi
print(c(
  Puuduvad = sum(is.na(nhanes_puhastatud$WTDRD1)),
  Null = sum(nhanes_puhastatud$WTDRD1 == 0, na.rm = TRUE),
  Negatiivsed = sum(nhanes_puhastatud$WTDRD1 < 0, na.rm = TRUE),
  Positiivsed = sum(nhanes_puhastatud$WTDRD1 > 0, na.rm = TRUE)
))

# Moodustame valimidisaini alusandmestiku
nhanes_disaini_alus <- subset(
  nhanes_puhastatud,
  is.finite(WTDRD1) & WTDRD1 > 0
)

# Kontrollime alusandmestiku suurust
print(dim(nhanes_disaini_alus))

# Kontrollime valimistruktuuri säilimist
print(with(
  nhanes_disaini_alus,
  table(SDMVSTRA, SDMVPSU)
))

# Automaatsed kvaliteedikontrollid
stopifnot(
  all(is.finite(nhanes_disaini_alus$WTDRD1)),
  all(nhanes_disaini_alus$WTDRD1 > 0),
  !anyNA(nhanes_disaini_alus[disaini_tunnused]),
  all(nhanes_puhastatud$SEQN[
    nhanes_puhastatud$Analyysivalim
  ] %in% nhanes_disaini_alus$SEQN)
)

# 5. Kompleksse valimidisaini loomine ----------------

nhanes_disain <- svydesign(
  ids = ~SDMVPSU,
  strata = ~SDMVSTRA,
  weights = ~WTDRD1,
  data = nhanes_disaini_alus,
  nest = TRUE
)

# Kontrollime loodud valimidisaini
print(nhanes_disain)

# Valimidisaini põhjalik kokkuvõte
summary(nhanes_disain)

# Valimidisaini vabadusastmed
print(degf(nhanes_disain))

# 6. Analüüsivalimi määratlemine valimidisainis -------

nhanes_disain_analyys <- subset(
  nhanes_disain,
  Analyysivalim == TRUE
)

# Kontrollime analüüsivalimi suurust
print(nrow(nhanes_disain_analyys$variables))

# Kontrollime valimidisaini struktuuri
summary(nhanes_disain_analyys)

# Kontrollime vabadusastmeid
print(degf(nhanes_disain_analyys))

# Automaatsed kvaliteedikontrollid
stopifnot(
  nrow(nhanes_disain_analyys$variables) == 4614,
  all(nhanes_disain_analyys$variables$Analyysivalim),
  all(nhanes_disain_analyys$variables$WTDRD1 > 0)
)

# 7. Valimidisaini kontroll ja salvestamine ---------

# Kontrollime kaalutud keskmise arvutamist
kmi_kontroll <- svymean(
  ~BMXBMI,
  design = nhanes_disain_analyys,
  na.rm = TRUE
)

print(kmi_kontroll)

# Arvutame 95% usaldusvahemiku
print(confint(kmi_kontroll))

# Määrame väljundfailide asukohad
disaini_fail <- paste0(
  "02_Andmed/02_Vaheandmed/",
  "NHANES_2017_2018_disain.rds"
)

analyysidisaini_fail <- paste0(
  "02_Andmed/02_Vaheandmed/",
  "NHANES_2017_2018_disain_analyys.rds"
)

# Salvestame valimidisainid
saveRDS(nhanes_disain, disaini_fail)
saveRDS(nhanes_disain_analyys, analyysidisaini_fail)

# Kontrollime salvestatud faile
stopifnot(
  file.exists(disaini_fail),
  file.exists(analyysidisaini_fail)
)

# Laadime salvestatud objektid kontrollimiseks
disain_kontroll <- readRDS(disaini_fail)
analyys_kontroll <- readRDS(analyysidisaini_fail)

# Automaatsed kvaliteedikontrollid
stopifnot(
  inherits(disain_kontroll, "survey.design"),
  inherits(analyys_kontroll, "survey.design"),
  nrow(disain_kontroll$variables) == 7641,
  nrow(analyys_kontroll$variables) == 4614,
  degf(analyys_kontroll) == 15,
  isTRUE(all.equal(
    svymean(~BMXBMI, analyys_kontroll, na.rm = TRUE),
    kmi_kontroll,
    tolerance = 0
  ))
)

cat("\nKõik kvaliteedikontrollid läbitud.\n")
cat("Valimidisainid edukalt salvestatud.\n")