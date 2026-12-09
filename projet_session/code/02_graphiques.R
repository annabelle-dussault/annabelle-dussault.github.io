library(tidyverse)

# Relire le csv
isf <- read_csv("projet_session/data/isf_1926_2025.csv")

# On garde seulement le Québec et l'Ontario
qc_on <- filter(isf, province %in% c("Quebec", "Ontario"))

# Graphique de contexte : l'indice de fécondité de 1926 à 2025 pour Qc et On
ggplot(qc_on, aes(x = annee, y = isf, color = province)) +
    annotate("rect", xmin = 1988, xmax = 1997, ymin = -Inf, ymax = Inf, alpha = 0.15, fill = "mediumpurple") +
    annotate("rect", xmin = 2005, xmax = 2025, ymin = -Inf, ymax = Inf, alpha = 0.15, fill = "darkseagreen") +
  geom_line() +
    annotate("text", x = 1992.5, y = 4.2, label = "Prime\nau bébé",
           size = 3) +                                                # <- étiquette de la prime
  annotate("text", x = 2015.5, y = 4.2, label = "RQAP",
           size = 3) +  
  scale_x_continuous(breaks = seq(1930, 2020, 10)) +
  scale_y_continuous(breaks = seq(1, 4.5, 0.25)) +
  scale_color_discrete(labels = c("Ontario" = "Ontario", "Quebec" = "Québec")) +
  labs(title = "Indice de fécondité au Québec et en Ontario, 1926-2025",
       x = "Année",
       y = "Enfants par femme",
       color = "Province",
       caption = "Sources : Statistique Canada, Regards sur la société canadienne (2018) pour 1926-1990;\ntableau 13-10-0418-01 pour 1991-2025.") +
  theme_minimal() +
  theme(legend.position = "bottom")

#On sauvegarde le graphique et on l'enregistre comme image
ggsave("projet_session/images/graphique1_contexte.png", width = 10, height = 6)
