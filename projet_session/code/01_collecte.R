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
