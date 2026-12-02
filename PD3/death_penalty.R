# =============================================================================
# Ile lat państwa Europy żyją bez kary śmierci?
# stan na 31.12.2022
#
# Dane: Comparative Death Penalty Database (CDPD), wersja 1 (czerwiec 2024)
#       Anckar, C., Denk, T. (2024), Harvard Dataverse,
#       https://doi.org/10.7910/DVN/LI3WYK
# Kontury państw: map_data("world") z pakietu maps
# =============================================================================
library(readxl)
library(dplyr)
library(maps)
library(ggplot2)
library(countrycode)
library(ggnewscale)

# install.packages("readxl")
# install.packages("dplyr")
# install.packages("ggplot2")
# install.packages("maps")
# install.packages("countrycode")
# install.packages("ggnewscale")


dp <- read_excel("data/raw/CDPD version 1 June 2024.xlsx")

# Mapa świata: wyspy zapisane jako osobne regiony łączymy z ich państwami
map <- map_data("world") %>%
  mutate(region = case_when(
    region == "Canary Islands" ~ "Spain",
    region %in% c("Madeira Islands", "Azores") ~ "Portugal",
    region == "Faroe Islands" ~ "Denmark",
    region %in% c("Guernsey", "Jersey", "Isle of Man") ~ "UK",
    TRUE ~ region
  ),
    continent =  countrycode(region, "country.name", "continent"),
    continent = ifelse(region == "Kosovo", "Europe", continent)) 

map_europe <- map %>%
  filter(continent == "Europe") %>%
  mutate(region = toupper(region),
         region = case_when(
           region == "BOSNIA AND HERZEGOVINA" ~ "BOSNIA",
           region == "SLOVAKIA" ~ "SLOVAK REPUBLIC",
           region == "UK" ~ "UNITED KINGDOM",
           TRUE ~ region))

# Państwa, w których w 2022 r. kara śmierci była całkowicie zniesiona
abolished_2022 <- dp %>%
  filter(Year == 2022, Deathpenalty == 0) %>%
  pull(Country)

# Ostatni rok, w którym kara śmierci nie była całkowicie zniesiona.
# Jeśli szereg czasowy państwa ma przerwę (np. Serbia 1921-2005), a państwo
# pojawia się ponownie już bez kary śmierci, liczymy od roku jego
# ponownego pojawienia się.
last_year <- dp %>%
  filter(Country %in% abolished_2022, Deathpenalty != 0 | Break_time == 1) %>%
  mutate(cut_year = ifelse(Break_time == 1 & Deathpenalty == 0, Year - 1, Year)) %>%
  group_by(Country) %>%
  summarise(last_year_dp = max(cut_year))

# Pierwszy rok państwa w danych - dla państw, które nigdy nie miały statusu
# innego niż 0 (np. Słowenia), lata liczone są od uzyskania niepodległości
first_year <- dp %>%
  filter(Country %in% abolished_2022) %>%
  group_by(Country) %>%
  summarise(first_year = min(Year))

dp_summary <- first_year %>%
  left_join(last_year, by = "Country") %>%
  mutate(last_year_dp = ifelse(is.na(last_year_dp), first_year - 1, last_year_dp),
         years_without_dp = 2022 - last_year_dp) # countries wthout dp in 2022


status_2022 <- dp %>%
  filter(Year == 2022) %>%                     
  select(Country, status_2022 = Deathpenalty)  


dp_summary <- status_2022 %>%
  left_join(dp_summary, by = "Country")

# Korekty wynikające z ciągłości prawnej: CDPD rozpoczyna te szeregi od nowa
# po przerwie, ale oba państwa są kontynuatorami państw, które zniosły karę
# śmierci wcześniej
dp_summary <- dp_summary %>%
  mutate(years_without_dp = case_when(
    Country == "GERMANY" ~ 2022 - 1949 + 1,   # West Germany, 1949
    Country == "SERBIA"  ~ 2022 - 2002 + 1,   # Serbia and Montenegro, 2002
    TRUE ~ years_without_dp
  ))

map_dp <- map_europe %>%
  left_join(dp_summary, by = join_by(region == Country))

map_dp %>%
  distinct(region, status_2022, years_without_dp) %>%
  arrange(desc(years_without_dp))

map_dp <- map_dp %>%
  mutate(status_label = case_when(
    is.na(status_2022) ~ "Brak danych",
    status_2022 != 0 ~ "Kara śmierci nie została zniesiona",
    TRUE ~ NA_character_  
  ))



p <- ggplot(map_dp, aes(x = long, y = lat, group = group)) +
  
  geom_polygon(aes(fill = years_without_dp), color = "white", linewidth = 0.2) +
  scale_fill_fermenter(palette = "YlOrBr", direction = 1,
                       breaks = c(15, 20, 25, 30, 35, 45, 60, 100),
                       na.value = "grey85",
                       name = "Lata bez\nkary śmierci",
                       guide = guide_colorsteps()) +
  
  
  ggnewscale::new_scale_fill() +
  geom_polygon(data = filter(map_dp, !is.na(status_label)),
               aes(fill = status_label), color = "white", linewidth = 0.2) +
  scale_fill_manual(name = NULL,
                    values = c("Kara śmierci nie została zniesiona" = "grey45",
                               "Brak danych" = "grey85")) +
  
  annotate("point", x = 12.45, y = 43.94, shape = 21,
           fill = "white", color = "black", size = 1.8, stroke = 0.6) +
  annotate("segment", x = 8, y = 39.6, xend = 12.3, yend = 43.8,
           linewidth = 0.3) +
  annotate("label", x = 7, y = 38.6,
           label = "San Marino — najwcześniejsze\nzniesienie kary śmierci\nw Europie (1865 r., 158 lat)",
           size = 2.8, fill = "white", label.size = 0.2, lineheight = 0.9) +

  annotate("text", x = 28, y = 53.6, label = "Białoruś",
           color = "white", size = 3) +
  annotate("text", x = 40, y = 58, label = "Rosja\n(moratorium)",
           color = "white", size = 3) +
  annotate("segment", x = 29, y = 37, xend = 28, yend = 52.8,
           linewidth = 0.3) +
  annotate("label", x = 24, y = 37,
           label = "Białoruś — jedyny kraj\nw Europie, który wciąż\nwykonuje wyroki śmierci",
           size = 3, hjust = 0, fill = "white", label.size = 0.2) +
  coord_quickmap(xlim = c(-32, 45), ylim = c(27, 72)) +
  labs(title = "Ile lat państwa Europy żyją bez kary śmierci?",
       subtitle = "Stan na 31.12.2022",
       caption = "Źródło: Comparative Death Penalty Database (Anckar & Denk, 2024)") +
  theme_minimal() +
  theme(panel.grid = element_blank(),
        axis.text = element_blank(),
        axis.title = element_blank(),
        plot.title = element_text(size = 20))





dir.create("plots", showWarnings = FALSE) 
ggsave("plots/map.png", plot = p,
       width = 10, height = 8, dpi = 300, bg = "white")


map_dp %>%
  arrange(-years_without_dp )


#tmp <- dp %>% filter(Country %in% c("GERMANY","MOLDOVA", "BOSNIA" )) %>% select(Country, Year, Deathpenalty, Break_time)
#dp_summary$Country[grepl("BOSN|KINGDOM|SLOVAK|KOSOV|VATICAN|HOLY", dp_summary$Country)]
#setdiff(unique(map_europe$region), dp_summary$Country)



  