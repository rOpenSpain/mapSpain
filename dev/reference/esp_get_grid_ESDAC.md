# National geographic grids from the European Soil Data Centre (ESDAC)

This function loads an
[`sf`](https://r-spatial.github.io/sf/reference/sf.html) `POLYGON` with
the geographic grids of Spain provided by the European Soil Data Centre
(ESDAC).

## Usage

``` r
esp_get_grid_ESDAC(
  resolution = c(10, 1),
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE
)
```

## Source

[EEA reference
grid](https://esdac.jrc.ec.europa.eu/content/european-reference-grids).

## Arguments

- resolution:

  Numeric. Resolution of the grid in kilometers. Can be `1` or `10`.

- update_cache:

  Logical. If `TRUE`, refreshes the cached file and forces a new
  download. Defaults to `FALSE`.

- cache_dir:

  Character string. A path to a cache directory. See **Caching**.

- verbose:

  A logical value indicating whether to display informational messages.

## Value

An [`sf`](https://r-spatial.github.io/sf/reference/sf.html) `POLYGON`
object.

## Caching

Functions that download data store files in `cache_dir`. When
`cache_dir` is `NULL`, they use the active package cache, which defaults
to a temporary directory. Set `update_cache = TRUE` to replace an
existing cached file. See **Caching strategies** in
[`esp_set_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)
to configure a persistent cache.

## References

- Panagos P., Van Liedekerke M., Jones A., Montanarella L., "European
  Soil Data Centre: Response to European policy support and public data
  requirements", (2012) *Land Use Policy*, 29 (2), pp. 329-338.
  [doi:10.1016/j.landusepol.2011.07.003](https://doi.org/10.1016/j.landusepol.2011.07.003)
  .

- European Soil Data Centre (ESDAC), esdac.jrc.ec.europa.eu, European
  Commission, Joint Research Centre.

## See also

Geographic grid data:
[`esp_get_grid_BDN()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_BDN.md),
[`esp_get_grid_MTN()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_MTN.md)

## Examples

``` r
# \dontrun{
grid <- esp_get_grid_ESDAC()
#> Error in httr2::req_perform(...): Failed to perform HTTP request.
#> Caused by error in `curl::curl_fetch_memory()`:
#> ! Timeout was reached [esdac.jrc.ec.europa.eu]:
#> Failed to connect to esdac.jrc.ec.europa.eu port 443 after 133447 ms: Could not connect to server
esp <- esp_get_spain(moveCAN = FALSE)

library(ggplot2)

ggplot(grid) +
  geom_sf() +
  geom_sf(data = esp, color = "grey50", fill = NA) +
  theme_light() +
  labs(title = "ESDAC Grid for Spain")
#> Error in ggplot(grid): `data` cannot be a function.
#> ℹ Have you misspelled the `data` argument in `ggplot()`?
# }
```
