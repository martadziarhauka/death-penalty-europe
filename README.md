# death-penalty-europe
TWD praca_domowa
# How many years has each European country lived without the death penalty?

![Map: years without the death penalty in Europe](plots/map.png)

Choropleth map of Europe showing how many years each country has lived without the death penalty, as of 31 December 2022. Made in R as a homework assignment for the *Data Visualization Techniques* course (Warsaw University of Technology).

## Question and hypothesis

**Is there a clear West–East divide in Europe in when countries abolished the death penalty?**

Hypothesis: Western and Northern European countries abolished the death penalty much earlier than Central and Eastern Europe and the Balkans; Belarus remains the only European country that still carries out executions.

## Key findings

- **Belarus is the only country in Europe that retains and carries out the death penalty.** Russia has not abolished it in law but has had a moratorium on executions since 1996.
- **The West–East divide is visible.** San Marino abolished the death penalty first (1865, 158 years), followed by Iceland (95 years), Germany (74), Austria (55) and the Nordic countries (44–51). Most former Eastern Bloc countries abolished it in the 1990s; the last among former Soviet states were Ukraine (2000), Moldova (2006) and Latvia (2012).
- **The hypothesis holds only partly.** Several Western countries — the UK (25 years), Belgium (27), Spain (28), Italy (29) — stopped executions long ago but kept the death penalty in law (e.g. for treason or military offences) until the 1990s. The map measures *complete legal abolition*, not the last execution.

## Data

- **Comparative Death Penalty Database (CDPD)**, version 1 (June 2024) — yearly death penalty status of all currently independent countries, 1800–2022.
  Anckar, C., Denk, T. (2024). Harvard Dataverse. https://doi.org/10.7910/DVN/LI3WYK — licence CC0 1.0
  Related publication: Anckar, C., Denk, T. (2024). *Introducing Comparative Death Penalty Database.* European Political Science. https://doi.org/10.1057/s41304-024-00491-8
- Country outlines: `map_data("world")` from the `maps` package.

The raw data file and the codebook are included in `data/`.

## Method

For each country where the death penalty was fully abolished in 2022, the number of years since the last year with any other status was computed. Breaks in the time series were taken into account. States that legally continue earlier states inherit their abolition year (Germany — 1949, Federal Republic of Germany; Serbia — 2002, Serbia and Montenegro). States formed by a breakup without a legal continuator (e.g. Czechia, Slovakia, Slovenia) are counted from independence, which may slightly understate their values. Kosovo and Vatican City are not in the CDPD and are shown as "no data".

## How to run

```r
install.packages(c("readxl", "dplyr", "ggplot2", "maps", "countrycode", "ggnewscale"))
```

Open `death-penalty-europe.Rproj` in RStudio and run `death_penalty.R`. The map is saved to `plots/map.png`.

## Repository structure

```
data/
  raw/CDPD version 1 June 2024.xlsx   # source data
  Codebok CDPD v1.docx                # codebook
plots/map.png                         # final map
death_penalty.R                       # code
opis_pd3.pdf                          # description (in Polish)
```

---
Author: Marta Dziarhauka
