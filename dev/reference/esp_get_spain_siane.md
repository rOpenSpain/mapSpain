# Boundaries of Spain from SIANE

Returns the boundaries of Spain as a single
[`sf`](https://r-spatial.github.io/sf/reference/sf.html) `POLYGON`.

## Usage

``` r
esp_get_spain_siane(moveCAN = TRUE, ...)
```

## Source

CartoBase ANE (Atlas Nacional de España) provided by Instituto
Geográfico Nacional (IGN), <https://www.ign.es/web/ign/portal>. Data are
available from 2005 to the present.

Copyright:
<https://centrodedescargas.cnig.es/CentroDescargas/cartobase-ane>

Always acknowledge authorship using the following statements:

1.  When the original digital product is not modified or altered, use
    one of the following statements:

    - CartoBase ANE 2006-2026 CC-BY 4.0 ign.es.

    - CartoBase ANE 2006-2026 CC-BY 4.0 Instituto Geográfico Nacional.

2.  When a new product is generated:

    - Obra derivada de CartoBase ANE 2006-2026 CC-BY 4.0 ign.es.

Data distributed through the `sianedata` data branch, see
<https://github.com/rOpenSpain/mapSpain/tree/sianedata>.

## Arguments

- moveCAN:

  Use `TRUE` to move the Canary Islands closer to mainland Spain or
  `FALSE` to keep their original coordinates. To adjust the default
  displacement, supply `c(lon, lat)` in degrees. For example, `c(13, 0)`
  moves the islands farther east. See
  [`esp_move_can()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_move_can.md).

- ...:

  Arguments passed on to
  [`esp_get_ccaa_siane`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_ccaa_siane.md)

  `year`

  :   Reference date for selecting boundaries. Supply a `Date`, a string
      in `YYYY-MM-DD` format or a four-digit year to select December 31
      of that year. Use
      [`Sys.Date()`](https://rdrr.io/r/base/Sys.time.html) (the default)
      for today's boundaries. Historical data start in 2005.

  `resolution`

  :   Character string or number. Resolution of the geospatial data. One
      of:

      - `"10"`: 1:10 million.

      - `"6.5"`: 1:6.5 million.

      - `"3"`: 1:3 million.

  `epsg`

  :   Character string or number. Projection of the map: 4-digit [EPSG
      code](https://epsg.io/). One of:

      - `"4258"`: [ETRS89](https://epsg.io/4258).

      - `"4326"`: [WGS84](https://epsg.io/4326).

      - `"3035"`: [ETRS89 / ETRS-LAEA](https://epsg.io/3035).

      - `"3857"`: [Pseudo-Mercator](https://epsg.io/3857).

  `cache`

  :   Logical. Whether to cache downloaded files. Defaults to `TRUE`.
      See **Caching**.

  `update_cache`

  :   Logical. If `TRUE`, refreshes the cached file and forces a new
      download. Defaults to `FALSE`.

  `cache_dir`

  :   Character string. A path to a cache directory. See **Caching**.

  `verbose`

  :   A logical value indicating whether to display informational
      messages.

## Value

An [`sf`](https://r-spatial.github.io/sf/reference/sf.html) object.

## Caching

Functions that download data store files in `cache_dir`. When
`cache_dir` is `NULL`, they use the active package cache, which defaults
to a temporary directory. Set `update_cache = TRUE` to replace an
existing cached file. See **Caching strategies** in
[`esp_set_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)
to configure a persistent cache.

## See also

[`esp_get_spain()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_spain.md).

CartoBase ANE boundaries and utilities:
[`esp_get_capimun()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_capimun.md),
[`esp_get_ccaa_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_ccaa_siane.md),
[`esp_get_countries_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_countries_siane.md),
[`esp_get_munic_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_munic_siane.md),
[`esp_get_prov_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_prov_siane.md),
[`esp_siane_bulk_download()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_siane_bulk_download.md)

## Examples

``` r
# \donttest{
original_can <- esp_get_spain_siane(moveCAN = FALSE)

# One row only.
original_can
#> Simple feature collection with 1 feature and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -18.16066 ymin: 27.638 xmax: 4.327771 ymax: 43.78994
#> Geodetic CRS:  ETRS89
#> # A tibble: 1 × 10
#>   NUTS_ID LEVL_CODE CNTR_CODE NAME_LATN NUTS_NAME MOUNT_TYPE URBN_TYPE
#> * <chr>       <int> <chr>     <chr>     <chr>          <int>     <int>
#> 1 ES              0 ES        España    España            NA        NA
#> # ℹ 3 more variables: COAST_TYPE <int>, geo <chr>, geometry <MULTIPOLYGON [°]>

library(ggplot2)

ggplot(original_can) +
  geom_sf(fill = "grey70")


# Less resolution.
moved_can <- esp_get_spain_siane(moveCAN = TRUE, resolution = 10)

ggplot(moved_can) +
  geom_sf(fill = "grey70")

# }
```
