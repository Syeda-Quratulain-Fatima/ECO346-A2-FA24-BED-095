# ECO346 Assignment 2: Income, indices and trajectories

**Name:** Syeda Quratulain Fatima | **Reg. No.:** FA24-BED-095 | **Section:** A

**Countries:** Canada (focus), Tanzania, Algeria, Argentina, Kenya, Pakistan (benchmark)

**Language:** R. Data are read directly from the course repository (no local copies).

## How to run
Run the scripts in `code/` in order, from the repository folder (internet needed):
`01_data.R`, `02_q1_indices.R`, `03_q2_correlation_profiles.R`, `04_q3_four_views.R`, `05_q4_trajectories.R`.
Each script saves its figures as SVG in `figures/`. The cross-section has 137 countries and the panel has 141.

## Question 1: Ranking the world three ways
![Figure 1](figures/fig1_slopegraph.svg)

World ranks (out of 137, 1 = highest):

| Country | I1 | I2 | I3 |
|---|---|---|---|
| **Canada (focus)** | **23** | **24** | **19** |
| Tanzania | 127 | 131 | 118 |
| Algeria | 82 | 79 | 94 |
| Argentina | 26 | 26 | 25 |
| Kenya | 123 | 124 | 120 |
| Pakistan | 116 | 117 | 128 |

Changing the indicators affected my countries' rankings more than changing the formula. On average, ranks changed by 1.7 positions from I1 to I2, but by 6.8 positions from I1 to I3. The five indicators in I1 and I2 are strongly related to each other (absolute correlation of 0.72 to 0.88). This means that countries performing well in one indicator usually perform well in the others too. The geometric mean gives more importance to weak scores, but since there are not many weak scores, the rankings do not change much. However, women's labour participation is not strongly related to the other indicators (average correlation of 0.04), so adding it changes the rankings more. A reader should not conclude that rankings show the real gaps between countries: they also depend on the indicators chosen.

## Question 2: How the indicators move together
![Figure 2a](figures/fig2a_heatmap.svg)

![Figure 2b](figures/fig2b_profiles.svg)

Least correlated indicator: **lfp_female** (women's labour force participation).

(i) Women's labour participation is the least related indicator to the others. Its average absolute correlation with the other seven indicators is only 0.04, while the others range from 0.56 to 0.70. So an index that includes it measures something different from the rest and can change the rankings, as happened in Question 1.

(ii) Algeria departs from the pattern: it scores 0.76 to 0.89 on income, health and internet use, but only 0.14 on women's labour participation, the lowest of my six countries. Tanzania shows the opposite.

(iii) I chose parallel coordinates because it lets me compare all six countries on the same indicators. It is harder to follow one country where lines cross, and the order of the indicators changes how the chart looks.

## Question 3: One country, four views (Canada)
![Figure 3](figures/fig3_four_views.svg)

Base year: **1950**. Average annual growth of GDP per capita, 1950-2022: **1.90%**.

(i) The log scale in panel (b) shows growth more clearly because equal distances represent equal percentage changes. On the linear scale in panel (a), the line keeps rising, so it is hard to see that growth slowed: average growth was 3.2% per year in the 1960s but only 1.2% in the 2010s.

(ii) I chose 1950, the first year of my data, as the base year. The index shows how much the economy has grown since then and reaches about 390 at the end. Another base year, especially a recession year, would change the starting point and could make growth look different.

(iii) The centred moving average has no values for 2021 and 2022 because it needs two years on each side, and it smooths the 2020 fall. The HP trend continues to 2022, but at the end of the data it has no future observations, so it follows recent changes more closely.

## Question 4: My countries among the world's trajectories
![Figure 4a](figures/fig4a_all_trajectories.svg)

![Figure 4b](figures/fig4b_event_time.svg)

![Figure 4c](figures/fig4c_sigma_convergence.svg)

Doubling year of the focus country (Canada): **1976**. Other doubling years: Algeria 1977, Pakistan 1983, Tanzania 2003, Kenya 2005, Argentina 2006.

Standard deviation of log GDP per capita (sample SD, R's `sd()`, dividing by n - 1):

| Group | 1950 | 2022 |
|---|---|---|
| My six countries | 1.18 | 1.06 |
| All 141 countries | 0.94 | 1.27 |

Note: the population SD (dividing by n) would be 1.08 and 0.97 for my six countries.

(i) My six countries show only a small amount of convergence. The standard deviation of log GDP per capita fell from 1.18 in 1950 to 1.06 in 2022, but not steadily: it rose to around 1.3 in the 1990s and mostly fell after 2000. In comparison, the world diverged, as its standard deviation increased from 0.94 to 1.27.

(ii) Figure 4b compares countries from the same starting point, when their income doubles. After 15 years, Tanzania's income per person increased by 103%, while Argentina's increased by only 6%. Figure 4a does not show this difference as clearly because countries reached the same milestone in different years and started from different income levels.

(iii) My analysis includes only six countries, so they cannot represent the whole world. Countries like Argentina and Pakistan can strongly affect the results, so I cannot make a general conclusion about worldwide convergence.
