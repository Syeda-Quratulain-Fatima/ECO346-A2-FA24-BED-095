source("code/02_q1_indices.R")      # gives me: cs, scores, countries, mine
library(patchwork)

# ================= Figure 2a: heatmap of Spearman correlations =================
X   <- cs %>% mutate(gdppc_ppp = log(gdppc_ppp)) %>% select(all_of(ind))
rho <- cor(X, method = "spearman")
round(rho, 2)

# mean absolute correlation of each indicator with the other seven
mac <- (colSums(abs(rho)) - 1) / (ncol(rho) - 1)
print(sort(round(mac, 2)))
least <- names(which.min(mac))
least

# order rows/columns so similar indicators sit together
ord <- hclust(as.dist(1 - rho), method = "average")$order
lev <- colnames(rho)[ord]

nice <- c(gdppc_ppp = "GDP per capita (log)", life_exp = "Life expectancy",
          u5mr = "Under-5 mortality", ter_gross = "Tertiary enrolment",
          internet = "Internet use", lfp_female = "Women's labour participation",
          fertility = "Fertility rate", urban = "Urban population share")

hm <- as.data.frame(rho) %>%
  rownames_to_column("row") %>%
  pivot_longer(-row, names_to = "col", values_to = "rho") %>%
  mutate(row = factor(row, levels = rev(lev)),
         col = factor(col, levels = lev))

p2a <- ggplot(hm, aes(col, row, fill = rho)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%.2f", rho),
                colour = abs(rho) > 0.6), size = 3.2) +
  scale_colour_manual(values = c("TRUE" = "white", "FALSE" = "black"), guide = "none") +
  scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC",
                       midpoint = 0, limits = c(-1, 1), name = "Spearman\ncorrelation") +
  scale_x_discrete(labels = nice, position = "top") +
  scale_y_discrete(labels = nice) +
  labs(title = paste0(nice[[least]], " is the only indicator that does not move with the rest"),
       x = NULL, y = NULL,
       caption = "Source: World Bank WDI, latest value 2019-2024, 137 countries. Rank (Spearman) correlations; GDP per capita in logs. Rows and columns ordered by hierarchical clustering.") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 40, hjust = 0),
        plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
        plot.caption = element_text(size = 8, hjust = 0),
        panel.grid = element_blank())

p2a
ggsave("figures/fig2a_heatmap.svg", p2a, width = 8, height = 6.5)

# ================= Figure 2b: profiles (parallel coordinates) =================
nice6 <- c(gdp = "GDP per capita\n(log)", life = "Life\nexpectancy",
           u5 = "Child survival\n(U5MR reversed)", ter = "Tertiary\nenrolment",
           net = "Internet\nuse", lfp = "Women's labour\nparticipation")

prof <- scores %>%
  filter(iso3 %in% mine) %>%
  left_join(countries %>% select(iso3, country), by = "iso3") %>%
  pivot_longer(all_of(names(nice6)), names_to = "indicator", values_to = "score") %>%
  mutate(indicator = factor(indicator, levels = names(nice6)))

p2b <- ggplot(prof, aes(indicator, score, group = country, colour = country)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  geom_text_repel(data = filter(prof, indicator == "lfp"), aes(label = country),
                  nudge_x = 0.3, direction = "y", hjust = 0,
                  segment.size = 0.2, show.legend = FALSE) +
  scale_x_discrete(labels = nice6, expand = expansion(add = c(0.4, 1.4))) +
  scale_y_continuous(limits = c(0, 1)) +
  scale_colour_brewer(palette = "Dark2") +
  labs(title = "The development indicators rank these countries in much the same order;\nwomen's labour participation breaks the pattern (Tanzania highest, Algeria lowest)",
       x = NULL, y = "Goalpost score (0 = worst, 1 = best)",
       caption = "Source: World Bank WDI, latest value 2019-2024. Scores use the fixed goalposts of Question 1.") +
  theme_minimal() +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
        plot.caption = element_text(size = 8, hjust = 0),
        panel.grid.minor = element_blank())

p2b
ggsave("figures/fig2b_profiles.svg", p2b, width = 9, height = 6)