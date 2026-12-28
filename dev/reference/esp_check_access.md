# Check access to SIANE data resources

Check access to a sample SIANE file. The function skips the request when
offline or when the session is treated as a CRAN check.

## Usage

``` r
esp_check_access()
```

## Value

`TRUE` if the request succeeds or `FALSE` if it is skipped or the server
returns an HTTP error.

## See also

[`giscoR::gisco_check_access()`](https://ropengov.github.io/giscoR/reference/gisco_check_access.html).

## Examples

``` r

esp_check_access()
#> [1] TRUE
```
