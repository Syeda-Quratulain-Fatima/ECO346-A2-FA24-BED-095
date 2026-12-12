source("code/01_data.R")
library(ggrepel)

dat <- panel %>%
  left_join(countries %>% select(iso3, name = country), by = c("countrycode" = "iso3")) %>%
  transmute(iso3 = countrycode, name, year, gdppc, lgdp = log(gdppc))

sel <- dat %>% filter(iso3 %in% mine)

th <- theme_minimal() +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
        plot.caption = element_text(size = 8, hjust = 0),
        panel.grid.minor = element_blank())

# ================= Figure 4a: all 141 countries, mine highlighted =================
# world rank by income per head in 1950 and 2022 (1 = richest of 141)
rk <- dat %>%
  group_by(year) %>%
  mutate(rank = rank(-gdppc, ties.method = "min")) %>%
  ungroup() %>%
  filter(iso3 %in% mine, year %in% c(1950, 2022)) %>%
  select(name, year, rank) %>%
  pivot_wider(names_from = year, values_from = rank, names_prefix = "r") %>%
  mutate(climb = r1950 - r2022)       # positive = moved up the world ranking
print(rk)
fall <- rk %>% slice_min(climb, n = 1)
rise <- rk %>% slice_max(climb, n = 1)

p4a <- ggplot() +
  geom_line(data = dat, aes(year, gdppc, group = iso3), colour = "grey80", linewidth = 0.25) +
  geom_line(data = sel, aes(year, gdppc, colour = name), linewidth = 1) +
  geom_text_repel(data = filter(sel, year == 2022),
                  aes(year, gdppc, label = name, colour = name),
                  nudge_x = 3, direction = "y", hjust = 0,
                  segment.size = 0.2, show.legend = FALSE) +
  scale_y_log10(labels = scales::comma) +
  scale_x_continuous(limits = c(1950, 2038), breaks = seq(1950, 2020, 10)) +
  scale_colour_brewer(palette = "Dark2") +
  labs(title = paste0("Since 1950 ", fall$name, " fell from rank ", fall$r1950, " to ", fall$r2022,
                      " of 141 countries by income per head,\nwhile ", rise$name, " rose from ",
                      rise$r1950, " to ", rise$r2022),
       x = NULL, y = "GDP per capita (log scale)",
       caption = "Source: Maddison Project Database 2023, 141 countries, 1950-2022. Grey: all countries; colour: my six.") +
  th
p4a
ggsave("figures/fig4a_all_trajectories.svg", p4a, width = 10, height = 6)

# ================= Figure 4b: event time around the doubling year =================
dbl <- sel %>%
  group_by(iso3, name) %>%
  summarise(base = gdppc[year == 1950],
            dyear = min(year[gdppc >= 2 * base]), .groups = "drop")
print(dbl)

ev <- sel %>%
  left_join(dbl %>% select(iso3, dyear), by = "iso3") %>%
  mutate(t = year - dyear) %>%
  filter(t >= -10, t <= 25) %>%
  group_by(iso3) %>%
  mutate(index = 100 * gdppc / gdppc[t == 0]) %>%
  ungroup()

at15 <- ev %>% filter(t == 15)
hi <- at15 %>% slice_max(index, n = 1)
lo <- at15 %>% slice_min(index, n = 1)
print(at15 %>% select(name, index))

p4b <- ggplot(ev, aes(t, index, colour = name)) +
  geom_hline(yintercept = 100, colour = "grey60", linetype = "dashed") +
  geom_vline(xintercept = 0, colour = "grey60", linetype = "dashed") +
  geom_line(linewidth = 1) +
  geom_text_repel(data = ev %>% group_by(name) %>% slice_max(t, n = 1),
                  aes(label = name), nudge_x = 1.5, direction = "y", hjust = 0,
                  segment.size = 0.2, show.legend = FALSE) +
  scale_x_continuous(limits = c(-10, 33), breaks = seq(-10, 25, 5)) +
  scale_colour_brewer(palette = "Dark2") +
  labs(title = str_wrap(
    paste0("Fifteen years after doubling, income per head was up ", round(hi$index - 100),
           "% in ", hi$name, " but only ", round(lo$index - 100), "% in ", lo$name),
    width = 70),
    x = "Years from doubling year (t = 0: first year GDP per capita reached twice its 1950 value)",
    y = "GDP per capita index (t = 0 equals 100)",
    caption = "Source: Maddison Project Database 2023. Each line ends at t = +25 or in 2022, whichever comes first.") +
  th
p4b
ggsave("figures/fig4b_event_time.svg", p4b, width = 9, height = 6)

# ================= Figure 4c: sigma convergence =================
sig <- bind_rows(
  dat %>% filter(iso3 %in% mine) %>% group_by(year) %>%
    summarise(sd = sd(lgdp), .groups = "drop") %>% mutate(group = "My six countries"),
  dat %>% group_by(year) %>%
    summarise(sd = sd(lgdp), .groups = "drop") %>% mutate(group = "All 141 countries"))

sig %>% filter(year %in% c(1950, 2022)) %>% mutate(sd = round(sd, 2)) %>% print()

s6 <- sig %>% filter(group == "My six countries")
sw <- sig %>% filter(group == "All 141 countries")
sd6_50 <- s6$sd[s6$year == 1950]; sd6_22 <- s6$sd[s6$year == 2022]
sdw_50 <- sw$sd[sw$year == 1950]; sdw_22 <- sw$sd[sw$year == 2022]

p4c <- ggplot(sig, aes(year, sd, colour = group)) +
  geom_line(linewidth = 1) +
  geom_text(data = sig %>% filter(year == 2022), aes(label = group),
            hjust = 0, nudge_x = 1, show.legend = FALSE) +
  scale_x_continuous(limits = c(1950, 2045), breaks = seq(1950, 2020, 10)) +
  scale_colour_manual(values = c("My six countries" = "firebrick", "All 141 countries" = "grey40")) +
  expand_limits(y = 0) +
  labs(title = str_wrap(
    paste0("My six countries ended less spread out than in 1950 (SD ",
           sprintf("%.2f", sd6_50), " to ", sprintf("%.2f", sd6_22),
           ") while the world became more spread out (",
           sprintf("%.2f", sdw_50), " to ", sprintf("%.2f", sdw_22), ")"),
    width = 80),
    x = NULL, y = "Standard deviation of log GDP per capita",
    caption = "Source: Maddison Project Database 2023. Sample standard deviation (R's sd, n - 1) across countries in each year.") +
  th
p4c
ggsave("figures/fig4c_sigma_convergence.svg", p4c, width = 9, height = 5.5)