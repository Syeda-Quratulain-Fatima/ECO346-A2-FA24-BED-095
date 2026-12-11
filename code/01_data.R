library(tidyverse)

base <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/"
wdi       <- read_csv(paste0(base, "wdi_multi.csv"))
countries <- read_csv(paste0(base, "countries.csv"))
mpd       <- read_csv(paste0(base, "mpd2023.csv"))

mine <- c("CAN", "TZA", "DZA", "ARG", "KEN", "PAK")   # focus country first

ind <- c("gdppc_ppp", "life_exp", "u5mr", "ter_gross",
         "internet", "lfp_female", "fertility", "urban")

# ---- cross-section: latest value in 2019-2024 for each indicator ----
cs <- wdi %>%
  filter(year >= 2019, year <= 2024) %>%
  select(iso3, year, all_of(ind)) %>%
  pivot_longer(all_of(ind), names_to = "indicator", values_to = "value") %>%
  filter(!is.na(value)) %>%
  group_by(iso3, indicator) %>%
  slice_max(year, n = 1) %>%
  ungroup() %>%
  select(-year) %>%
  pivot_wider(names_from = indicator, values_from = value) %>%
  drop_na()

# ---- panel: countries with GDP per capita in all 73 years, 1950-2022 ----
panel <- mpd %>%
  filter(year >= 1950, year <= 2022, !is.na(gdppc)) %>%
  group_by(countrycode) %>%
  filter(n_distinct(year) == 73) %>%
  ungroup() %>%
  filter(!countrycode %in% c("RUS", "SUN", "CSK", "YUG"))

nrow(cs)                       # must be 137
n_distinct(panel$countrycode)  # must be 141