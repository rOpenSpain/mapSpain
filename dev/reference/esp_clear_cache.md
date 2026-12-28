# Clear your [mapSpain](https://CRAN.R-project.org/package=mapSpain) cache directory

**Use this function with caution.** By default, `esp_clear_cache()`
deletes the active cache directory and all its contents. Set
`cached_data = FALSE` to keep the files. Set `config = TRUE` to also
delete the saved configuration in
`tools::R_user_dir("mapSpain", "config")`.

The function always sets `MAPSPAIN_CACHE_DIR` to an empty string in the
current session.

## Usage

``` r
esp_clear_cache(config = FALSE, cached_data = TRUE, verbose = FALSE)
```

## Arguments

- config:

  Logical. If `TRUE`, deletes the configuration folder of
  [mapSpain](https://CRAN.R-project.org/package=mapSpain).

- cached_data:

  Logical. If `TRUE`, deletes your `cache_dir` and all its contents.

- verbose:

  A logical value indicating whether to display informational messages.

## Value

Invisible `NULL`. This function is called for its side effects.

## See also

[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html).

Cache management utilities:
[`esp_set_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)

## Examples

``` r

# Do not run this. It would modify your current state.
# \dontrun{
my_cache <- esp_detect_cache_dir()
#> ℹ Cache directory: /tmp/Rtmp7gh4JC/mapSpain.

# Set an example cache.
ex <- file.path(tempdir(), "example", "cache")
esp_set_cache_dir(ex, verbose = FALSE)

# Restore the initial cache.
esp_clear_cache(verbose = TRUE)
#> ✔ mapSpain data deleted from /tmp/Rtmp7gh4JC/example/cache ("0 bytes").

esp_set_cache_dir(my_cache)
#> ℹ mapSpain cache directory is /tmp/Rtmp7gh4JC/mapSpain.
#> ℹ To save `cache_dir` for future sessions, run this function with `install` set to `TRUE`.
identical(my_cache, esp_detect_cache_dir())
#> ℹ Cache directory: /tmp/Rtmp7gh4JC/mapSpain.
#> [1] TRUE
# }
```
