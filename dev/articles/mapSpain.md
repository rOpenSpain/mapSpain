# Get started

## Introduction

> **Tip**
>
> For more examples and vignettes, see the full site at
> <https://ropenspain.github.io/mapSpain/>.

[**mapSpain**](https://ropenspain.github.io/mapSpain/) provides
administrative boundaries and static map tiles for Spain.

**mapSpain** provides `sf` objects for Autonomous Communities and
Cities, provinces, municipalities and NUTS regions in Spain. It also
provides grid maps and complementary geometries, such as inset boxes and
outlines for the Canary Islands.

**mapSpain** provides access to static map tiles from Spanish public
administrations. Tiles can be represented on static maps with
[`mapSpain::esp_get_tiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
or on an interactive [**leaflet**](https://rstudio.github.io/leaflet/)
map with
[`mapSpain::addProviderEspTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/addProviderEspTiles.md).

**mapSpain** also includes a dictionary that translates Spanish
subdivision names into English, Spanish, Catalan, Basque and Galician.
It converts names and codes across NUTS, ISO 3166-2 (`iso2`) and INE
coding systems.

## Caching

**mapSpain** provides data and tile caching. Set a cache directory with:

``` r

esp_set_cache_dir("./path/to/location")
```

**mapSpain** relies on [**giscoR**](https://ropengov.github.io/giscoR/)
for downloading some files, and both packages can share cache settings.
Using the same cache directory for both packages speeds up data loading
in your session.

## Basic example

These examples show key **mapSpain** workflows:

``` r

library(mapSpain)
library(ggplot2)

country <- esp_get_spain()
lines <- esp_get_can_box()

ggplot(country) +
  geom_sf(fill = "cornsilk", color = "#887e6a") +
  labs(title = "Map of Spain") +
  theme(
    panel.background = element_rect(fill = "#fffff3"),
    panel.border = element_rect(
      colour = "#887e6a",
      fill = NA,
    ),
    text = element_text(
      family = "serif",
      face = "bold"
    )
  )
```

![Administrative map outlining mainland Spain, the Balearic Islands and
the Canary Islands, with the islands positioned near the mainland for
display. ](./basic-1.png)

Example: map of Spain

``` r

# Plot provinces.

andalucia <- esp_get_prov_siane("Andalucia")

ggplot(andalucia) +
  geom_sf(fill = "darkgreen", color = "white") +
  theme_bw()
```

![Map of Andalusia divided into its eight provinces, with white lines
marking the provincial boundaries. ](./basic2-1.png)

Example: provinces of Andalusia

``` r

# Plot municipalities.

euskadi_ccaa <- esp_get_ccaa_siane("Euskadi")
euskadi <- esp_get_munic_siane(region = "Euskadi")

# Use the dictionary.

euskadi$name_eu <- esp_dict_translate(euskadi$ine.prov.name, lang = "eu")

ggplot(euskadi_ccaa) +
  geom_sf(fill = "grey50") +
  geom_sf(data = euskadi, aes(fill = name_eu)) +
  scale_fill_manual(values = c("red2", "darkgreen", "ivory2")) +
  labs(
    fill = "",
    title = "Euskal Autonomia Erkidegoko",
    subtitle = "Probintziak"
  ) +
  theme_void() +
  theme(
    plot.title = element_text(face = "bold"),
    plot.subtitle = element_text(face = "italic")
  )
```

![Map of Basque Country municipalities. Municipal areas are grouped by
province and filled by their Basque province names. ](./basic3-1.png)

Example: municipalities of the Basque Country

## Choropleth and label maps

Analyze the distribution of women in each Autonomous Community or City
with **ggplot2**:

``` r

library(dplyr)

census <- mapSpain::pobmun25 |>
  select(-name)

# Extract Autonomous Community or City codes from the base dataset.
codelist <- mapSpain::esp_codelist |>
  select(cpro, codauto) |>
  distinct()

census_ccaa <- census |>
  left_join(codelist) |>
  # Summarize by Autonomous Community or City.
  group_by(codauto) |>
  summarise(pob25 = sum(pob25), men = sum(men), women = sum(women)) |>
  mutate(
    porc_women = women / pob25,
    porc_women_lab = paste0(round(100 * porc_women, 2), "%")
  )

# Merge into spatial data.
ccaa_sf <- esp_get_ccaa() |>
  left_join(census_ccaa)

can <- esp_get_can_box()

# Plot with ggplot.
library(ggplot2)

ggplot(ccaa_sf) +
  geom_sf(aes(fill = porc_women), color = "grey70", linewidth = 0.3) +
  geom_sf(data = can, color = "grey70") +
  geom_sf_label(
    aes(label = porc_women_lab),
    fill = "white",
    alpha = 0.5,
    size = 3,
    linewidth = 0
  ) +
  scale_fill_gradientn(
    colors = hcl.colors(10, "Blues", rev = TRUE),
    n.breaks = 10,
    labels = scales::label_percent(),
    guide = guide_legend(title = "% women", position = "inside")
  ) +
  theme_void() +
  theme(legend.position.inside = c(0.1, 0.6)) +
  labs(
    caption = paste(
      "Population: INE. Boundaries: GISCO, Eurostat.",
      giscoR::gisco_attributions("en"),
      sep = "\n"
    )
  )
```

![Choropleth map of Spanish autonomous communities and cities. Shading
and labels show the percentage of women in each region in 2025, with the
Canary Islands shown in an inset. ](./choro-1.png)

Percentage of women by Autonomous Communities and Cities (2025)

## Thematic maps

This example shows how **mapSpain** can be used to create thematic maps.
For plotting, we use the [**ggplot2**](https://ggplot2.tidyverse.org/)
package, though any package that works with `sf` objects, such as
**tmap**, **mapsf** or **leaflet**, could also be used.

``` r

# Calculate population density in Spain.
library(sf)

pop <- mapSpain::pobmun25 |>
  select(-name)

munic <- esp_get_munic_siane(rawcols = TRUE) |>
  # Use the area field available in the SIANE data.
  mutate(area_km2 = st_area_sh * 10000)

munic_pop <- munic |>
  left_join(pop) |>
  mutate(dens = pob25 / area_km2)

br <- c(-Inf, 10, 25, 100, 200, 500, 1000, 5000, 10000, Inf)

munic_pop$cuts <- cut(munic_pop$dens, br)

ggplot(munic_pop) +
  geom_sf(aes(fill = cuts), color = NA, linewidth = 0) +
  scale_fill_manual(
    values = c("grey5", hcl.colors(length(br) - 2, "Spectral")),
    labels = prettyNum(c(0, br[-1]), big.mark = ","),
    guide = guide_legend(
      title = "People per km2",
      direction = "horizontal",
      nrow = 1
    )
  ) +
  labs(title = "Population density in Spain (2025)") +
  theme_void() +
  theme(
    plot.title = element_text(hjust = 0.5),
    plot.background = element_rect(fill = "black"),
    text = element_text(colour = "white"),
    legend.position = "bottom",
    legend.title.position = "top",
    legend.text.position = "bottom",
    legend.key.width = unit(30, "pt")
  ) +
  labs(
    caption = paste(
      "Population: INE.",
      "Obra derivada de CartoBase ANE 2006-2026 CC-BY 4.0 ign.es",
      sep = "\n"
    )
  )
```

![Choropleth map of Spanish municipalities. Color groups population
density in 2025 into ranges from fewer than 10 to more than 10,000
people per square kilometer. ](./thematic-1.png)

Population density in Spain (2025)

## mapSpain and giscoR

If you need to plot Spain alongside other countries, use the
[**giscoR**](https://ropengov.github.io/giscoR/) package, which is
installed as a dependency of **mapSpain**. Here is a basic example:

``` r

library(giscoR)

# Use the same resolution for aligned boundaries.
res <- 3

all_countries <- gisco_get_countries(resolution = res) |>
  st_transform(3035)

eu_countries <- gisco_get_countries(
  resolution = res,
  region = "EU"
) |>
  st_transform(3035)

ccaa <- esp_get_ccaa(
  moveCAN = FALSE,
  resolution = res
) |>
  st_transform(3035)

# Plot.
ggplot(all_countries) +
  geom_sf(fill = "#DFDFDF", color = "#656565") +
  geom_sf(data = eu_countries, fill = "#FDFBEA", color = "#656565") +
  geom_sf(data = ccaa, fill = "#C12838", color = "grey80", linewidth = 0.1) +
  # Center on Europe: EPSG 3035.
  coord_sf(
    xlim = c(2377294, 7453440),
    ylim = c(1313597, 5628510)
  ) +
  theme(
    panel.background = element_blank(),
    panel.grid = element_line(
      colour = "#DFDFDF",
      linetype = "dotted"
    )
  ) +
  labs(caption = giscoR::gisco_attributions("es"))
```

![Locator map of Europe with Spain highlighted and its autonomous
community boundaries visible. Other European Union countries and
neighboring countries provide context. ](./giscoR-1.png)

mapSpain and giscoR example

## Working with static map tiles

**mapSpain** provides an interface for working with static map tiles. It
can download tiles as `.png` or `.jpeg`, depending on the tile service,
for use alongside your `sf` objects.

**mapSpain** also includes a plugin for
[**leaflet**](https://rstudio.github.io/leaflet/) maps, which lets you
add Spanish public administration basemaps to interactive maps.

The services are implemented with the
[**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/)
**Leaflet** plugin. Its provider catalog lists all available services.

> **Note**
>
> When working with static map tiles, set `moveCAN = FALSE` in
> `esp_get_*()` functions. See
> [`esp_move_can()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_move_can.md)
> for details.
