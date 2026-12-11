library(tidyverse)

# Relire le csv
isf <- read_csv("projet_session/data/isf_1926_2025.csv")

# On garde seulement le Québec et l'Ontario
qc_on <- filter(isf, province %in% c("Quebec", "Ontario"))

# Graphique de contexte : l'indice de fécondité de 1926 à 2025 pour Qc et On
## Base du graphique
ggplot(qc_on, aes(x = annee, y = isf, color = province)) +
## On met les indicateurs des moments avec des politiques favorables à la natalité
    annotate("rect", xmin = 1988, xmax = 1997, ymin = -Inf, ymax = Inf, alpha = 0.15, fill = "mediumpurple") +
    annotate("rect", xmin = 2006, xmax = 2025, ymin = -Inf, ymax = Inf, alpha = 0.15, fill = "darkseagreen") +
  geom_line() +
    annotate("text", x = 1992.5, y = 4.2, label = "Prime\nau bébé",
           size = 3) +                                                # <- étiquette de la prime
  annotate("text", x = 2015.5, y = 4.2, label = "RQAP",
           size = 3) +                                                # <- étiquette du RQAP
  scale_x_continuous(breaks = seq(1930, 2020, 10), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(1, 4.5, 0.25)) +
  scale_color_discrete(labels = c("Ontario" = "Ontario", "Quebec" = "Québec")) +
  ## On met les titres
  labs(title = "Graphique I : Indice de fécondité au Québec et en Ontario, 1926-2025",
       x = "Année",
       y = "Enfants par femme",
       color = "Province",
       caption = "Sources : Statistique Canada, Regards sur la société canadienne (2018) pour 1926-1990;\ntableau 13-10-0418-01 pour 1991-2025.") +
  theme_minimal() +
  theme(legend.position = "bottom",
        plot.title = element_text(hjust = 0.5))

#On sauvegarde le graphique et on l'enregistre comme image
ggsave("projet_session/images/graphique1_contexte.png", width = 10, height = 6)

# On garde seulement Québec Ontario à partir de 1980 + autres provinces 
qc_on_1980 <- filter(isf, province %in% c("Quebec", "Ontario"), annee >= 1980)
autres <- filter(isf, !province %in% c("Quebec", "Ontario"), annee >= 1980)

# On calcule les moyennes d'isf pour les autres provinces canadiennes
moyenne_autres <- autres %>%
  group_by(annee) %>%
  summarise(isf = mean(isf))

# Graphique 2 : Québec et Ontario de 1980 à 2025, avec la moyenne des autres provinces
ggplot(qc_on_1980, aes(x = annee, y = isf, color = province)) +
  # Bandes des deux politiques
  annotate("rect", xmin = 1988, xmax = 1997, ymin = -Inf, ymax = Inf,
           alpha = 0.15, fill = "mediumpurple") +
  annotate("rect", xmin = 2006, xmax = 2025, ymin = -Inf, ymax = Inf,
           alpha = 0.15, fill = "darkseagreen") +
  # Moyenne des 8 autres provinces, en pointillés
  geom_line(data = moyenne_autres, aes(color = "Moyenne des 8 autres provinces"), linetype = "dashed") +
  # On met Québec et Ontario en lignes épaisses
  geom_line(linewidth = 1.2) +
  # Étiquettes
  annotate("text", x = 1992.5, y = 1.85, label = "Prime au bébé", size = 3) +
  annotate("text", x = 2015.5, y = 1.85, label = "RQAP", size = 3) +
  # Axes
  scale_x_continuous(breaks = seq(1980, 2025, 5), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(1.2, 1.9, 0.1)) +
  scale_color_manual(values = c("Quebec" = "#00BFC4",
                              "Ontario" = "#F8766D",
                              "Moyenne des 8 autres provinces" = "grey50"),
                   labels = c("Québec", "Ontario", "Moyenne des 8 autres provinces"),
                   breaks = c("Quebec", "Ontario", "Moyenne des 8 autres provinces")) +
  guides(color = guide_legend(override.aes = list(linetype = c("solid", "solid", "dashed")))) +
  # On met les titres
  labs(title = "Graphique II : Fécondité au Québec, en Ontario et moyenne des autres provinces, 1980-2025",
       x = "Année",
       y = "Enfants par femme",
       color = NULL,
       caption = "Sources : Statistique Canada, Regards sur la société canadienne (2018) pour 1980-1990;\ntableau 13-10-0418-01 pour 1991-2025. Moyenne simple des 8 autres provinces, disponible à partir de 1991.") +
  theme_minimal() +
  theme(legend.position = "bottom",
        plot.title = element_text(hjust = 0.5))

# On sauvegarde le graphique 2
ggsave("projet_session/images/graphique2_comparaison.png", width = 10, height = 6)

# On calcule l'écart (une colonne par province, puis la différence)
ecart <- qc_on_1980 %>%
  pivot_wider(names_from = province, values_from = isf) %>%
  mutate(ecart = Quebec - Ontario)

# Graphique 3 : l'écart Québec moins Ontario, année par année
ggplot(ecart, aes(x = annee, y = ecart, fill = ecart > 0)) +
  # Bandes des deux politiques
  annotate("rect", xmin = 1988, xmax = 1997, ymin = -Inf, ymax = Inf,
           alpha = 0.15, fill = "mediumpurple") +
  annotate("rect", xmin = 2006, xmax = 2025, ymin = -Inf, ymax = Inf,
           alpha = 0.15, fill = "darkseagreen") +
  # Les barres et la ligne du zéro
  geom_col() +
  geom_hline(yintercept = 0) +
  # Étiquettes des bandes
  annotate("text", x = 1992.5, y = 0.2, label = "Prime au bébé", size = 3) +
  annotate("text", x = 2015.5, y = 0.2, label = "RQAP", size = 3) +
  # Axes et couleurs
  scale_x_continuous(breaks = seq(1980, 2025, 5), expand = c(0, 0.5)) +
  scale_fill_manual(values = c("TRUE" = "#00BFC4", "FALSE" = "#F8766D"),
                    labels = c("TRUE" = "Québec au-dessus de l'Ontario",
                               "FALSE" = "Québec sous l'Ontario")) +
  # Titres
  labs(title = "Graphique III : Écart de fécondité entre le Québec et l'Ontario, 1980-2025",
       x = "Année",
       y = "Écart (enfants par femme)",
       fill = NULL,
       caption = "Écart = indice du Québec moins indice de l'Ontario.\nSources : Statistique Canada, Regards sur la société canadienne (2018) pour 1980-1990; tableau 13-10-0418-01 pour 1991-2025.") +
  theme_minimal() +
  theme(legend.position = "bottom",
        plot.title = element_text(hjust = 0.5))

# On sauvegarde le graphique 3
ggsave("projet_session/images/graphique3_ecart.png", width = 10, height = 6)

# On fait un tableau des moyennes : écart moyen Québec moins Ontario, par période
moyennes <- ecart %>%
  ## Si l'année est entre ça et ça, l'année s'appelle X...
  mutate(periode = case_when(
    annee >= 1980 & annee <= 1987 ~ "1980-1987 : avant la prime",
    annee >= 1988 & annee <= 1997 ~ "1988-1997 : prime au bébé",
    annee >= 2000 & annee <= 2005 ~ "2000-2005 : avant le RQAP",
    annee >= 2006 & annee <= 2015 ~ "2006-2015 : RQAP, court terme",
    annee >= 2016 & annee <= 2025 ~ "2016-2025 : RQAP, long terme")) %>%
  filter(!is.na(periode)) %>%
  group_by(periode) %>%
  summarise(ecart_moyen = round(mean(ecart), 2))

moyennes

# On sauvegarde le tableau des moyennes
write_csv(moyennes, "projet_session/data/moyennes_periodes.csv")
