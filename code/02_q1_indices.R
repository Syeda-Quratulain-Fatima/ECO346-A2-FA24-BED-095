source("code/01_data.R")
library(ggrepel)

# ---- 1. goalpost scores (0 to 1, cut at 0 and 1) ----
score <- function(x, lo, hi) pmin(pmax((x - lo) / (hi - lo), 0), 1)

scores <- cs %>%
  transmute(iso3,
            gdp  = score(log(gdppc_ppp), log(100), log(75000)),
            life = score(life_exp, 20, 85),
            u5   = score(u5mr, 200, 0),        # reversed: lower is better
            ter  = score(ter_gross, 0, 100),
            net  = score(internet, 0, 100),
            lfp  = score(lfp_female, 0, 100))

# ---- 2. three indices ----
idx <- scores %>%
  mutate(I1 = (gdp + life + u5 + ter + net) / 5,
         I2 = (gdp * life * u5 * ter * net)^(1/5),
         I3 = (gdp + life + u5 + ter + net + lfp) / 6)

# ---- 3. ranks (1 = highest) ----
ranks <- idx %>%
  mutate(r_I1 = rank(-I1, ties.method = "min"),
         r_I2 = rank(-I2, ties.method = "min"),
         r_I3 = rank(-I3, ties.method = "min"))

nrow(ranks)    # must be 137

ranks %>%
  filter(iso3 %in% mine) %>%
  arrange(match(iso3, mine)) %>%
  select(iso3, r_I1, r_I2, r_I3) %>%
  print()

# ---- 4. average rank change for my six countries ----
shift <- ranks %>%
  filter(iso3 %in% mine) %>%
  summarise(f = mean(abs(r_I2 - r_I1)),    # formula change
            i = mean(abs(r_I3 - r_I1)))    # indicator change
print(shift)

# ---- 5. Figure 1: slopegraph of the six countries ----
fig1 <- ranks %>%
  filter(iso3 %in% mine) %>%
  left_join(countries %>% select(iso3, country), by = "iso3") %>%
  select(country, r_I1, r_I2, r_I3) %>%
  pivot_longer(starts_with("r_"), names_to = "index", values_to = "rank") %>%
  mutate(index = factor(str_remove(index, "r_"), levels = c("I1", "I2", "I3")),
         label = paste0(country, " (", rank, ")"))

p1 <- ggplot(fig1, aes(index, rank, group = country, colour = country)) +
  geom_line(linewidth = 1) +
  geom_point(size = 3) +
  geom_text_repel(data = filter(fig1, index == "I1"), aes(label = label),
                  nudge_x = -0.3, direction = "y", hjust = 1,
                  segment.size = 0.2, show.legend = FALSE) +
  geom_text_repel(data = filter(fig1, index == "I3"), aes(label = label),
                  nudge_x = 0.3, direction = "y", hjust = 0,
                  segment.size = 0.2, show.legend = FALSE) +
  scale_y_reverse(breaks = c(1, 25, 50, 75, 100, 125, 137)) +
  scale_x_discrete(expand = expansion(add = 1.4),
                   labels = c("I1\nmean of 5", "I2\ngeometric mean of 5", "I3\nmean of 6")) +
  scale_colour_brewer(palette = "Dark2") +
  labs(title = paste0("Changing the indicators moves these countries' ranks about ",
                      round(shift$i / shift$f), " times more than changing the formula\n",
                      "(average shift: ", round(shift$i, 1), " vs ", round(shift$f, 1), " places)"),
       x = NULL,
       y = "World rank (1 = highest, out of 137)",
       caption = "Source: World Bank WDI, latest value 2019-2024. Rank 1 = highest. Fixed goalposts; GDP per capita in logs; under-5 mortality reversed.") +
  theme_minimal() +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
        plot.caption = element_text(size = 8, hjust = 0),
        panel.grid.minor = element_blank())

p1
ggsave("figures/fig1_slopegraph.svg", p1, width = 9, height = 6)