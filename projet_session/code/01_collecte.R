library(tidyverse)
library(cansim)

fec <- get_cansim("13-10-0418-01")

## On met nos données propres dans un nouveau tableau (on garde seulement l'indice synthétique de fécondité, on enlève le Canada et les territoires, et on garde seulement les colonnes année, province et valeur)
isf_provinces <- fec %>%
  filter(Characteristics == "Total fertility rate per female") %>%
  filter(!GEO %in% c("Canada, place of residence of mother",
                     "Northwest Territories including Nunavut, place of residence of mother", "Northwest Territories, place of residence of mother", "Nunavut, place of residence of mother", "Yukon, place of residence of mother")) %>%
  select(REF_DATE, GEO, VALUE)

## On transforme l'année en nombre et on raccourcit les noms de provinces
isf_provinces <- isf_provinces %>%
  mutate(annee = as.numeric(REF_DATE),
         province = str_remove(GEO, ", place of residence of mother"),
         isf = VALUE) %>%
  select(annee, province, isf)

## On sauvegarde les données propres dans le dossier data
write_csv(isf_provinces, "projet_session/data/isf_provinces_1991_2025.csv")

## Données historiques 1926-2016 (Québec et Ontario), extraites d'un article de Statistique Canada
library(rvest)

# Tentative de téléchargement direct de la page bloquée par le site (erreur HTTP 403), même en se présentant comme un navigateur plutôt que comme un robot.
# Solution : on a enregistré manuellement la page depuis le navigateur dans le dossier data, puis on la fait lire directement depuis l'ordinateur.
page_web <- read_html("projet_session/data/article_statcan_2018.html")
tableaux <- html_table(page_web)

## On garde le tableau 1 (Québec et Ontario, 1926-2016) et on le nettoie
historique <- tableaux[[1]] %>%
  rename(annee = X1, Quebec = X2, Ontario = X3) %>%
  mutate(annee = as.numeric(annee),
         Quebec = as.numeric(Quebec),
         Ontario = as.numeric(Ontario)) %>%
  drop_na()

## On met le tableau historique au même format que isf_provinces
historique <- historique %>%
  pivot_longer(cols = c(Quebec, Ontario),
               names_to = "province",
               values_to = "isf")

## On assemble les deux sources : l'article de 2018 avant 1991, cansim à partir de 1991
isf_complet <- bind_rows(
  historique %>% filter(annee < 1991),
  isf_provinces
) %>%
  arrange(province, annee)

## Et on sauvegarde le tableau final !
write_csv(isf_complet, "projet_session/data/isf_1926_2025.csv")
