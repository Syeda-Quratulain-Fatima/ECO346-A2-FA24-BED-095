source("code/01_data.R")
library(patchwork)

focus     <- "CAN"
base_year <- 1950          # YOUR CHOICE (1950 = first year of the data)

# HP filter: trend solves (I + lambda * D'D) trend = y, with D the second-difference matrix
hp_trend <- function(y, lambda = 100) {
  n <- length(y)
  D <- diff(diag(n), differences = 2)
  as.numeric(solve(diag(n) + lambda * crossprod(D), y))
}

y <- panel %>%
  filter(countrycode == focus) %>%
  arrange(year) %>%
  transmute(year, gdppc, lgdp = log(gdppc)) %>%
  mutate(index = 100 * gdppc / gdppc[year == base_year],
         ma5   = as.numeric(stats::filter(lgdp, rep(1/5, 5), sides = 2)),
         hp    = hp_trend(lgdp, 100))

nrow(y)    # must be 73

# optional cross-check against the mFilter package (difference should be about 0)
max(abs(y$hp - as.numeric(mFilter::hpfilter(y$lgdp, freq = 100, type = "lambda")$trend)))

# ---- numbers to report ----
growth <- 100 * (log(y$gdppc[y$year == 2022]) - log(y$gdppc[y$year == 1950])) / 72
cat("Base year:", base_year, "| Average annual growth 1950-2022:", sprintf("%.2f", growth), "\n")

# average annual growth by decade, complete decades only (1950s to 2010s)
dec <- y %>%
  mutate(g = 100 * (lgdp - dplyr::lag(lgdp)), decade = 10 * floor(year / 10)) %>%
  filter(!is.na(g), decade <= 2010) %>%
  group_by(decade) %>%
  summarise(g = mean(g), .groups = "drop")
print(as.data.frame(dec), digits = 3)
hi <- dec %>% slice_max(g, n = 1)
lo <- dec %>% slice_min(g, n = 1)

# last years with four decimals (needed for the written answer)
y %>% filter(year >= 2015) %>%
  select(year, lgdp, ma5, hp) %>%
  as.data.frame() %>%
  print(digits = 5)

focus_name <- countries %>% filter(iso3 == focus) %>% pull(country)

# ---- four panels ----
th <- theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 10),
        panel.grid.minor = element_blank())

pa <- ggplot(y, aes(year, gdppc)) +
  geom_line(colour = "firebrick", linewidth = 0.9) +
  scale_y_continuous(labels = scales::comma) +
  expand_limits(y = 0) +
  labs(title = "(a) Level, linear axis", x = NULL, y = "GDP per capita") + th

pb <- ggplot(y, aes(year, gdppc)) +
  geom_line(colour = "firebrick", linewidth = 0.9) +
  scale_y_log10(limits = c(10000, 50000), breaks = c(10000, 20000, 40000),
                labels = scales::comma) +
  labs(title = "(b) Level, log axis", x = NULL,
       y = "GDP per capita (log scale: each step doubles)") + th

pc <- ggplot(y, aes(year, index)) +
  geom_hline(yintercept = 100, linetype = "dashed", colour = "grey50") +
  geom_line(colour = "firebrick", linewidth = 0.9) +
  labs(title = paste0("(c) Index, ", base_year, " = 100"), x = NULL,
       y = paste0("Index (", base_year, " = 100)")) + th

long_d <- y %>%
  select(year, "Log GDP per capita" = lgdp, "5-year moving average" = ma5,
         "HP trend (lambda = 100)" = hp) %>%
  pivot_longer(-year, names_to = "series", values_to = "value")

pd <- ggplot(long_d, aes(year, value, colour = series)) +
  geom_line(linewidth = 0.8, na.rm = TRUE) +
  scale_colour_manual(values = c("Log GDP per capita" = "grey60",
                                 "5-year moving average" = "#2166AC",
                                 "HP trend (lambda = 100)" = "firebrick"), name = NULL) +
  labs(title = "(d) Log GDP per capita, moving average and HP trend", x = NULL, y = "Log GDP per capita") +
  th + theme(legend.position = "bottom")

fig3 <- (pa + pb) / (pc + pd) +
  plot_annotation(
    title = paste0(focus_name, "'s GDP per capita grew about ", sprintf("%.1f", growth),
                   "% a year over 72 years, but growth slowed from ", sprintf("%.1f", hi$g),
                   "% in the ", hi$decade, "s to ", sprintf("%.1f", lo$g), "% in the ", lo$decade, "s"),
    caption = "Source: Maddison Project Database 2023, 1950-2022. Moving average is centred (5 years); HP filter with lambda = 100.",
    theme = theme(plot.title = element_text(face = "bold", size = 11, hjust = 0.5),
                  plot.caption = element_text(size = 8, hjust = 0)))

fig3
ggsave("figures/fig3_four_views.svg", fig3, width = 11, height = 8)