# mapSpain (development version)

- Reviewed function documentation, vignettes and console messages for accuracy and clarity. The documentation now gives the correct coordinate order for `moveCAN` (`c(lon, lat)`), clarifies how `esp_set_cache_dir()` and `esp_clear_cache()` handle the cache, and corrects data attributions in map captions.

# mapSpain 1.3.0

- **mapSpain** now requires **R** 4.2.0 or later.
- SIANE functions now use the CartoBase ANE 2026 distribution, including revisions to historical names and geometries. Use `update_cache = TRUE` to refresh previously cached data.
- `esp_tiles_providers` now uses **leaflet-providersESP** version 1.5.0. New layers cover historical imagery and maps, flood hazards, protected areas, statistical boundaries, slopes, geology, agriculture, forests, routes and solar potential. The update also revises service URLs, WMS versions, styles and zoom limits. `Copernicus.RiparianGreen` remains available for compatibility, but the upstream service is unavailable (#146, #147).

# mapSpain 1.2.1

- Console messages now use clearer semantic formatting and distinguish warnings from status alerts.
- The `MAPSPAIN_TIMEOUT` environment variable sets the request timeout in seconds. The `mapspain_timeout` option takes precedence.
- `esp_tiles_providers` now uses `service=WMS&version=1.3.0` for all WMS providers.

# mapSpain 1.2.0

- Consolidated repeated metadata for Autonomous Communities and Cities, provinces and municipalities across **GISCO**, **SIANE**, simplified and grid map getters.
- Reviewed **roxygen2** documentation, generated Rd files and prose documentation for consistent terminology and clearer user-facing messages. This work was completed with AI assistance and human review.

# mapSpain 1.1.0

- Migrated package vignettes to **Quarto**.
- Minimum **httr2** version is now 1.2.0 to ensure compatibility with **giscoR**.
- Use `options(mapspain_timeout = 600)` to allow ten minutes per request. The default timeout is 300 seconds (5 minutes).

# mapSpain 1.0.0

This release overhauls the codebase and test suite.
Requests now use **httr2**. Cached files are organized into topic-based
subfolders for easier management.

> Because of internal changes, **existing caches are not compatible** with this
> release and must be rebuilt.

We have transitioned from `rappdirs::user_config_dir()` to `tools::R_user_dir()`
for managing the persistent cache directory. If you have an existing cache
directory, you will receive a one-time notification about this migration.

Dependency updates improve performance and maintainability. The package now
returns tibbles for tabular data and `sf` objects for vector geometries.

This release adds functions and arguments, renames or deprecates several
functions and updates all bundled datasets.

## Breaking changes

- **mapSpain** now requires **R** 4.1.0 or later.
- Removed dependency on **slippymath** (#126).
- Removed `esp_munic.sf`.
- Removed `leaflet.providersESP.df`, superseded in **mapSpain** 0.8.0.
- Removed `pobmun19`, replaced by `pobmun25`.
- `esp_get_grid_EEA()` is defunct because the source file is no longer available.
- `providerEspTileOptions()` has been removed. Use `leaflet::providerTileOptions()` instead.

## Deprecations and new function names

- `esp_get_country()` has been renamed to `esp_get_spain()`. The old name still works.
- `esp_get_rivers()` deprecates the `resolution` and `spatialtype` arguments. Use `esp_get_wetlands()` for wetlands.
- `esp_getTiles()` has been renamed to `esp_get_tiles()`. The old name still works.

## New features

- Added `esp_nuts_2024`, replacing `esp_nuts.sf`.
- `esp_get_attributions()` retrieves tile provider attributions.
- `esp_get_countries_siane()` retrieves all countries available in **SIANE** at a given date.
- `esp_get_rivers()` now accepts `moveCAN` to reposition the Canary Islands.
- `esp_get_spain_siane()` retrieves Spain's boundaries from **SIANE** using the same interface as `esp_get_spain()`.
- `esp_get_stations()` replaces `esp_get_railway(..., spatialtype = "point")`.
- `esp_get_tiles()` now supports providers that require an API key.
- `esp_siane_bulk_download()` downloads all **SIANE** datasets to a specified `cache_dir` in a single step.

# mapSpain 0.10.0

- `esp_get_comarca()` gains a new `type` argument to extract official (IGN), statistical (INE), agrarian or livestock comarcas (MAPA).
- `esp_get_prov_siane()` fixes a bug when selecting columns (#115).

# mapSpain 0.9.2

- Adapted functions to the **SIANE** 2024 databases.
- `esp_dict_region_code()` and `esp_dict_translate()` improve dictionary support.

# mapSpain 0.9.1

- Updated actions and documentation.

# mapSpain 0.9.0

- Changed how modifications to Canary Islands objects are handled (#101).
- `esp_detect_cache_dir()` shows the current cache directory.
- `esp_move_can()` now lets you reposition standalone `sf` objects in the Canary Islands.
- `esp_move_can()` now handles Canary Islands displacement across the package.
- `layer_spatraster()` was removed after being deprecated in **mapSpain** 0.6.2.

# mapSpain 0.8.0

- Improved download of NUTS data from **giscoR**.
- `esp_tiles_providers` now uses [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/) version 1.3.3. New providers include `IDErioja.Base`, `IDErioja.Relieve`, `IDErioja.Claro` and `IDErioja.Oscuro`.
- `esp_getTiles()` now supports non-OGC-compliant WMTS providers such as **Stamen** or **OpenStreetMap**. See the examples in the function documentation.

# mapSpain 0.7.0

- Changed how the package manages tile providers.
- `esp_tiles_providers` supersedes `leaflet.providersESP.df`.
- `leaflet.providersESP.df` now uses [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/) version 1.3.2.
- `esp_getTiles()` can use a custom URL with the `type` argument (#88).
- `esp_make_provider()` creates custom tile providers.

# mapSpain 0.6.2

- `moveCAN` is now an explicit argument in the relevant functions.
- `esp_get_comarca()` gets comarcas from INE.
- `esp_get_hex_ccaa()` and `esp_get_hex_prov()` now return corrected geometries.
- `esp_get_simpl_ccaa()` and `esp_get_simpl_prov()` now provide simplified maps from INE.
- `layer_spatraster()` is deprecated. Use `tidyterra::geom_spatraster_rgb()` instead.

# mapSpain 0.6.1

- `esp_getTiles()` fixes a bug when `mask = TRUE`.

# mapSpain 0.6.0

- Municipality searches now ignore case in regular expressions.
- `leaflet.providersESP.df` now uses [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/) version 1.3.0. New providers include `Catastro.BuildingPart`, `Catastro.AdministrativeBoundary` and `Catastro.AdministrativeUnit`.
- `esp_getTiles()` gains a new `options` argument.

# mapSpain 0.5.0

- Rebuilt coding database to avoid encoding errors.
- Fixed Galician translations.
- `esp_get_grid_BDN()`, `esp_get_grid_EEA()`, `esp_get_grid_ESDAC()` and `esp_get_grid_MTN()` now provide geographic grids (#61).

# mapSpain 0.4.0

- Switched from **raster** to **terra**.
- Cleaned up dependencies. Imagery packages moved to `Suggests`.
- Moved examples to **ggplot2**.
- `layer_spatraster()` adds raster layers to **ggplot2** maps.

# mapSpain 0.3.1

- Fixed a **CRAN** error related to the cache folder (#52).
- Updated documentation with `@family` tags.
- `esp_clear_cache()` now lets you clear the package cache.

# mapSpain 0.3.0

- Added tests with **testthat**.
- Precomputed the vignette.
- Refactored `sysdata.rda`.
- Updated documentation with new examples.
- `esp_getTiles()` gains a new `zoommin` argument.
- `esp_set_cache_dir()` now uses `rappdirs::user_cache_dir()` and saves the cache path across sessions.

# mapSpain 0.2.3

- **mapSpain** now requires **giscoR** 0.2.4 or later.
- Refactored `sysdata.rda`.
- Skipped tile examples because the server sometimes failed to respond.
- The package now creates the cache directory and any missing parent directories.
- Removed the vignette after a **CRAN** warning.
- `addProviderEspTiles()` now has a corrected help page with the broken link removed.
- `esp_dict_translate()` fixes typos in translations (#36).

# mapSpain 0.2.2

- Migrated examples, vignettes and README to **tmap**.
- Added a package vignette.
- `esp_dict_region_code()` works with mixed casing, for example `esp_dict_region_code("aLbacEte", destination = "cpro")`.

# mapSpain 0.2.1

- Corrected the documented cache setting to `options(mapSpain_cache_dir = "path/to/dir")`.

# mapSpain 0.2.0

- Fixed DOI <https://doi.org/10.5281/zenodo.4318024>.
- Ported documentation to **roxygen2**.
- Suppressed warnings from **rgdal**.
- Added [CartoBase ANE data](https://github.com/rOpenSpain/mapSpain/tree/sianedata) from the Atlas Nacional de España. Use `esp_get_capimun()`, `esp_get_ccaa_siane()`, `esp_get_hydrobasin()`, `esp_get_hypsobath()`, `esp_get_munic_siane()`, `esp_get_prov_siane()`, `esp_get_railway()`, `esp_get_rivers()` and `esp_get_roads()`.

# mapSpain 0.1.2

- Fixed a warning when **sf** was not loaded first.
- Moved the package to the rOpenSpain organization.
- `esp_get_can_box()` gains a new `poly` option.
- `esp_get_munic()` now covers additional years.
- `geogrid::calculate_grid()` now generates grid maps.

# mapSpain 0.1.1

- Fixed the **CRAN** submission.
- `esp_get_grid_ccaa()` and `esp_get_grid_prov()` now provide grid maps.

# mapSpain 0.1.0

- Initial release.
