# ============================================================
# P01 – Rahvastiku terviseandmete analüütika
# 08_Visualiseerimine.R
#
# Analüüsitase: I
# Andmeallikas: NHANES 2017–2018
# Kuupäev: 12.12.2026
#
# Eesmärk:
# Kaalutud statistiliste hinnangute visualiseerimine
# koos 95% usaldusvahemikega.
# ============================================================


# ============================================================
# 1. Ettevalmistus
# ============================================================

# 1.1. Vajalik tarkvarapakett

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)


# 1.2. Sisendandmete kaust

jooniste_sisendkaust <- file.path(
  "05_Tulemused",
  "01_Kirjeldav_statistika"
)


# 1.3. Jooniste väljundkaust

jooniste_kaust <- file.path(
  "05_Tulemused",
  "02_Visualiseeringud"
)

dir.create(
  jooniste_kaust,
  recursive = TRUE,
  showWarnings = FALSE
)


# 1.4. Statistiliste tulemuste importimine

jooniste_keskmised <- read.csv2(
  file.path(
    jooniste_sisendkaust,
    "04_Rahvastikuryhmade_usaldusvahemikud.csv"
  ),
  fileEncoding = "UTF-8"
)

jooniste_osakaalud <- read.csv2(
  file.path(
    jooniste_sisendkaust,
    "05_KMI_osakaalude_usaldusvahemikud.csv"
  ),
  fileEncoding = "UTF-8"
)

jooniste_kvaliteet <- read.csv2(
  file.path(
    jooniste_sisendkaust,
    "07_KMI_avaldamiskolblikkus.csv"
  ),
  fileEncoding = "UTF-8"
)


# 1.5. Sisendandmete kontroll

stopifnot(
  nrow(jooniste_keskmised) == 176,
  nrow(jooniste_osakaalud) == 64,
  nrow(jooniste_kvaliteet) == 64,
  dir.exists(jooniste_kaust)
)

dim(jooniste_keskmised)
dim(jooniste_osakaalud)
dim(jooniste_kvaliteet)

names(jooniste_keskmised)
names(jooniste_osakaalud)
names(jooniste_kvaliteet)

head(jooniste_keskmised)
head(jooniste_osakaalud)

cat("\nVisualiseerimise ettevalmistus lõpetatud.\n")

# ============================================================
# 2. Kaalutud keskmine KMI soo ja vanuseruhmade jargi
# ============================================================

# 2.1. Joonise andmete valimine

kmi_joonise_andmed <- subset(
  jooniste_keskmised,
  Tunnus == "BMXBMI" &
    Ryhmitamistunnus %in% c("Sugu", "Vanuseruhm")
)


# 2.2. Andmete kvaliteedikontroll

stopifnot(
  nrow(kmi_joonise_andmed) == 5,
  all(is.finite(kmi_joonise_andmed$Keskmine)),
  all(is.finite(kmi_joonise_andmed$UV_alumine)),
  all(is.finite(kmi_joonise_andmed$UV_ulemine)),
  all(kmi_joonise_andmed$UV_alumine <=
        kmi_joonise_andmed$Keskmine),
  all(kmi_joonise_andmed$UV_ulemine >=
        kmi_joonise_andmed$Keskmine)
)

print(kmi_joonise_andmed)


# 2.3. Ruhmade jarjestamine

kmi_joonise_andmed$Ryhm <- factor(
  kmi_joonise_andmed$Ryhm,
  levels = c("Mees", "Naine", "20-39", "40-59", "60+")
)

kmi_joonise_andmed$Ryhmitamistunnus <- factor(
  kmi_joonise_andmed$Ryhmitamistunnus,
  levels = c("Sugu", "Vanuseruhm"),
  labels = c("Sugu", "Vanuserühm")
)

stopifnot(
  !anyNA(kmi_joonise_andmed$Ryhm),
  !anyNA(kmi_joonise_andmed$Ryhmitamistunnus)
)


# 2.4. Projekti uhtne visuaalne stiil

p01_teema <- theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 16
    ),
    plot.subtitle = element_text(
      size = 11,
      colour = "#52616B"
    ),
    plot.caption = element_text(
      size = 9,
      colour = "#52616B",
      hjust = 0
    ),
    strip.text = element_text(
      face = "bold",
      size = 12
    ),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    plot.title.position = "plot",
    plot.caption.position = "plot",
    plot.margin = margin(15, 20, 15, 15)
  )


# 2.5. Joonise koostamine

joonis_01 <- ggplot(
  kmi_joonise_andmed,
  aes(x = Ryhm, y = Keskmine)
) +
  geom_errorbar(
    aes(
      ymin = UV_alumine,
      ymax = UV_ulemine
    ),
    width = 0.15,
    linewidth = 0.8,
    colour = "#164E63"
  ) +
  geom_point(
    size = 3.5,
    colour = "#164E63"
  ) +
  geom_text(
    aes(
      y = UV_ulemine,
      label = formatC(
        Keskmine,
        format = "f",
        digits = 2,
        decimal.mark = ","
      )
    ),
    vjust = -0.8,
    size = 3.5,
    colour = "#164E63"
  ) +
  facet_grid(
    . ~ Ryhmitamistunnus,
    scales = "free_x",
    space = "free_x"
  ) +
  scale_y_continuous(
    expand = expansion(mult = c(0.10, 0.20))
  ) +
  labs(
    title = "Keskmine kehamassiindeks rahvastikurühmades",
    subtitle = paste(
      "Kaalutud keskmised ja 95% usaldusvahemikud",
      "| USA täiskasvanud"
    ),
    x = NULL,
    y = "Kehamassiindeks (kg/m²)",
    caption = paste(
      "Allikas: NHANES 2017–2018.",
      "Analüüsivalim: n = 4614.",
      "\nArvutustes on arvestatud kompleksse valimidisainiga."
    )
  ) +
  p01_teema


# 2.6. Joonise kuvamine

print(joonis_01)


# 2.7. Joonise salvestamine

ggsave(
  filename = file.path(
    jooniste_kaust,
    "01_KMI_keskmine.png"
  ),
  plot = joonis_01,
  width = 10,
  height = 6,
  units = "in",
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(
    jooniste_kaust,
    "01_KMI_keskmine.pdf"
  ),
  plot = joonis_01,
  width = 10,
  height = 6,
  units = "in",
  device = grDevices::cairo_pdf,
  bg = "white"
)


# 2.8. Valjundfailide kontroll

joonis_01_failid <- file.path(
  jooniste_kaust,
  c(
    "01_KMI_keskmine.png",
    "01_KMI_keskmine.pdf"
  )
)

stopifnot(
  all(file.exists(joonis_01_failid)),
  all(file.info(joonis_01_failid)$size > 0)
)

cat("\nEsimene statistiline joonis salvestatud.\n")

# ============================================================
# 3. Rasvumise osakaal rahvastikuruhmades
# ============================================================

# 3.1. Rasvumise hinnangute valimine

rasvumise_joonise_andmed <- subset(
  jooniste_osakaalud,
  KMI_kategooria == "Rasvumine"
)


# 3.2. Avaldamiskolblikkuse andmete valimine

rasvumise_kvaliteet <- subset(
  jooniste_kvaliteet,
  KMI_kategooria == "Rasvumine",
  select = c(
    Ryhmitamistunnus,
    Ryhm,
    KMI_kategooria,
    Avaldamisstaatus
  )
)


# 3.3. Statistiliste hinnangute ja kvaliteedi uhendamine

rasvumise_joonise_andmed <- merge(
  rasvumise_joonise_andmed,
  rasvumise_kvaliteet,
  by = c(
    "Ryhmitamistunnus",
    "Ryhm",
    "KMI_kategooria"
  ),
  all.x = TRUE,
  sort = FALSE
)


# 3.4. Andmete kvaliteedikontroll

stopifnot(
  nrow(rasvumise_joonise_andmed) == 16,
  !anyNA(rasvumise_joonise_andmed$Avaldamisstaatus),
  all(is.finite(rasvumise_joonise_andmed$Osakaal)),
  all(rasvumise_joonise_andmed$UV_alumine >= 0),
  all(rasvumise_joonise_andmed$UV_ulemine <= 1),
  all(rasvumise_joonise_andmed$UV_alumine <=
        rasvumise_joonise_andmed$Osakaal),
  all(rasvumise_joonise_andmed$UV_ulemine >=
        rasvumise_joonise_andmed$Osakaal)
)

print(
  rasvumise_joonise_andmed[
    , c(
      "Ryhmitamistunnus",
      "Ryhm",
      "Osakaal",
      "Avaldamisstaatus"
    )
  ]
)


# 3.5. Avaldamiseks sobivate hinnangute valimine

rasvumise_avalikud_andmed <- subset(
  rasvumise_joonise_andmed,
  Avaldamisstaatus ==
    "Vastab arvulistele kriteeriumidele"
)

stopifnot(
  nrow(rasvumise_avalikud_andmed) == 15
)


# 3.6. Osakaalude teisendamine protsentideks

rasvumise_avalikud_andmed$Protsent <-
  rasvumise_avalikud_andmed$Osakaal * 100

rasvumise_avalikud_andmed$UV_alumine_pp <-
  rasvumise_avalikud_andmed$UV_alumine * 100

rasvumise_avalikud_andmed$UV_ulemine_pp <-
  rasvumise_avalikud_andmed$UV_ulemine * 100


# 3.7. Ruhmitamistunnuste nimetused

rasvumise_avalikud_andmed$Ryhmitamistunnus <- factor(
  rasvumise_avalikud_andmed$Ryhmitamistunnus,
  levels = c(
    "Sugu",
    "Vanuseruhm",
    "Haridustase",
    "Etniline_ryhm"
  ),
  labels = c(
    "Sugu",
    "Vanuserühm",
    "Haridustase",
    "Etniline rühm"
  )
)

stopifnot(
  !anyNA(rasvumise_avalikud_andmed$Ryhmitamistunnus)
)


# 3.8. Joonise koostamine

joonis_02 <- ggplot(
  rasvumise_avalikud_andmed,
  aes(
    x = Protsent,
    y = reorder(Ryhm, Protsent)
  )
) +
  geom_errorbar(
    aes(
      xmin = UV_alumine_pp,
      xmax = UV_ulemine_pp
    ),
    orientation = "y",
    width = 0.18,
    linewidth = 0.8,
    colour = "#164E63"
  ) +
  geom_point(
    size = 3,
    colour = "#164E63"
  ) +
  geom_text(
    aes(
      x = UV_ulemine_pp,
      label = paste0(
        formatC(
          Protsent,
          format = "f",
          digits = 1,
          decimal.mark = ","
        ),
        "%"
      )
    ),
    hjust = -0.25,
    size = 3.3,
    colour = "#164E63"
  ) +
  facet_grid(
    Ryhmitamistunnus ~ .,
    scales = "free_y",
    space = "free_y"
  ) +
  scale_x_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, 20),
    labels = function(x) paste0(x, "%")
  ) +
  labs(
    title = "Rasvumise osakaal rahvastikurühmades",
    subtitle = paste(
      "Kaalutud osakaalud ja 95% logit-usaldusvahemikud",
      "\nRasvumine: KMI vähemalt 30 kg/m²"
    ),
    x = "Rasvumise osakaal",
    y = NULL,
    caption = paste(
      "Allikas: NHANES 2017–2018. Analüüsivalim: n = 4614.",
      "\nHaridustaseme analüüs: n = 4607.",
      "\nÜks etnilise rühma hinnang jäeti välja",
      "rakendatud kvaliteedikriteeriumide alusel."
    )
  ) +
  p01_teema +
  theme(
    panel.grid.major.x = element_line(
      colour = "#E5E7EB"
    ),
    panel.grid.major.y = element_blank(),
    panel.spacing.y = grid::unit(1, "lines"),
    strip.text.y = element_text(angle = 0)
  )


# 3.9. Joonise kuvamine

print(joonis_02)


# 3.10. Joonise salvestamine

ggsave(
  filename = file.path(
    jooniste_kaust,
    "02_Rasvumise_osakaal.png"
  ),
  plot = joonis_02,
  width = 12,
  height = 10,
  units = "in",
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(
    jooniste_kaust,
    "02_Rasvumise_osakaal.pdf"
  ),
  plot = joonis_02,
  width = 12,
  height = 10,
  units = "in",
  device = grDevices::cairo_pdf,
  bg = "white"
)


# 3.11. Valjundfailide kontroll

joonis_02_failid <- file.path(
  jooniste_kaust,
  c(
    "02_Rasvumise_osakaal.png",
    "02_Rasvumise_osakaal.pdf"
  )
)

stopifnot(
  all(file.exists(joonis_02_failid)),
  all(file.info(joonis_02_failid)$size > 0)
)

cat("\nTeine statistiline joonis salvestatud.\n")
cat("Hinnanguid kokku: 16\n")
cat("Joonisel esitatud hinnanguid: 15\n")
cat("Kvaliteedikriteeriumide alusel valja jaetud: 1\n")

# ============================================================
# 4. Paevane energiatarbimine rahvastikuruhmades
# ============================================================

# 4.1. Joonise andmete valimine

energia_joonise_andmed <- subset(
  jooniste_keskmised,
  Tunnus == "DR1TKCAL"
)


# 4.2. Andmete kvaliteedikontroll

stopifnot(
  nrow(energia_joonise_andmed) == 16,
  all(is.finite(energia_joonise_andmed$Keskmine)),
  all(is.finite(energia_joonise_andmed$UV_alumine)),
  all(is.finite(energia_joonise_andmed$UV_ulemine)),
  all(energia_joonise_andmed$UV_alumine >= 0),
  all(energia_joonise_andmed$UV_alumine <=
        energia_joonise_andmed$Keskmine),
  all(energia_joonise_andmed$UV_ulemine >=
        energia_joonise_andmed$Keskmine)
)

print(energia_joonise_andmed)


# 4.3. Ruhmitamistunnuste nimetused

energia_joonise_andmed$Ryhmitamistunnus <- factor(
  energia_joonise_andmed$Ryhmitamistunnus,
  levels = c(
    "Sugu",
    "Vanuseruhm",
    "Haridustase",
    "Etniline_ryhm"
  ),
  labels = c(
    "Sugu",
    "Vanuserühm",
    "Haridustase",
    "Etniline rühm"
  )
)

stopifnot(
  !anyNA(energia_joonise_andmed$Ryhmitamistunnus)
)


# 4.4. Joonise koostamine

joonis_03 <- ggplot(
  energia_joonise_andmed,
  aes(
    x = Keskmine,
    y = reorder(Ryhm, Keskmine)
  )
) +
  geom_errorbar(
    aes(
      xmin = UV_alumine,
      xmax = UV_ulemine
    ),
    orientation = "y",
    width = 0.18,
    linewidth = 0.8,
    colour = "#164E63"
  ) +
  geom_point(
    size = 3,
    colour = "#164E63"
  ) +
  geom_text(
    aes(
      x = UV_ulemine,
      label = formatC(
        Keskmine,
        format = "f",
        digits = 0,
        big.mark = " "
      )
    ),
    hjust = -0.25,
    size = 3.3,
    colour = "#164E63"
  ) +
  facet_grid(
    Ryhmitamistunnus ~ .,
    scales = "free_y",
    space = "free_y"
  ) +
  scale_x_continuous(
    labels = function(x) format(
      x,
      big.mark = " ",
      scientific = FALSE,
      trim = TRUE
    ),
    expand = expansion(mult = c(0.08, 0.20))
  ) +
  labs(
    title = "Päevane energiatarbimine rahvastikurühmades",
    subtitle = paste(
      "Kaalutud keskmised ja 95% usaldusvahemikud",
      "\nEsimese päeva toitumisintervjuu"
    ),
    x = "Energiatarbimine (kcal päevas)",
    y = NULL,
    caption = paste(
      "Allikas: NHANES 2017–2018. Analüüsivalim: n = 4614.",
      "\nHaridustaseme analüüs: n = 4607.",
      "\nHinnangud põhinevad eneseraporteeritud toitumisandmetel."
    )
  ) +
  p01_teema +
  theme(
    panel.grid.major.x = element_line(
      colour = "#E5E7EB"
    ),
    panel.grid.major.y = element_blank(),
    panel.spacing.y = grid::unit(1, "lines"),
    strip.text.y = element_text(angle = 0)
  )


# 4.5. Joonise kuvamine

print(joonis_03)


# 4.6. Joonise salvestamine

ggsave(
  filename = file.path(
    jooniste_kaust,
    "03_Energiatarbimine.png"
  ),
  plot = joonis_03,
  width = 12,
  height = 10,
  units = "in",
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(
    jooniste_kaust,
    "03_Energiatarbimine.pdf"
  ),
  plot = joonis_03,
  width = 12,
  height = 10,
  units = "in",
  device = grDevices::cairo_pdf,
  bg = "white"
)


# 4.7. Valjundfailide kontroll

joonis_03_failid <- file.path(
  jooniste_kaust,
  c(
    "03_Energiatarbimine.png",
    "03_Energiatarbimine.pdf"
  )
)

stopifnot(
  all(file.exists(joonis_03_failid)),
  all(file.info(joonis_03_failid)$size > 0)
)

cat("\nKolmas statistiline joonis salvestatud.\n")
cat("Joonisel esitatud hinnanguid:",
    nrow(energia_joonise_andmed), "\n")

# ============================================================
# 5. Jooniste taiendamine ja kvaliteedikontroll
# ============================================================

# 5.1. Rahvastikuruhmade uhtne jarjestus

rahvastikuryhmade_jarjestus <- unique(
  as.character(jooniste_keskmised$Ryhm)
)

stopifnot(
  length(rahvastikuryhmade_jarjestus) == 16,
  !anyNA(rahvastikuryhmade_jarjestus)
)

# 5.2. Jarjestuse rakendamise funktsioon

jarjesta_rahvastikuryhmad <- function(andmed) {
  
  stopifnot(
    all(andmed$Ryhm %in% rahvastikuryhmade_jarjestus)
  )
  
  andmed$Ryhm <- factor(
    andmed$Ryhm,
    levels = rev(rahvastikuryhmade_jarjestus)
  )
  
  stopifnot(!anyNA(andmed$Ryhm))
  
  return(andmed)
}

# 5.3. Jarjestuse rakendamine

rasvumise_avalikud_andmed <-
  jarjesta_rahvastikuryhmad(
    rasvumise_avalikud_andmed
  )

energia_joonise_andmed <-
  jarjesta_rahvastikuryhmad(
    energia_joonise_andmed
  )

# 5.4. Andmete kontroll

stopifnot(
  nrow(rasvumise_avalikud_andmed) == 15,
  nrow(energia_joonise_andmed) == 16
)

print(rev(rahvastikuryhmade_jarjestus))

cat("\nRahvastikuruhmade jarjestus korrastatud.\n")

# 5.5. Uue jarjestuse rakendamine joonistel

joonis_02$data <- rasvumise_avalikud_andmed
joonis_02 <- joonis_02 + ggplot2::aes(y = Ryhm)

joonis_03$data <- energia_joonise_andmed
joonis_03 <- joonis_03 + ggplot2::aes(y = Ryhm)


# 5.6. Taiendatud jooniste kuvamine

print(joonis_02)
print(joonis_03)


# 5.7. Taiendatud jooniste salvestamise funktsioon

salvesta_joonis <- function(joonis, failinimi) {
  
  ggsave(
    filename = file.path(
      jooniste_kaust,
      paste0(failinimi, ".png")
    ),
    plot = joonis,
    width = 12,
    height = 10,
    units = "in",
    dpi = 300,
    bg = "white"
  )
  
  ggsave(
    filename = file.path(
      jooniste_kaust,
      paste0(failinimi, ".pdf")
    ),
    plot = joonis,
    width = 12,
    height = 10,
    units = "in",
    device = grDevices::cairo_pdf,
    bg = "white"
  )
}


# 5.8. Jooniste uuesti salvestamine

salvesta_joonis(
  joonis_02,
  "02_Rasvumise_osakaal"
)

salvesta_joonis(
  joonis_03,
  "03_Energiatarbimine"
)


# 5.9. Valjundfailide kontroll

koik_jooniste_failid <- c(
  joonis_01_failid,
  joonis_02_failid,
  joonis_03_failid
)

stopifnot(
  length(koik_jooniste_failid) == 6,
  all(file.exists(koik_jooniste_failid)),
  all(file.info(koik_jooniste_failid)$size > 0)
)

cat("\nJooniste jarjestus uuendatud.\n")
cat("Kontrollitud valjundfaile: 6\n")