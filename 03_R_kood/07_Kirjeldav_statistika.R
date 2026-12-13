# ============================================================
# P01 - Rahvastiku terviseandmete analüütika
# 07 - Kirjeldav statistika
# Andmeallikas: NHANES 2017-2018
# Autor: Kuldar Pihlapuu
# Kuupäev: 11.12.2026
# ============================================================

# 1. Valimidisaini laadimine ja kontroll ---------------------

library(survey)

# Kuvame olemasolevad RDS-failid
print(list.files(
  "02_Andmed/02_Vaheandmed",
  pattern = "\\.rds$",
  full.names = TRUE
))

# Määratleme sisendfaili
sisendfail <- paste0(
  "02_Andmed/02_Vaheandmed/",
  "NHANES_2017_2018_disain_analyys.rds"
)

# Kontrollime sisendfaili olemasolu
stopifnot(file.exists(sisendfail))

# Laadime analüüsivalimi valimidisaini
nhanes_disain_analyys <- readRDS(sisendfail)

# Kontrollime objekti klassi
print(class(nhanes_disain_analyys))

# Kontrollime andmestiku mõõtmeid
print(dim(nhanes_disain_analyys$variables))

# Kontrollime valimidisaini struktuuri
print(summary(nhanes_disain_analyys))

# Kontrollime vabadusastmeid
print(degf(nhanes_disain_analyys))

# Automaatsed kvaliteedikontrollid
stopifnot(
  inherits(nhanes_disain_analyys, "survey.design"),
  nrow(nhanes_disain_analyys$variables) == 4614,
  ncol(nhanes_disain_analyys$variables) == 31,
  degf(nhanes_disain_analyys) == 15,
  all(nhanes_disain_analyys$variables$Analyysivalim),
  all(weights(nhanes_disain_analyys) > 0)
)

cat("\nValimidisain edukalt laaditud ja kontrollitud.\n")

# 2. Kirjeldava statistika teooria ja meetodid --------

# Analüüsime NHANES 2017-2018 kompleksse valimi andmeid.
#
# Tegelik osalejate arv esitatakse kaalumata kujul.
# Rahvastikunäitajate hindamisel kasutatakse valimikaale.
#
# Statistilise ebakindluse hindamisel arvestatakse
# valimikihtide ja valimiüksustega.
#
# Pidevad tunnused:
# keskmine, standardhälve, standardviga,
# mediaan, kvartiilid ja 95% usaldusvahemik.
#
# Kategoorilised tunnused:
# kaalumata sagedused, kaalutud osakaalud
# ja 95% usaldusvahemikud.
#
# Puuduvad väärtused dokumenteeritakse tunnuste kaupa.
# Usaldusvahemike meetod valitakse näitaja järgi.
# Rahvastikunäitajad arvutatakse paketiga survey.

# 3. Analüüsivalimi demograafiline kirjeldus --------

# Demograafilised tunnused
demograafilised_tunnused <- c(
  "RIDAGEYR",
  "Sugu",
  "Vanuseruhm",
  "RIDRETH3",
  "Haridus",
  "INDFMPIR"
)

# Kontrollime tunnuste olemasolu
stopifnot(
  all(demograafilised_tunnused %in%
        names(nhanes_disain_analyys$variables))
)

# Eraldame demograafilised tunnused
demograafia <- nhanes_disain_analyys$variables[
  , demograafilised_tunnused
]

# Kontrollime tunnuste struktuuri
str(demograafia)

# Puuduvate väärtuste arv
print(colSums(is.na(demograafia)))

# Vanuse kirjeldav statistika
print(summary(demograafia$RIDAGEYR))

# Soo jaotus
print(table(demograafia$Sugu, useNA = "ifany"))

# Vanuserühmade jaotus
print(table(demograafia$Vanuseruhm, useNA = "ifany"))

# Rassiline ja etniline kuuluvus
print(table(demograafia$RIDRETH3, useNA = "ifany"))

# Haridustaseme jaotus
print(table(demograafia$Haridus, useNA = "ifany"))

# Sissetuleku ja vaesuspiiri suhe
print(summary(demograafia$INDFMPIR))

# 3.1. Kaalutud demograafiline statistika -----------

# Valimidisaini vabadusastmed
vabadusastmed <- degf(nhanes_disain_analyys)

# Vanuse kaalutud keskmine
vanus_keskmine <- svymean(
  ~RIDAGEYR,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(vanus_keskmine)

# Vanuse standardhälve
print(sqrt(coef(svyvar(
  ~RIDAGEYR,
  nhanes_disain_analyys,
  na.rm = TRUE
))))

# Vanuse keskmise 95% usaldusvahemik
print(confint(
  vanus_keskmine,
  df = vabadusastmed
))

# Vanuse kaalutud kvartiilid ja mediaan
print(svyquantile(
  ~RIDAGEYR,
  nhanes_disain_analyys,
  quantiles = c(0.25, 0.50, 0.75),
  na.rm = TRUE,
  df = vabadusastmed
))

# Soo kaalutud osakaalud
soo_jaotus <- svymean(
  ~Sugu,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(soo_jaotus)
print(confint(soo_jaotus, df = vabadusastmed))

# Vanuserühmade kaalutud osakaalud
vanuseruhmade_jaotus <- svymean(
  ~Vanuseruhm,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(vanuseruhmade_jaotus)
print(confint(
  vanuseruhmade_jaotus,
  df = vabadusastmed
))

# 3.2. Demograafiliste kategooriate kontroll --------

# Rassilise ja etnilise kuuluvuse kodeering
print(table(
  nhanes_disain_analyys$variables$RIDRETH3,
  useNA = "ifany"
))

# Haridustaseme kodeering
print(table(
  nhanes_disain_analyys$variables$Haridus,
  useNA = "ifany"
))

# Algse haridustunnuse ja tuletatud tunnuse võrdlus
print(with(
  nhanes_disain_analyys$variables,
  table(DMDEDUC2, Haridus, useNA = "ifany")
))

# Tunnuste metaandmete kontroll
print(attributes(
  nhanes_disain_analyys$variables$RIDRETH3
))

print(attributes(
  nhanes_disain_analyys$variables$Haridus
))

# Sissetuleku ja vaesuspiiri suhte kaalutud keskmine
sissetulek_keskmine <- svymean(
  ~INDFMPIR,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(sissetulek_keskmine)

print(confint(
  sissetulek_keskmine,
  df = vabadusastmed
))

# Sissetuleku suhtarvu kaalutud standardhälve
print(sqrt(coef(svyvar(
  ~INDFMPIR,
  nhanes_disain_analyys,
  na.rm = TRUE
))))

# Sissetuleku suhtarvu kaalutud kvartiilid
print(svyquantile(
  ~INDFMPIR,
  nhanes_disain_analyys,
  quantiles = c(0.25, 0.50, 0.75),
  na.rm = TRUE,
  df = vabadusastmed
))

# 3.3. Demograafiliste kategooriate kaalutud statistika ------

# Allikas: NHANES 2017-2018 DEMO_J andmesõnastik
# https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DEMO_J.htm

# Kontrollime lubatud kategooriaid
stopifnot(
  all(na.omit(nhanes_disain_analyys$variables$Haridus) %in% 1:5),
  all(na.omit(nhanes_disain_analyys$variables$RIDRETH3) %in%
        c(1, 2, 3, 4, 6, 7))
)

# Lisame valimidisainile kategoorilised tunnused
nhanes_disain_analyys <- update(
  nhanes_disain_analyys,
  
  Haridustase = factor(
    Haridus,
    levels = 1:5,
    labels = c(
      "Alla 9. klassi",
      "Lõpetamata keskkool",
      "Keskharidus või GED",
      "Osaline kõrgharidus või AA",
      "Lõpetatud kõrgharidus või kõrgem"
    )
  ),
  
  Etniline_ryhm = factor(
    RIDRETH3,
    levels = c(1, 2, 3, 4, 6, 7),
    labels = c(
      "Mehhiko päritolu ameeriklased",
      "Muu hispaania päritolu",
      "Mittehispaania päritolu valged",
      "Mittehispaania päritolu mustanahalised",
      "Mittehispaania päritolu aasialased",
      "Muud ja mitmerassilised"
    )
  )
)

# Kontrollime kategooriate sagedusi
print(table(
  nhanes_disain_analyys$variables$Haridustase,
  useNA = "ifany"
))

print(table(
  nhanes_disain_analyys$variables$Etniline_ryhm,
  useNA = "ifany"
))

# Haridustaseme kaalutud osakaalud
hariduse_jaotus <- svymean(
  ~Haridustase,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(hariduse_jaotus)

print(confint(
  hariduse_jaotus,
  df = vabadusastmed
))

# Rassilise ja etnilise kuuluvuse kaalutud osakaalud
etniline_jaotus <- svymean(
  ~Etniline_ryhm,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(etniline_jaotus)

print(confint(
  etniline_jaotus,
  df = vabadusastmed
))

# Kvaliteedikontroll
stopifnot(
  sum(is.na(nhanes_disain_analyys$variables$Haridustase)) == 7,
  sum(is.na(nhanes_disain_analyys$variables$Etniline_ryhm)) == 0,
  abs(sum(coef(hariduse_jaotus)) - 1) < 1e-8,
  abs(sum(coef(etniline_jaotus)) - 1) < 1e-8,
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nDemograafiliste kategooriate kontroll edukalt läbitud.\n")

# 4. KMI ja kehakaalu kirjeldav statistika ----------------

# Kontrollime olemasolevaid tunnuseid
print(names(nhanes_disain_analyys$variables))

# Otsime antropomeetrilisi tunnuseid
print(grep(
  "BMX|KMI|Kehakaal",
  names(nhanes_disain_analyys$variables),
  value = TRUE,
  ignore.case = TRUE
))

# 4.1. Antropomeetriliste tunnuste kontroll --------

antropomeetrilised_tunnused <- c(
  "BMXWT",
  "BMXHT",
  "BMXBMI",
  "BMXWAIST",
  "KMI_klass"
)

# Kontrollime tunnuste olemasolu
stopifnot(
  all(antropomeetrilised_tunnused %in%
        names(nhanes_disain_analyys$variables))
)

# Eraldame antropomeetrilised tunnused
antropomeetria <- nhanes_disain_analyys$variables[
  , antropomeetrilised_tunnused
]

# Kontrollime tunnuste struktuuri
str(antropomeetria)

# Puuduvate väärtuste arv
print(colSums(is.na(antropomeetria)))

# Kehakaalu kirjeldav statistika
print(summary(antropomeetria$BMXWT))

# KMI kirjeldav statistika
print(summary(antropomeetria$BMXBMI))

# Kehakaalu standardhälve
print(sd(antropomeetria$BMXWT, na.rm = TRUE))

# KMI standardhälve
print(sd(antropomeetria$BMXBMI, na.rm = TRUE))

# KMI kategooriate sagedused
print(table(
  antropomeetria$KMI_klass,
  useNA = "ifany"
))

# KMI kategooriate kaalumata osakaalud (%)
print(round(
  prop.table(table(antropomeetria$KMI_klass)) * 100,
  2
))

# 4.2. Kehakaalu ja KMI kaalutud statistika --------

# Kehakaalu kaalutud keskmine
kehakaal_keskmine <- svymean(
  ~BMXWT,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(kehakaal_keskmine)

# Kehakaalu keskmise 95% usaldusvahemik
print(confint(
  kehakaal_keskmine,
  df = vabadusastmed
))

# Kehakaalu kaalutud standardhälve
print(sqrt(coef(svyvar(
  ~BMXWT,
  nhanes_disain_analyys,
  na.rm = TRUE
))))

# Kehakaalu kaalutud kvartiilid
print(svyquantile(
  ~BMXWT,
  nhanes_disain_analyys,
  quantiles = c(0.25, 0.50, 0.75),
  na.rm = TRUE,
  df = vabadusastmed
))

# KMI kaalutud keskmine
kmi_keskmine <- svymean(
  ~BMXBMI,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(kmi_keskmine)

# KMI keskmise 95% usaldusvahemik
print(confint(
  kmi_keskmine,
  df = vabadusastmed
))

# KMI kaalutud standardhälve
print(sqrt(coef(svyvar(
  ~BMXBMI,
  nhanes_disain_analyys,
  na.rm = TRUE
))))

# KMI kaalutud kvartiilid
print(svyquantile(
  ~BMXBMI,
  nhanes_disain_analyys,
  quantiles = c(0.25, 0.50, 0.75),
  na.rm = TRUE,
  df = vabadusastmed
))

# 4.3. KMI kategooriate ja äärmusväärtuste kontroll --------

# KMI kategooriate sõltumatu kontrollarvutus
kmi_kontroll <- cut(
  antropomeetria$BMXBMI,
  breaks = c(-Inf, 18.5, 25, 30, Inf),
  labels = c(
    "Alakaal",
    "Normaalkaal",
    "Ülekaal",
    "Rasvumine"
  ),
  right = FALSE
)

# Algse ja kontrolliks arvutatud kategooria võrdlus
print(table(
  Algne = antropomeetria$KMI_klass,
  Kontroll = kmi_kontroll,
  useNA = "ifany"
))

# Automaatne kategooriate vastavuse kontroll
kmi_vordlustabel <- table(
  antropomeetria$KMI_klass,
  kmi_kontroll
)

stopifnot(
  identical(dim(kmi_vordlustabel), c(4L, 4L)),
  sum(kmi_vordlustabel) == nrow(antropomeetria),
  sum(diag(kmi_vordlustabel)) == nrow(antropomeetria)
)

# KMI kontrollarvutus kehakaalu ja pikkuse põhjal
kmi_arvutatud <- with(
  antropomeetria,
  BMXWT / (BMXHT / 100)^2
)

# Mõõdetud ja arvutatud KMI erinevus
kmi_erinevus <- antropomeetria$BMXBMI - kmi_arvutatud

print(summary(kmi_erinevus))

print(max(abs(kmi_erinevus), na.rm = TRUE))

# Viis suurima KMI-ga vaatlust
print(head(
  antropomeetria[
    order(antropomeetria$BMXBMI, decreasing = TRUE),
  ],
  5
))

# Viis suurima kehakaaluga vaatlust
print(head(
  antropomeetria[
    order(antropomeetria$BMXWT, decreasing = TRUE),
  ],
  5
))

# Viis väikseima KMI-ga vaatlust
print(head(
  antropomeetria[
    order(antropomeetria$BMXBMI),
  ],
  5
))

cat("\nKMI kategooriate vastavuse kontroll läbitud.\n")

# 4.4. KMI kategooriate kaalutud statistika --------

# KMI kategooriate kaalutud osakaalud
kmi_jaotus <- svymean(
  ~KMI_klass,
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(kmi_jaotus)

# Kaalutud osakaalud protsentides
print(round(coef(kmi_jaotus) * 100, 2))

# Standardvead protsendipunktides
print(round(SE(kmi_jaotus) * 100, 2))

# KMI kategooriate 95% usaldusvahemikud
print(round(
  confint(
    kmi_jaotus,
    df = vabadusastmed
  ) * 100,
  2
))

# Ülekaalu ja rasvumise koondnäitaja
ulekaal_ja_rasvumine <- svymean(
  ~I(BMXBMI >= 25),
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(ulekaal_ja_rasvumine)

print(confint(
  ulekaal_ja_rasvumine,
  df = vabadusastmed
))

# Kvaliteedikontroll
stopifnot(
  abs(sum(coef(kmi_jaotus)) - 1) < 1e-8,
  all(is.finite(coef(kmi_jaotus))),
  sum(is.na(antropomeetria$BMXBMI)) == 0,
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nKMI kaalutud osakaalude kontroll edukalt läbitud.\n")

# 5. Toitumisnäitajate kirjeldav statistika --------

# Toitumistunnuste tuvastamine
toitumistunnused <- grep(
  "^DR1T",
  names(nhanes_disain_analyys$variables),
  value = TRUE
)

print(toitumistunnused)

# Toitumistunnuste eraldamine
toitumine <- nhanes_disain_analyys$variables[
  , toitumistunnused
]

# Tunnuste struktuur
str(toitumine)

# Puuduvate väärtuste arv
print(colSums(is.na(toitumine)))

# Esialgne kirjeldav statistika
print(summary(toitumine))

# 5.1. Toitumisandmete kvaliteedikontroll --------

# Kontrollime tunnuste arvu ja andmetüüpe
stopifnot(
  nrow(toitumine) == 4614,
  ncol(toitumine) == 9,
  all(sapply(toitumine, is.numeric)),
  sum(is.na(toitumine)) == 0,
  all(is.finite(as.matrix(toitumine))),
  all(as.matrix(toitumine) >= 0)
)

# Nullväärtuste arv tunnuste kaupa
print(colSums(toitumine == 0))

# Nullenergiasisaldusega vaatlused
print(
  nhanes_disain_analyys$variables[
    toitumine$DR1TKCAL == 0,
    c("SEQN", toitumistunnused, "Energia_kontroll")
  ]
)

# Viis suurima energiatarbimisega vaatlust
print(head(
  toitumine[
    order(toitumine$DR1TKCAL, decreasing = TRUE),
  ],
  5
))

# Viis suurima alkoholitarbimisega vaatlust
print(head(
  toitumine[
    order(toitumine$DR1TALCO, decreasing = TRUE),
  ],
  5
))

# Valimidisaini kaalude kontroll
print(nhanes_disain_analyys$call)

print(summary(weights(nhanes_disain_analyys)))

# Toitumisuuringu esimese päeva valimikaalud
print(summary(
  nhanes_disain_analyys$variables$WTDRD1
))

# Kas kasutatavad kaalud vastavad toitumisuuringu kaaludele?
print(all.equal(
  as.numeric(weights(nhanes_disain_analyys)),
  as.numeric(nhanes_disain_analyys$variables$WTDRD1)
))

cat("\nToitumisandmete esmane kvaliteedikontroll tehtud.\n")

# 5.2. Toitumisnäitajate kaalutud statistika --------

# Kontrollime valimikaalude vastavust
stopifnot(
  isTRUE(all.equal(
    as.numeric(weights(nhanes_disain_analyys)),
    as.numeric(nhanes_disain_analyys$variables$WTDRD1)
  )),
  all(is.finite(weights(nhanes_disain_analyys))),
  all(weights(nhanes_disain_analyys) > 0)
)

# Toitumisnäitajate kaalutud keskmised
toitumise_keskmised <- svymean(
  reformulate(toitumistunnused),
  nhanes_disain_analyys,
  na.rm = TRUE
)

print(toitumise_keskmised)

# Keskmiste 95% usaldusvahemikud
print(confint(
  toitumise_keskmised,
  df = vabadusastmed
))

# Kaalutud standardhälbed
toitumise_sd <- sqrt(diag(svyvar(
  reformulate(toitumistunnused),
  nhanes_disain_analyys,
  na.rm = TRUE
)))

print(toitumise_sd)

# Kaalutud kvartiilid tunnuste kaupa
toitumise_kvartiilid <- list()

for (tunnus in toitumistunnused) {
  
  toitumise_kvartiilid[[tunnus]] <- svyquantile(
    reformulate(tunnus),
    nhanes_disain_analyys,
    quantiles = c(0.25, 0.50, 0.75),
    na.rm = TRUE,
    df = vabadusastmed
  )
  
  cat("\nTunnus:", tunnus, "\n")
  print(toitumise_kvartiilid[[tunnus]])
}

# Kvaliteedikontroll
stopifnot(
  length(coef(toitumise_keskmised)) == 9,
  all(is.finite(coef(toitumise_keskmised))),
  all(is.finite(SE(toitumise_keskmised))),
  all(is.finite(toitumise_sd)),
  length(toitumise_kvartiilid) == 9,
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nToitumisnäitajate kaalutud statistika kontroll edukalt läbitud.\n")

# 6. Kirjeldav statistika rahvastikurühmade kaupa --------

# 6.1. Rühmitamistunnuste tuvastamine --------

# Valimidisainis sisalduvad tunnused
print(names(nhanes_disain_analyys$variables))

# Kategooriliste tunnuste tuvastamine
ruhm_tunnused <- names(
  nhanes_disain_analyys$variables
)[sapply(
  nhanes_disain_analyys$variables,
  is.factor
)]

print(ruhm_tunnused)

# Kategooriliste tunnuste sagedusjaotused
for (tunnus in ruhm_tunnused) {
  
  cat("\nTunnus:", tunnus, "\n")
  
  print(table(
    nhanes_disain_analyys$variables[[tunnus]],
    useNA = "ifany"
  ))
}

# Valimi suuruse ja vabadusastmete kontroll
stopifnot(
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nRühmitamistunnuste esmane kontroll tehtud.\n")

# 6.2. Kaalutud statistika soo järgi --------

# Analüüsitavad arvulised tunnused
analuusi_tunnused <- c(
  "BMXWT",
  "BMXBMI",
  toitumistunnused
)

# Kaalutud keskmised soo järgi
statistika_soo_jargi <- svyby(
  reformulate(analuusi_tunnused),
  ~Sugu,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(statistika_soo_jargi)

# 95% usaldusvahemikud
print(confint(
  statistika_soo_jargi,
  df = vabadusastmed
))

# Kaalutud KMI kategooriad soo järgi
kmi_soo_jargi <- svyby(
  ~KMI_klass,
  ~Sugu,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(kmi_soo_jargi)

# Kvaliteedikontroll
stopifnot(
  nrow(statistika_soo_jargi) == 2,
  nrow(kmi_soo_jargi) == 2,
  all(is.finite(coef(statistika_soo_jargi))),
  all(is.finite(as.matrix(SE(statistika_soo_jargi)))),
  all(abs(rowSums(
    kmi_soo_jargi[, paste0(
      "KMI_klass",
      levels(nhanes_disain_analyys$variables$KMI_klass)
    )]
  ) - 1) < 1e-8),
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nSoo järgi rühmitatud statistika kontroll edukalt läbitud.\n")

# 6.3. Kaalutud statistika vanuserühmade järgi --------

# Kaalutud keskmised vanuserühmade järgi
statistika_vanuse_jargi <- svyby(
  reformulate(analuusi_tunnused),
  ~Vanuseruhm,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(statistika_vanuse_jargi)

# 95% usaldusvahemikud
print(confint(
  statistika_vanuse_jargi,
  df = vabadusastmed
))

# Kaalutud KMI kategooriad vanuserühmade järgi
kmi_vanuse_jargi <- svyby(
  ~KMI_klass,
  ~Vanuseruhm,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(kmi_vanuse_jargi)

# Kvaliteedikontroll
stopifnot(
  nrow(statistika_vanuse_jargi) == 3,
  nrow(kmi_vanuse_jargi) == 3,
  all(is.finite(coef(statistika_vanuse_jargi))),
  all(is.finite(as.matrix(SE(statistika_vanuse_jargi)))),
  all(abs(rowSums(
    kmi_vanuse_jargi[, paste0(
      "KMI_klass",
      levels(nhanes_disain_analyys$variables$KMI_klass)
    )]
  ) - 1) < 1e-8),
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nVanuserühmade järgi rühmitatud statistika kontroll edukalt läbitud.\n")

# 6.4. Kaalutud statistika haridustaseme järgi --------

# Teadaoleva haridustasemega osalejate alamvalim
disain_haridus <- subset(
  nhanes_disain_analyys,
  !is.na(Haridustase)
)

# Alamvalimi suurus ja vabadusastmed
print(nrow(disain_haridus$variables))
print(degf(disain_haridus))

# Kaalutud keskmised haridustaseme järgi
statistika_hariduse_jargi <- svyby(
  reformulate(analuusi_tunnused),
  ~Haridustase,
  disain_haridus,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(statistika_hariduse_jargi)

# 95% usaldusvahemikud
print(confint(
  statistika_hariduse_jargi,
  df = degf(disain_haridus)
))

# Kaalutud KMI kategooriad haridustaseme järgi
kmi_hariduse_jargi <- svyby(
  ~KMI_klass,
  ~Haridustase,
  disain_haridus,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(kmi_hariduse_jargi)

# Kvaliteedikontroll
stopifnot(
  nrow(disain_haridus$variables) == 4607,
  nrow(statistika_hariduse_jargi) == 5,
  nrow(kmi_hariduse_jargi) == 5,
  all(is.finite(coef(statistika_hariduse_jargi))),
  all(is.finite(as.matrix(SE(statistika_hariduse_jargi)))),
  all(abs(rowSums(
    kmi_hariduse_jargi[, paste0(
      "KMI_klass",
      levels(nhanes_disain_analyys$variables$KMI_klass)
    )]
  ) - 1) < 1e-8),
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nHaridustaseme järgi rühmitatud statistika kontroll edukalt läbitud.\n")

# 6.5. Kaalutud statistika etniliste rühmade järgi --------

# Kaalutud keskmised etniliste rühmade järgi
statistika_etnilise_ryhma_jargi <- svyby(
  reformulate(analuusi_tunnused),
  ~Etniline_ryhm,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(statistika_etnilise_ryhma_jargi)

# 95% usaldusvahemikud
print(confint(
  statistika_etnilise_ryhma_jargi,
  df = vabadusastmed
))

# Kaalutud KMI kategooriad etniliste rühmade järgi
kmi_etnilise_ryhma_jargi <- svyby(
  ~KMI_klass,
  ~Etniline_ryhm,
  nhanes_disain_analyys,
  svymean,
  na.rm = TRUE,
  vartype = "se"
)

print(kmi_etnilise_ryhma_jargi)

# Kvaliteedikontroll
stopifnot(
  nrow(statistika_etnilise_ryhma_jargi) == 6,
  nrow(kmi_etnilise_ryhma_jargi) == 6,
  all(is.finite(coef(statistika_etnilise_ryhma_jargi))),
  all(is.finite(as.matrix(SE(statistika_etnilise_ryhma_jargi)))),
  all(abs(rowSums(
    kmi_etnilise_ryhma_jargi[, paste0(
      "KMI_klass",
      levels(nhanes_disain_analyys$variables$KMI_klass)
    )]
  ) - 1) < 1e-8),
  nrow(nhanes_disain_analyys$variables) == 4614,
  degf(nhanes_disain_analyys) == 15
)

cat("\nEtniliste rühmade järgi rühmitatud statistika kontroll edukalt läbitud.\n")

# 7. Koondtabelite koostamine ja eksportimine --------

# 7.1. Olemasolevate tulemuste objektide inventuur --------

# R-i keskkonnas olevate objektide nimekiri
print(ls())

# Rahvastikurühmade statistika objektid
print(ls(pattern = "^statistika_"))

# KMI statistika objektid
print(ls(pattern = "^kmi_"))

# 7.2. Toitumisnäitajate koondtabel --------

# Keskmiste 95% usaldusvahemikud
toitumise_uv <- confint(
  toitumise_keskmised,
  df = vabadusastmed
)

# Toitumisnäitajate koondtabel
toitumise_koondtabel <- data.frame(
  Tunnus = toitumistunnused,
  Keskmine = as.numeric(coef(toitumise_keskmised)),
  Standardviga = as.numeric(SE(toitumise_keskmised)),
  Standardhalve = as.numeric(toitumise_sd),
  UV_alumine = toitumise_uv[, 1],
  UV_ulemine = toitumise_uv[, 2],
  Q1 = sapply(toitumise_kvartiilid, function(x) {
    as.numeric(coef(x))[1]
  }),
  Mediaan = sapply(toitumise_kvartiilid, function(x) {
    as.numeric(coef(x))[2]
  }),
  Q3 = sapply(toitumise_kvartiilid, function(x) {
    as.numeric(coef(x))[3]
  }),
  row.names = NULL
)

print(toitumise_koondtabel)

# Kvaliteedikontroll
stopifnot(
  nrow(toitumise_koondtabel) == 9,
  all(is.finite(as.matrix(toitumise_koondtabel[, -1]))),
  all(toitumise_koondtabel$Q1 <=
        toitumise_koondtabel$Mediaan),
  all(toitumise_koondtabel$Mediaan <=
        toitumise_koondtabel$Q3),
  all(toitumise_koondtabel$UV_alumine <=
        toitumise_koondtabel$Keskmine),
  all(toitumise_koondtabel$Keskmine <=
        toitumise_koondtabel$UV_ulemine)
)

cat("\nToitumisnäitajate koondtabeli kontroll edukalt läbitud.\n")

# 7.3. Rahvastikurühmade koondtabel --------

# Funktsioon rühmitatud tulemuste ühtlustamiseks
koonda_ryhmastatistika <- function(tabel, ryhm) {
  
  tulemus <- as.data.frame(tabel)
  
  names(tulemus)[1] <- "Ryhm"
  
  tulemus$Ryhm <- as.character(tulemus$Ryhm)
  tulemus$Ryhmitamistunnus <- ryhm
  
  tulemus <- tulemus[, c(
    "Ryhmitamistunnus",
    "Ryhm",
    setdiff(
      names(tulemus),
      c("Ryhmitamistunnus", "Ryhm")
    )
  )]
  
  rownames(tulemus) <- NULL
  
  return(tulemus)
}

# Rahvastikurühmade tulemuste ühendamine
rahvastikuryhmade_koondtabel <- rbind(
  koonda_ryhmastatistika(
    statistika_soo_jargi, "Sugu"
  ),
  koonda_ryhmastatistika(
    statistika_vanuse_jargi, "Vanuseruhm"
  ),
  koonda_ryhmastatistika(
    statistika_hariduse_jargi, "Haridustase"
  ),
  koonda_ryhmastatistika(
    statistika_etnilise_ryhma_jargi, "Etniline_ryhm"
  )
)

# Tulemuste kuvamine
print(rahvastikuryhmade_koondtabel)

# Tabeli mõõtmed
print(dim(rahvastikuryhmade_koondtabel))

# Rühmade arvu kontroll
print(table(
  rahvastikuryhmade_koondtabel$Ryhmitamistunnus
))

# Kvaliteedikontroll
stopifnot(
  nrow(rahvastikuryhmade_koondtabel) == 16,
  ncol(rahvastikuryhmade_koondtabel) == 24,
  all(is.finite(as.matrix(
    rahvastikuryhmade_koondtabel[, -(1:2)]
  ))),
  !anyDuplicated(
    rahvastikuryhmade_koondtabel[, 1:2]
  )
)

cat("\nRahvastikurühmade koondtabeli kontroll edukalt läbitud.\n")

# 7.4. KMI kategooriate koondtabel --------

# Rahvastikurühmade KMI kategooriate ühendamine
kmi_ryhmade_koondtabel <- rbind(
  koonda_ryhmastatistika(
    kmi_soo_jargi, "Sugu"
  ),
  koonda_ryhmastatistika(
    kmi_vanuse_jargi, "Vanuseruhm"
  ),
  koonda_ryhmastatistika(
    kmi_hariduse_jargi, "Haridustase"
  ),
  koonda_ryhmastatistika(
    kmi_etnilise_ryhma_jargi, "Etniline_ryhm"
  )
)

# Tulemuste kuvamine
print(kmi_ryhmade_koondtabel)

# Tabeli mõõtmed
print(dim(kmi_ryhmade_koondtabel))

# KMI kategooriate veerud
kmi_veerud <- paste0(
  "KMI_klass",
  levels(nhanes_disain_analyys$variables$KMI_klass)
)

# Osakaalude summa igas rühmas
print(rowSums(
  kmi_ryhmade_koondtabel[, kmi_veerud]
))

# Kvaliteedikontroll
stopifnot(
  nrow(kmi_ryhmade_koondtabel) == 16,
  ncol(kmi_ryhmade_koondtabel) == 10,
  all(is.finite(as.matrix(
    kmi_ryhmade_koondtabel[, -(1:2)]
  ))),
  all(abs(rowSums(
    kmi_ryhmade_koondtabel[, kmi_veerud]
  ) - 1) < 1e-8),
  !anyDuplicated(
    kmi_ryhmade_koondtabel[, 1:2]
  )
)

cat("\nKMI kategooriate koondtabeli kontroll edukalt läbitud.\n")

# 7.5. Usaldusvahemike koondamine --------

# 95% usaldusvahemike kriitiline t-väärtus
t_kriitiline <- qt(
  0.975,
  df = vabadusastmed
)

# Rahvastikurühmade usaldusvahemike koondtabel
rahvastikuryhmade_uv <- do.call(
  rbind,
  lapply(analuusi_tunnused, function(tunnus) {
    
    keskmine <- rahvastikuryhmade_koondtabel[[tunnus]]
    
    standardviga <- rahvastikuryhmade_koondtabel[[
      paste0("se.", tunnus)
    ]]
    
    data.frame(
      Ryhmitamistunnus =
        rahvastikuryhmade_koondtabel$Ryhmitamistunnus,
      Ryhm = rahvastikuryhmade_koondtabel$Ryhm,
      Tunnus = tunnus,
      Keskmine = keskmine,
      Standardviga = standardviga,
      UV_alumine = keskmine -
        t_kriitiline * standardviga,
      UV_ulemine = keskmine +
        t_kriitiline * standardviga
    )
  })
)

rownames(rahvastikuryhmade_uv) <- NULL

# Tulemuste kuvamine
print(head(rahvastikuryhmade_uv, 20))

# Tabeli mõõtmed
print(dim(rahvastikuryhmade_uv))

# Kvaliteedikontroll
stopifnot(
  nrow(rahvastikuryhmade_uv) == 176,
  ncol(rahvastikuryhmade_uv) == 7,
  all(is.finite(as.matrix(
    rahvastikuryhmade_uv[, 4:7]
  ))),
  all(rahvastikuryhmade_uv$Standardviga >= 0),
  all(rahvastikuryhmade_uv$UV_alumine <=
        rahvastikuryhmade_uv$Keskmine),
  all(rahvastikuryhmade_uv$Keskmine <=
        rahvastikuryhmade_uv$UV_ulemine),
  !anyDuplicated(
    rahvastikuryhmade_uv[, 1:3]
  )
)

cat("\nRahvastikurühmade usaldusvahemike kontroll edukalt läbitud.\n")

# 7.5.1. KMI osakaalude usaldusvahemikud --------

# Funktsioon rühmapõhiste usaldusvahemike arvutamiseks
arvuta_kmi_uv <- function(disain, ryhmatunnus) {
  
  ryhmad <- levels(disain$variables[[ryhmatunnus]])
  kategooriad <- levels(disain$variables$KMI_klass)
  
  tulemused <- lapply(ryhmad, function(ryhm) {
    
    # Vastava rahvastikurühma alamvalim
    alamdisain <- disain[
      which(disain$variables[[ryhmatunnus]] == ryhm),
    ]
    
    do.call(rbind, lapply(kategooriad, function(kategooria) {
      
      # KMI kategooria binaarne tunnus
      alamdisain <- update(
        alamdisain,
        KMI_indikaator = as.numeric(
          KMI_klass == kategooria
        )
      )
      
      # Kaalutud osakaal ja 95% usaldusvahemik
      hinnang <- svyciprop(
        ~KMI_indikaator,
        alamdisain,
        method = "logit",
        level = 0.95,
        df = degf(alamdisain),
        na.rm = TRUE
      )
      
      uv <- confint(hinnang)
      
      data.frame(
        Ryhmitamistunnus = ryhmatunnus,
        Ryhm = ryhm,
        KMI_kategooria = kategooria,
        Osakaal = as.numeric(coef(hinnang)),
        UV_alumine = as.numeric(uv[1]),
        UV_ulemine = as.numeric(uv[2])
      )
    }))
  })
  
  do.call(rbind, tulemused)
}

# Kõikide rahvastikurühmade tulemuste ühendamine
kmi_ryhmade_uv <- rbind(
  arvuta_kmi_uv(nhanes_disain_analyys, "Sugu"),
  arvuta_kmi_uv(nhanes_disain_analyys, "Vanuseruhm"),
  arvuta_kmi_uv(disain_haridus, "Haridustase"),
  arvuta_kmi_uv(nhanes_disain_analyys, "Etniline_ryhm")
)

rownames(kmi_ryhmade_uv) <- NULL

# Tulemuste kuvamine
print(kmi_ryhmade_uv)
print(dim(kmi_ryhmade_uv))

# Kvaliteedikontroll
stopifnot(
  nrow(kmi_ryhmade_uv) == 64,
  ncol(kmi_ryhmade_uv) == 6,
  all(is.finite(as.matrix(kmi_ryhmade_uv[, 4:6]))),
  all(kmi_ryhmade_uv$UV_alumine >= 0),
  all(kmi_ryhmade_uv$UV_ulemine <= 1),
  all(kmi_ryhmade_uv$UV_alumine <=
        kmi_ryhmade_uv$Osakaal),
  all(kmi_ryhmade_uv$Osakaal <=
        kmi_ryhmade_uv$UV_ulemine),
  !anyDuplicated(kmi_ryhmade_uv[, 1:3])
)

cat("\nKMI osakaalude usaldusvahemike kontroll edukalt läbitud.\n")

# 7.6. Tulemuste eksportimine ja kontroll --------

# Väljundkausta määramine
tulemuste_kaust <- file.path(
  "05_Tulemused",
  "01_Kirjeldav_statistika"
)

# Väljundkausta loomine vajaduse korral
dir.create(
  tulemuste_kaust,
  recursive = TRUE,
  showWarnings = FALSE
)

# Eksporditavate tabelite nimekiri
ekspordi_tabelid <- list(
  "01_Toitumisnaitajad.csv" =
    toitumise_koondtabel,
  
  "02_Rahvastikuryhmade_statistika.csv" =
    rahvastikuryhmade_koondtabel,
  
  "03_KMI_kategooriad.csv" =
    kmi_ryhmade_koondtabel,
  
  "04_Rahvastikuryhmade_usaldusvahemikud.csv" =
    rahvastikuryhmade_uv,
  
  "05_KMI_osakaalude_usaldusvahemikud.csv" =
    kmi_ryhmade_uv
)

# Tabelite eksportimine CSV-failidena
for (failinimi in names(ekspordi_tabelid)) {
  
  write.csv2(
    ekspordi_tabelid[[failinimi]],
    file = file.path(
      tulemuste_kaust,
      failinimi
    ),
    row.names = FALSE,
    fileEncoding = "UTF-8"
  )
}

# Eksporditud failide asukohad
eksporditud_failid <- file.path(
  tulemuste_kaust,
  names(ekspordi_tabelid)
)

# Failide olemasolu ja suuruse kontroll
ekspordi_kontroll <- data.frame(
  Fail = names(ekspordi_tabelid),
  Olemas = file.exists(eksporditud_failid),
  Suurus_baitides = file.info(
    eksporditud_failid
  )$size
)

print(ekspordi_kontroll)

# Kvaliteedikontroll
stopifnot(
  dir.exists(tulemuste_kaust),
  length(eksporditud_failid) == 5,
  all(ekspordi_kontroll$Olemas),
  all(ekspordi_kontroll$Suurus_baitides > 0)
)

cat("\nKoondtabelite eksport edukalt lõpetatud.\n")

# 7.7. Eksporditud failide sisuline kontroll --------

# Failide tagasilugemine ja võrdlemine
tagasilugemise_kontroll <- do.call(
  rbind,
  lapply(names(ekspordi_tabelid), function(failinimi) {
    
    algne <- ekspordi_tabelid[[failinimi]]
    
    loetud <- read.csv2(
      file.path(tulemuste_kaust, failinimi),
      fileEncoding = "UTF-8",
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    
    # Faktorite teisendamine tekstiks
    algne[] <- lapply(algne, function(x) {
      if (is.factor(x)) as.character(x) else x
    })
    
    data.frame(
      Fail = failinimi,
      Ridu = nrow(loetud),
      Veerge = ncol(loetud),
      Mootmed_klapivad = identical(
        dim(algne), dim(loetud)
      ),
      Veerunimed_klapivad = identical(
        names(algne), names(loetud)
      ),
      Sisu_klapib = isTRUE(
        all.equal(
          algne,
          loetud,
          tolerance = 1e-10,
          check.attributes = FALSE
        )
      )
    )
  })
)

# Kontrolli tulemuste kuvamine
print(tagasilugemise_kontroll)

# Automaatne kvaliteedikontroll
stopifnot(
  nrow(tagasilugemise_kontroll) == 5,
  all(tagasilugemise_kontroll$Mootmed_klapivad),
  all(tagasilugemise_kontroll$Veerunimed_klapivad),
  all(tagasilugemise_kontroll$Sisu_klapib)
)

cat("\nKõigi eksporditud failide sisuline kontroll edukalt läbitud.\n")

# 8. Kvaliteedikontroll, tõlgendamine ja dokumenteerimine --------

# 8.1. Analüüsivalimi ja valimidisaini lõppkontroll --------

# Analüüsivalimi põhinäitajad
lopukontroll <- data.frame(
  Naitaja = c(
    "Analüüsivalimi suurus",
    "Valimidisaini vaatluste arv",
    "Haridustaseme analüüsi vaatluste arv",
    "Valimidisaini vabadusastmed",
    "Analüüsitavate arvuliste tunnuste arv",
    "Toitumisnäitajate arv",
    "Eksporditud koondtabelite arv"
  ),
  Vaartus = c(
    nrow(nhanes_valim),
    nrow(nhanes_disain_analyys$variables),
    nrow(disain_haridus$variables),
    degf(nhanes_disain_analyys),
    length(analuusi_tunnused),
    length(toitumistunnused),
    length(eksporditud_failid)
  )
)

print(lopukontroll)

# Automaatne kvaliteedikontroll
stopifnot(
  identical(
    as.numeric(lopukontroll$Vaartus),
    c(4614, 4614, 4607, 15, 11, 9, 5)
  )
)

cat("\nAnalüüsivalimi ja valimidisaini lõppkontroll edukalt läbitud.\n")

# 8.2. Statistiliste hinnangute usaldusväärsus --------

# 8.2.1. Keskmiste suhteline standardviga --------

# Olemasoleva koondtabeli koopia
keskmiste_usaldusvaarsus <- rahvastikuryhmade_uv

# Suhtelise standardvea arvutamine protsentides
keskmiste_usaldusvaarsus$RSE_protsent <- with(
  keskmiste_usaldusvaarsus,
  ifelse(
    Keskmine != 0,
    Standardviga / abs(Keskmine) * 100,
    NA_real_
  )
)

# Hinnangute esialgne klassifitseerimine
keskmiste_usaldusvaarsus$Tapsus <- cut(
  keskmiste_usaldusvaarsus$RSE_protsent,
  breaks = c(-Inf, 10, 20, 30, Inf),
  labels = c(
    "Korge",
    "Moodukas",
    "Madal",
    "Vajab hindamist"
  ),
  right = TRUE
)

# Täpsuskategooriate jaotus
print(table(
  keskmiste_usaldusvaarsus$Tapsus,
  useNA = "ifany"
))

# Suhteliste standardvigade kokkuvõte
print(summary(
  keskmiste_usaldusvaarsus$RSE_protsent
))

# Kõik üle 20% suhtelise standardveaga hinnangud
print(subset(
  keskmiste_usaldusvaarsus,
  RSE_protsent > 20
))

# Kvaliteedikontroll
stopifnot(
  nrow(keskmiste_usaldusvaarsus) == 176,
  all(is.finite(
    keskmiste_usaldusvaarsus$RSE_protsent
  )),
  all(
    keskmiste_usaldusvaarsus$RSE_protsent >= 0
  ),
  !anyNA(keskmiste_usaldusvaarsus$Tapsus)
)

cat("\nKeskmiste suhtelise standardvea kontroll edukalt läbitud.\n")

# 8.2.2. KMI osakaalude usaldusvaarsus --------

# 8.2.2.1. Valimimahud ja efektiivsed valimimahud --------

# Funktsioon rahvastikuruhmade hinnangute kontrollimiseks
arvuta_kmi_usaldusvaarsus <- function(disain, ryhmatunnus) {
  
  ryhmad <- levels(disain$variables[[ryhmatunnus]])
  kategooriad <- levels(disain$variables$KMI_klass)
  
  tulemused <- lapply(ryhmad, function(ryhm) {
    
    # Vastava rahvastikuruhma alamvalim
    alamdisain <- disain[
      which(
        disain$variables[[ryhmatunnus]] == ryhm &
          !is.na(disain$variables$KMI_klass)
      ),
    ]
    
    # Tegelik kaalumata valimimaht
    n <- nrow(alamdisain$variables)
    
    # Valimidisaini vabadusastmed
    df <- degf(alamdisain)
    
    do.call(rbind, lapply(kategooriad, function(kategooria) {
      
      # Binaarne tunnus
      alamdisain <- update(
        alamdisain,
        KMI_indikaator = as.numeric(
          KMI_klass == kategooria
        )
      )
      
      # Kategooriasse kuuluvate osalejate arv
      juhtumeid <- sum(
        alamdisain$variables$KMI_indikaator
      )
      
      # Kaalutud osakaal ja standardviga
      hinnang <- svymean(
        ~KMI_indikaator,
        alamdisain,
        na.rm = TRUE
      )
      
      p <- as.numeric(coef(hinnang))
      se <- as.numeric(SE(hinnang))
      
      # Efektiivne valimimaht
      n_eff <- if (p > 0 && p < 1 && se > 0) {
        min(n, p * (1 - p) / se^2)
      } else if (p == 0 || p == 1) {
        n
      } else {
        NA_real_
      }
      
      data.frame(
        Ryhmitamistunnus = ryhmatunnus,
        Ryhm = ryhm,
        KMI_kategooria = kategooria,
        Valimimaht = n,
        Juhtumeid = juhtumeid,
        Osakaal = p,
        Standardviga = se,
        Efektiivne_valimimaht = n_eff,
        Vabadusastmed = df
      )
    }))
  })
  
  do.call(rbind, tulemused)
}

# Koikide rahvastikuruhmade tulemuste uhendamine
kmi_usaldusvaarsus <- rbind(
  arvuta_kmi_usaldusvaarsus(
    nhanes_disain_analyys, "Sugu"
  ),
  arvuta_kmi_usaldusvaarsus(
    nhanes_disain_analyys, "Vanuseruhm"
  ),
  arvuta_kmi_usaldusvaarsus(
    disain_haridus, "Haridustase"
  ),
  arvuta_kmi_usaldusvaarsus(
    nhanes_disain_analyys, "Etniline_ryhm"
  )
)

rownames(kmi_usaldusvaarsus) <- NULL

# Tulemuste kuvamine
print(kmi_usaldusvaarsus)

# Tabeli mootmed
print(dim(kmi_usaldusvaarsus))

# Efektiivsete valimimahtude kokkuvote
print(summary(
  kmi_usaldusvaarsus$Efektiivne_valimimaht
))

# Vaikese efektiivse valimimahuga hinnangud
print(subset(
  kmi_usaldusvaarsus,
  Efektiivne_valimimaht < 30
))

# Kvaliteedikontroll
stopifnot(
  nrow(kmi_usaldusvaarsus) == 64,
  ncol(kmi_usaldusvaarsus) == 9,
  all(is.finite(as.matrix(
    kmi_usaldusvaarsus[, 4:9]
  ))),
  all(kmi_usaldusvaarsus$Juhtumeid >= 0),
  all(
    kmi_usaldusvaarsus$Juhtumeid <=
      kmi_usaldusvaarsus$Valimimaht
  ),
  all(kmi_usaldusvaarsus$Osakaal >= 0),
  all(kmi_usaldusvaarsus$Osakaal <= 1),
  all(kmi_usaldusvaarsus$Standardviga >= 0),
  all(kmi_usaldusvaarsus$Efektiivne_valimimaht > 0),
  all(
    kmi_usaldusvaarsus$Efektiivne_valimimaht <=
      kmi_usaldusvaarsus$Valimimaht
  ),
  !anyDuplicated(kmi_usaldusvaarsus[, 1:3])
)

cat("\nKMI valimimahtude kontroll edukalt labitud.\n")

# 8.2.2.2. KMI osakaalude avaldamiskolblikkus --------

# Olemasoleva kvaliteeditabeli koopia
kmi_avaldamiskolblikkus <- kmi_usaldusvaarsus

# Kontrollime Korn-Graubardi meetodi sisendeid
stopifnot(
  all(kmi_avaldamiskolblikkus$Osakaal > 0),
  all(kmi_avaldamiskolblikkus$Osakaal < 1),
  all(kmi_avaldamiskolblikkus$Vabadusastmed > 0)
)

# Vabadusastmetega korrigeeritud efektiivne valimimaht
kmi_avaldamiskolblikkus$KG_valimimaht <- with(
  kmi_avaldamiskolblikkus,
  Efektiivne_valimimaht *
    (
      qt(0.975, df = Valimimaht - 1) /
        qt(0.975, df = Vabadusastmed)
    )^2
)

# Efektiivne juhtumite arv
kmi_avaldamiskolblikkus$KG_juhtumeid <- with(
  kmi_avaldamiskolblikkus,
  Osakaal * KG_valimimaht
)

# Korn-Graubardi 95% usaldusvahemiku alumine piir
kmi_avaldamiskolblikkus$KG_UV_alumine <- with(
  kmi_avaldamiskolblikkus,
  qbeta(
    0.025,
    KG_juhtumeid,
    KG_valimimaht - KG_juhtumeid + 1
  )
)

# Korn-Graubardi 95% usaldusvahemiku ulemine piir
kmi_avaldamiskolblikkus$KG_UV_ulemine <- with(
  kmi_avaldamiskolblikkus,
  qbeta(
    0.975,
    KG_juhtumeid + 1,
    KG_valimimaht - KG_juhtumeid
  )
)

# Usaldusvahemiku absoluutne laius protsendipunktides
kmi_avaldamiskolblikkus$UV_laius_pp <- with(
  kmi_avaldamiskolblikkus,
  (KG_UV_ulemine - KG_UV_alumine) * 100
)

# Usaldusvahemiku suhteline laius protsentides
kmi_avaldamiskolblikkus$UV_suhteline_laius <- with(
  kmi_avaldamiskolblikkus,
  (KG_UV_ulemine - KG_UV_alumine) / Osakaal * 100
)

# Taiendosakaalu suhteline usaldusvahemiku laius
kmi_avaldamiskolblikkus$UV_taiend_laius <- with(
  kmi_avaldamiskolblikkus,
  (KG_UV_ulemine - KG_UV_alumine) /
    (1 - Osakaal) * 100
)

# NCHS-i arvuliste kriteeriumide rakendamine
kmi_avaldamiskolblikkus$Avaldamisstaatus <- with(
  kmi_avaldamiskolblikkus,
  ifelse(
    Valimimaht < 30 |
      Efektiivne_valimimaht < 30 |
      UV_laius_pp >= 30 |
      (
        UV_laius_pp > 5 &
          UV_suhteline_laius > 130
      ),
    "Mitte avaldada",
    ifelse(
      Vabadusastmed < 8 |
        (
          UV_laius_pp > 5 &
            UV_taiend_laius > 130
        ),
      "Vajab taiendavat hindamist",
      "Vastab arvulistele kriteeriumidele"
    )
  )
)

# Avaldamisstaatuste jaotus
print(table(
  kmi_avaldamiskolblikkus$Avaldamisstaatus
))

# Probleemsete hinnangute kuvamine
print(subset(
  kmi_avaldamiskolblikkus,
  Avaldamisstaatus != "Vastab arvulistele kriteeriumidele",
  select = c(
    Ryhmitamistunnus,
    Ryhm,
    KMI_kategooria,
    Valimimaht,
    Juhtumeid,
    Osakaal,
    Efektiivne_valimimaht,
    Vabadusastmed,
    KG_UV_alumine,
    KG_UV_ulemine,
    UV_laius_pp,
    UV_suhteline_laius,
    Avaldamisstaatus
  )
))

# Tabeli mootmed
print(dim(kmi_avaldamiskolblikkus))

# Kvaliteedikontroll
stopifnot(
  nrow(kmi_avaldamiskolblikkus) == 64,
  ncol(kmi_avaldamiskolblikkus) == 17,
  all(is.finite(as.matrix(
    kmi_avaldamiskolblikkus[, 4:16]
  ))),
  all(kmi_avaldamiskolblikkus$KG_UV_alumine >= 0),
  all(kmi_avaldamiskolblikkus$KG_UV_ulemine <= 1),
  all(
    kmi_avaldamiskolblikkus$KG_UV_alumine <=
      kmi_avaldamiskolblikkus$Osakaal
  ),
  all(
    kmi_avaldamiskolblikkus$Osakaal <=
      kmi_avaldamiskolblikkus$KG_UV_ulemine
  ),
  !anyNA(kmi_avaldamiskolblikkus$Avaldamisstaatus),
  !anyDuplicated(kmi_avaldamiskolblikkus[, 1:3])
)

cat("\nKMI avaldamiskolblikkuse kontroll edukalt labitud.\n")

# 8.2.2.3. Avaldamiskriteeriumide valideerimine --------

# Piiramata efektiivne valimimaht
kmi_avaldamiskolblikkus$Efektiivne_valimimaht_toores <- with(
  kmi_avaldamiskolblikkus,
  Osakaal * (1 - Osakaal) / Standardviga^2
)

# Piiratud ja piiramata valimimahtude vordlus
print(subset(
  kmi_avaldamiskolblikkus,
  Efektiivne_valimimaht_toores > Valimimaht,
  select = c(
    Ryhmitamistunnus,
    Ryhm,
    KMI_kategooria,
    Valimimaht,
    Efektiivne_valimimaht,
    Efektiivne_valimimaht_toores
  )
))

# Taiendosakaalu ebausaldusvaarsuse markus
kmi_avaldamiskolblikkus$Taiendosakaalu_markus <- with(
  kmi_avaldamiskolblikkus,
  UV_laius_pp > 5 &
    UV_taiend_laius > 130
)

print(table(
  kmi_avaldamiskolblikkus$Taiendosakaalu_markus
))

# Nulljuhtumite kontroll
print(subset(
  kmi_avaldamiskolblikkus,
  Juhtumeid == 0 | Juhtumeid == Valimimaht
))

# Vabadusastmete kontroll
print(table(
  kmi_avaldamiskolblikkus$Vabadusastmed
))

# Tabeli mootmed
print(dim(kmi_avaldamiskolblikkus))

# 8.2.3. Kvaliteedihinnangute eksportimine --------

# Eksporditavad kvaliteeditabelid
kvaliteedi_tabelid <- list(
  "06_Keskmiste_usaldusvaarsus.csv" =
    keskmiste_usaldusvaarsus,
  
  "07_KMI_avaldamiskolblikkus.csv" =
    kmi_avaldamiskolblikkus
)

# Tabelite eksportimine
for (failinimi in names(kvaliteedi_tabelid)) {
  
  write.csv2(
    kvaliteedi_tabelid[[failinimi]],
    file = file.path(
      tulemuste_kaust,
      failinimi
    ),
    row.names = FALSE,
    fileEncoding = "UTF-8"
  )
}

# Eksporditud failide asukohad
kvaliteedi_failid <- file.path(
  tulemuste_kaust,
  names(kvaliteedi_tabelid)
)

# Failide tagasilugemine ja sisuline kontroll
kvaliteedi_ekspordi_kontroll <- do.call(
  rbind,
  lapply(names(kvaliteedi_tabelid), function(failinimi) {
    
    algne <- kvaliteedi_tabelid[[failinimi]]
    
    loetud <- read.csv2(
      file.path(tulemuste_kaust, failinimi),
      fileEncoding = "UTF-8",
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    
    algne[] <- lapply(algne, function(x) {
      if (is.factor(x)) as.character(x) else x
    })
    
    data.frame(
      Fail = failinimi,
      Ridu = nrow(loetud),
      Veerge = ncol(loetud),
      Mootmed_klapivad = identical(
        dim(algne), dim(loetud)
      ),
      Veerunimed_klapivad = identical(
        names(algne), names(loetud)
      ),
      Sisu_klapib = isTRUE(
        all.equal(
          algne,
          loetud,
          tolerance = 1e-10,
          check.attributes = FALSE
        )
      )
    )
  })
)

# Kontrolli tulemuste kuvamine
print(kvaliteedi_ekspordi_kontroll)

# Automaatne kvaliteedikontroll
stopifnot(
  length(kvaliteedi_failid) == 2,
  all(file.exists(kvaliteedi_failid)),
  all(file.info(kvaliteedi_failid)$size > 0),
  all(kvaliteedi_ekspordi_kontroll$Mootmed_klapivad),
  all(kvaliteedi_ekspordi_kontroll$Veerunimed_klapivad),
  all(kvaliteedi_ekspordi_kontroll$Sisu_klapib)
)

cat("\nKvaliteedihinnangute eksport ja kontroll edukalt lopetatud.\n")

# 8.3. Tulemuste sisuline tolgendamine --------

# 8.3.1. Tolgendamiseks vajalike tulemuste koondamine --------

# Valimi kujunemine
cat("\n1. VALIMI KUJUNEMINE\n")
print(valimi_kujunemine)

# Toitumisnaitajate kirjeldav statistika
cat("\n2. TOITUMISNAITAJAD\n")
print(toitumise_koondtabel)

# Kehakaal ja KMI rahvastikuruhmade kaupa
cat("\n3. KEHAKAAL JA KMI\n")
print(subset(
  rahvastikuryhmade_uv,
  Tunnus %in% c("BMXWT", "BMXBMI")
))

# Rasvumise osakaal ja usaldusvahemikud
cat("\n4. RASVUMISE OSAKAAL\n")
print(subset(
  kmi_avaldamiskolblikkus,
  KMI_kategooria == "Rasvumine",
  select = c(
    Ryhmitamistunnus,
    Ryhm,
    Valimimaht,
    Osakaal,
    KG_UV_alumine,
    KG_UV_ulemine,
    Avaldamisstaatus
  )
))

# Keskmiste statistiline tapsus
cat("\n5. KESKMISTE STATISTILINE TAPSUS\n")
print(table(
  keskmiste_usaldusvaarsus$Tapsus
))

# Madalama tapsusega hinnangud
print(subset(
  keskmiste_usaldusvaarsus,
  RSE_protsent > 20
))

# KMI hinnangute avaldamiskolblikkus
cat("\n6. KMI AVALDAMISKOLBLIKKUS\n")
print(table(
  kmi_avaldamiskolblikkus$Avaldamisstaatus
))

cat("\nTolgendamiseks vajalikud tulemused kuvatud.\n")




# 8.3.2. Tulemuste sisuline kokkuvote --------

# NHANES 2017-2018 kirjeldava statistika tulemused

# 1. Analuusivalim
# Algandmestikus oli 9254 osalejat.
# Loplik analuusivalim koosneb 4614 osalejast.
# Haridustaseme analuusis on 4607 osalejat.
# Valimidisaini vabadusastmete arv on 15.

# 2. Toitumisnaitajad
# Keskmine energiatarbimine on 2154.6 kcal.
# Keskmine valgutarbimine on 81.9 g.
# Keskmine susivesikute tarbimine on 247.9 g.
# Keskmine rasvatarbimine on 88.1 g.
# Keskmine kiudainete tarbimine on 16.8 g.
# Keskmine naatriumi tarbimine on 3526.7 mg.
# Koigi toitumisnaitajate keskmised uletavad
# mediaane, mis viitab paremale kalduvatele jaotustele.

# 3. Kehakaal ja KMI
# Meeste keskmine kehakaal on 91.6 kg.
# Naiste keskmine kehakaal on 77.8 kg.
# Meeste keskmine KMI on 29.70 kg/m2.
# Naiste keskmine KMI on 29.92 kg/m2.
# Suurim keskmine KMI vanuseruhmade vordluses
# esineb 40-59-aastaste seas.

# 4. Rasvumise levimus
# Meeste kaalutud rasvumise osakaal on 43.9%.
# Naiste kaalutud rasvumise osakaal on 42.5%.
# Vanuseruhmade suurim punkthinnang esineb
# 40-59-aastaste seas (45.1%).
# Haridustasemete vahel ilmnevad kirjeldavad
# erinevused rasvumise levimuses.
# Erinevused ilmnevad ka etniliste ruhmade vahel.

# 5. Statistiline tapsus
# 176 keskmisest hinnangust:
# 167 on korge tapsusega;
# 6 on mooduka tapsusega;
# 2 on madala tapsusega;
# 1 vajab taiendavat hindamist.
# Koik ule 20% suhtelise standardveaga
# hinnangud puudutavad alkoholi tarbimist.

# 6. Avaldamiskolblikkus
# 64 KMI osakaalu hinnangust 63 vastavad
# rakendatud arvulistele avaldamiskriteeriumidele.
# Uks hinnang ei vasta avaldamiskriteeriumidele.
# Seda hinnangut ei esitata avalikes tulemustes.

# 7. Tolgendamise piirangud
# Tulemused on kirjeldavad ja kohandamata.
# Ruhmade erinevuste statistilist olulisust
# ei ole selles moodulis veel testitud.
# Kirjeldavad erinevused ei toenda pohjuslikkust.
# Uhe paeva toitumisandmed ei kirjelda otseselt
# inimese tavaparast pikaajalist toitumist.
# Statistiline tapsus ei valista sustemaatilisi vigu.




# 8.4. Metoodika ja piirangute dokumenteerimine --------

# 8.4.1. Andmeallikas ja uuringudisain --------

# Andmeallikas: NHANES 2017-2018.
# Tegemist on labiloikelise rahvastiku-uuringuga.
# Analuusis arvestatakse keeruka valimidisainiga:
# - valimikaalud;
# - valimikihid;
# - esmased valimiuksused.
# Toitumisandmed parinevad esimese paeva
# 24 tunni toitumisintervjuust.

# 8.4.2. Statistilised meetodid --------

# Kasutatud on R-i survey paketti.
# Arvutatud on kaalutud keskmised, standardhalbed,
# standardvead, kvartiilid ja osakaalud.
# Statistiliste hinnangute ebakindlust kirjeldavad
# 95% usaldusvahemikud.
# KMI osakaalude puhul on kasutatud logit-meetodit
# ning kvaliteedihindamisel Korn-Graubardi meetodit.

# 8.4.3. Statistilise kvaliteedi hindamine --------

# Keskmiste tapsust hinnati suhtelise standardveaga.
# RSE kategooriad on projekti diagnostilised
# piirmaarad, mitte ametlikud avaldamisstandardid.
# KMI osakaalude hindamisel rakendati NCHS-i
# 2017. aasta avaldamisstandardi arvulisi kriteeriume.
# Meetodi taielik soltumatu valideerimine
# ei ole veel tehtud.

# 8.4.4. Analuusi piirangud --------

# Labiloikeline uuring ei voimalda tuvastada
# pohjuslikke seoseid.
# Uhe paeva toitumisintervjuu ei kirjelda
# inimese tavaparast pikaajalist toitumist.
# Toitumisandmed pohinevad eneseraporteerimisel
# ning voivad sisaldada mootmisvigu.
# Analuusivalimi moodustamine voib tekitada
# valikunihet.
# Valimikaalud ei korvalda automaatselt
# koiki sustemaatilisi vigu.
# Ruhmade kirjeldavad hinnangud ei ole
# kohandatud segavate tegurite suhtes.
# KMI ei erista rasvamassi lihasmassist.
# Tulemusi ei saa otse uldistada Eesti rahvastikule.

# 8.4.5. Metoodilised allikad --------

# NHANES 2017-2018:
# https://wwwn.cdc.gov/nchs/nhanes/

# NHANES-i analuusijuhendid:
# https://wwwn.cdc.gov/nchs/nhanes/analyticguidelines.aspx

# NCHS Data Presentation Standards for Proportions:
# https://www.cdc.gov/nchs/data/series/sr_02/sr02_175.pdf

# 8.4.6. Edasine analuus --------

# Jargmistes moodulites hinnatakse statistilisi
# seoseid ja ruhmadevahelisi erinevusi.
# Seejarel rakendatakse mitmetunnuselisi mudeleid,
# arvestades voimalike segavate teguritega.


# 8.5. Kirjeldava statistika lop kontroll --------

# Koik oodatavad valjundfailid
koik_tulemuste_failid <- c(
  eksporditud_failid,
  kvaliteedi_failid
)

# Loplik kvaliteedikontroll
stopifnot(
  nrow(nhanes_valim) == 4614,
  nrow(rahvastikuryhmade_uv) == 176,
  nrow(kmi_ryhmade_uv) == 64,
  nrow(keskmiste_usaldusvaarsus) == 176,
  nrow(kmi_avaldamiskolblikkus) == 64,
  length(koik_tulemuste_failid) == 7,
  all(file.exists(koik_tulemuste_failid)),
  all(file.info(koik_tulemuste_failid)$size > 0)
)

cat("\n========================================\n")
cat("KIRJELDAVA STATISTIKA MOODUL LOPETATUD\n")
cat("========================================\n")
cat("Analuusivalim: ", nrow(nhanes_valim), "\n")
cat("Keskmiste hinnanguid: 176\n")
cat("KMI osakaalude hinnanguid: 64\n")
cat("Valjundfaile: 7\n")
cat("Loplik kvaliteedikontroll edukalt labitud.\n")