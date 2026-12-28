# National geographic grids from EEA

**\[defunct\]**

This function is defunct because the source file is no longer available.

## Usage

``` r
esp_get_grid_EEA(
  resolution = 100,
  type = "main",
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE
)
```

## Source

[EEA reference
grid](https://www.eea.europa.eu/en/datahub/datahubitem-view/3c362237-daa4-45e2-8c16-aaadfb1a003b).

## Arguments

- resolution:

  Resolution of the grid in kilometers. Can be `1`, `10` or `100`.

- type:

  Character. The geographic scope of the grid:

  - `"main"`: Mainland Spain (default).

  - `"canary"`: Canary Islands.

- update_cache:

  Logical. If `TRUE`, refreshes the cached file and forces a new
  download. Defaults to `FALSE`.

- cache_dir:

  Character string. A path to a cache directory. See **Caching**.

- verbose:

  A logical value indicating whether to display informational messages.

## Value

This function always raises an error.

## Examples

``` r
# Show the error message for the discontinued grid.
tryCatch(esp_get_grid_EEA(), error = conditionMessage)
#> [1] "\033[1m\033[22m`esp_get_grid_EEA()` was deprecated in mapSpain 1.0.0 and is now\ndefunct.\n\033[36mℹ\033[39m The source file is no longer available for download."
```
