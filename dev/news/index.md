# Changelog

## mapSpain (development version)

- Reviewed function documentation, vignettes and console messages for
  accuracy and clarity. The documentation now gives the correct
  coordinate order for `moveCAN` (`c(lon, lat)`), clarifies how
  [`esp_set_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)
  and
  [`esp_clear_cache()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_clear_cache.md)
  handle the cache, and corrects data attributions in map captions.

## mapSpain 1.3.0

CRAN release: 2026-11-18

- **mapSpain** now requires **R** 4.2.0 or later.
- SIANE functions now use the CartoBase ANE 2026 distribution, including
  revisions to historical names and geometries. Use
  `update_cache = TRUE` to refresh previously cached data.
- `esp_tiles_providers` now uses **leaflet-providersESP** version 1.5.0.
  New layers cover historical imagery and maps, flood hazards, protected
  areas, statistical boundaries, slopes, geology, agriculture, forests,
  routes and solar potential. The update also revises service URLs, WMS
  versions, styles and zoom limits. `Copernicus.RiparianGreen` remains
  available for compatibility, but the upstream service is unavailable
  ([\#146](https://github.com/rOpenSpain/mapSpain/issues/146),
  [\#147](https://github.com/rOpenSpain/mapSpain/issues/147)).

## mapSpain 1.2.1

CRAN release: 2026-08-31

- Console messages now use clearer semantic formatting and distinguish
  warnings from status alerts.
- The `MAPSPAIN_TIMEOUT` environment variable sets the request timeout
  in seconds. The `mapspain_timeout` option takes precedence.
- `esp_tiles_providers` now uses `service=WMS&version=1.3.0` for all WMS
  providers.

## mapSpain 1.2.0

CRAN release: 2026-06-17

- Consolidated repeated metadata for Autonomous Communities and Cities,
  provinces and municipalities across **GISCO**, **SIANE**, simplified
  and grid map getters.
- Reviewed **roxygen2** documentation, generated Rd files and prose
  documentation for consistent terminology and clearer user-facing
  messages. This work was completed with AI assistance and human review.

## mapSpain 1.1.0

CRAN release: 2026-03-26

- Migrated package vignettes to **Quarto**.
- Minimum **httr2** version is now 1.2.0 to ensure compatibility with
  **giscoR**.
- Use `options(mapspain_timeout = 600)` to allow ten minutes per
  request. The default timeout is 300 seconds (5 minutes).

## mapSpain 1.0.0

CRAN release: 2026-01-17

This release overhauls the codebase and test suite. Requests now use
**httr2**. Cached files are organized into topic-based subfolders for
easier management.

> Because of internal changes, **existing caches are not compatible**
> with this release and must be rebuilt.

We have transitioned from
[`rappdirs::user_config_dir()`](https://rappdirs.r-lib.org/reference/user_data_dir.html)
to [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html) for
managing the persistent cache directory. If you have an existing cache
directory, you will receive a one-time notification about this
migration.

Dependency updates improve performance and maintainability. The package
now returns tibbles for tabular data and `sf` objects for vector
geometries.

This release adds functions and arguments, renames or deprecates several
functions and updates all bundled datasets.

### Breaking changes

- **mapSpain** now requires **R** 4.1.0 or later.
- Removed dependency on **slippymath**
  ([\#126](https://github.com/rOpenSpain/mapSpain/issues/126)).
- Removed `esp_munic.sf`.
- Removed `leaflet.providersESP.df`, superseded in **mapSpain** 0.8.0.
- Removed `pobmun19`, replaced by `pobmun25`.
- [`esp_get_grid_EEA()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_EEA.md)
  is defunct because the source file is no longer available.
- `providerEspTileOptions()` has been removed. Use
  [`leaflet::providerTileOptions()`](https://rstudio.github.io/leaflet/reference/addProviderTiles.html)
  instead.

### Deprecations and new function names

- [`esp_get_country()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_spain.md)
  has been renamed to
  [`esp_get_spain()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_spain.md).
  The old name still works.
- [`esp_get_rivers()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_landwater.md)
  deprecates the `resolution` and `spatialtype` arguments. Use
  [`esp_get_wetlands()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_landwater.md)
  for wetlands.
- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  has been renamed to
  [`esp_get_tiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md).
  The old name still works.

### New features

- Added `esp_nuts_2024`, replacing `esp_nuts.sf`.
- [`esp_get_attributions()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_attributions.md)
  retrieves tile provider attributions.
- [`esp_get_countries_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_countries_siane.md)
  retrieves all countries available in **SIANE** at a given date.
- [`esp_get_rivers()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_landwater.md)
  now accepts `moveCAN` to reposition the Canary Islands.
- [`esp_get_spain_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_spain_siane.md)
  retrieves Spain’s boundaries from **SIANE** using the same interface
  as
  [`esp_get_spain()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_spain.md).
- [`esp_get_stations()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_railway.md)
  replaces `esp_get_railway(..., spatialtype = "point")`.
- [`esp_get_tiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  now supports providers that require an API key.
- [`esp_siane_bulk_download()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_siane_bulk_download.md)
  downloads all **SIANE** datasets to a specified `cache_dir` in a
  single step.

## mapSpain 0.10.0

CRAN release: 2024-12-15

- [`esp_get_comarca()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_comarca.md)
  gains a new `type` argument to extract official (IGN), statistical
  (INE), agrarian or livestock comarcas (MAPA).
- [`esp_get_prov_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_prov_siane.md)
  fixes a bug when selecting columns
  ([\#115](https://github.com/rOpenSpain/mapSpain/issues/115)).

## mapSpain 0.9.2

CRAN release: 2024-08-26

- Adapted functions to the **SIANE** 2024 databases.
- [`esp_dict_region_code()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_dict.md)
  and
  [`esp_dict_translate()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_dict.md)
  improve dictionary support.

## mapSpain 0.9.1

CRAN release: 2024-06-10

- Updated actions and documentation.

## mapSpain 0.9.0

CRAN release: 2024-01-23

- Changed how modifications to Canary Islands objects are handled
  ([\#101](https://github.com/rOpenSpain/mapSpain/issues/101)).
- [`esp_detect_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)
  shows the current cache directory.
- [`esp_move_can()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_move_can.md)
  now lets you reposition standalone `sf` objects in the Canary Islands.
- [`esp_move_can()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_move_can.md)
  now handles Canary Islands displacement across the package.
- `layer_spatraster()` was removed after being deprecated in
  **mapSpain** 0.6.2.

## mapSpain 0.8.0

CRAN release: 2023-07-12

- Improved download of NUTS data from **giscoR**.
- `esp_tiles_providers` now uses
  [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/)
  version 1.3.3. New providers include `IDErioja.Base`,
  `IDErioja.Relieve`, `IDErioja.Claro` and `IDErioja.Oscuro`.
- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  now supports non-OGC-compliant WMTS providers such as **Stamen** or
  **OpenStreetMap**. See the examples in the function documentation.

## mapSpain 0.7.0

CRAN release: 2022-12-22

- Changed how the package manages tile providers.
- `esp_tiles_providers` supersedes `leaflet.providersESP.df`.
- `leaflet.providersESP.df` now uses
  [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/)
  version 1.3.2.
- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  can use a custom URL with the `type` argument
  ([\#88](https://github.com/rOpenSpain/mapSpain/issues/88)).
- [`esp_make_provider()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_make_provider.md)
  creates custom tile providers.

## mapSpain 0.6.2

CRAN release: 2022-08-13

- `moveCAN` is now an explicit argument in the relevant functions.
- [`esp_get_comarca()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_comarca.md)
  gets comarcas from INE.
- [`esp_get_hex_ccaa()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_gridmap.md)
  and
  [`esp_get_hex_prov()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_gridmap.md)
  now return corrected geometries.
- [`esp_get_simpl_ccaa()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_simpl.md)
  and
  [`esp_get_simpl_prov()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_simpl.md)
  now provide simplified maps from INE.
- `layer_spatraster()` is deprecated. Use
  [`tidyterra::geom_spatraster_rgb()`](https://dieghernan.github.io/tidyterra/reference/geom_spatraster_rgb.html)
  instead.

## mapSpain 0.6.1

CRAN release: 2022-02-25

- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  fixes a bug when `mask = TRUE`.

## mapSpain 0.6.0

CRAN release: 2022-02-18

- Municipality searches now ignore case in regular expressions.
- `leaflet.providersESP.df` now uses
  [**leaflet-providersESP**](https://dieghernan.github.io/leaflet-providersESP/)
  version 1.3.0. New providers include `Catastro.BuildingPart`,
  `Catastro.AdministrativeBoundary` and `Catastro.AdministrativeUnit`.
- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  gains a new `options` argument.

## mapSpain 0.5.0

CRAN release: 2022-01-25

- Rebuilt coding database to avoid encoding errors.
- Fixed Galician translations.
- [`esp_get_grid_BDN()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_BDN.md),
  [`esp_get_grid_EEA()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_EEA.md),
  [`esp_get_grid_ESDAC()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_ESDAC.md)
  and
  [`esp_get_grid_MTN()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_grid_MTN.md)
  now provide geographic grids
  ([\#61](https://github.com/rOpenSpain/mapSpain/issues/61)).

## mapSpain 0.4.0

CRAN release: 2021-10-14

- Switched from **raster** to **terra**.
- Cleaned up dependencies. Imagery packages moved to `Suggests`.
- Moved examples to **ggplot2**.
- `layer_spatraster()` adds raster layers to **ggplot2** maps.

## mapSpain 0.3.1

CRAN release: 2021-09-10

- Fixed a **CRAN** error related to the cache folder
  ([\#52](https://github.com/rOpenSpain/mapSpain/issues/52)).
- Updated documentation with `@family` tags.
- [`esp_clear_cache()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_clear_cache.md)
  now lets you clear the package cache.

## mapSpain 0.3.0

CRAN release: 2021-09-01

- Added tests with **testthat**.
- Precomputed the vignette.
- Refactored `sysdata.rda`.
- Updated documentation with new examples.
- [`esp_getTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_tiles.md)
  gains a new `zoommin` argument.
- [`esp_set_cache_dir()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_set_cache_dir.md)
  now uses
  [`rappdirs::user_cache_dir()`](https://rappdirs.r-lib.org/reference/user_cache_dir.html)
  and saves the cache path across sessions.

## mapSpain 0.2.3

CRAN release: 2021-04-25

- **mapSpain** now requires **giscoR** 0.2.4 or later.
- Refactored `sysdata.rda`.
- Skipped tile examples because the server sometimes failed to respond.
- The package now creates the cache directory and any missing parent
  directories.
- Removed the vignette after a **CRAN** warning.
- [`addProviderEspTiles()`](https://ropenspain.github.io/mapSpain/dev/reference/addProviderEspTiles.md)
  now has a corrected help page with the broken link removed.
- [`esp_dict_translate()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_dict.md)
  fixes typos in translations
  ([\#36](https://github.com/rOpenSpain/mapSpain/issues/36)).

## mapSpain 0.2.2

CRAN release: 2021-04-17

- Migrated examples, vignettes and README to **tmap**.
- Added a package vignette.
- [`esp_dict_region_code()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_dict.md)
  works with mixed casing, for example
  `esp_dict_region_code("aLbacEte", destination = "cpro")`.

## mapSpain 0.2.1

CRAN release: 2021-03-19

- Corrected the documented cache setting to
  `options(mapSpain_cache_dir = "path/to/dir")`.

## mapSpain 0.2.0

CRAN release: 2021-02-25

- Fixed DOI <https://doi.org/10.5281/zenodo.4318024>.
- Ported documentation to **roxygen2**.
- Suppressed warnings from **rgdal**.
- Added [CartoBase ANE
  data](https://github.com/rOpenSpain/mapSpain/tree/sianedata) from the
  Atlas Nacional de España. Use
  [`esp_get_capimun()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_capimun.md),
  [`esp_get_ccaa_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_ccaa_siane.md),
  [`esp_get_hydrobasin()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_hydrobasin.md),
  [`esp_get_hypsobath()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_hypsobath.md),
  [`esp_get_munic_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_munic_siane.md),
  [`esp_get_prov_siane()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_prov_siane.md),
  [`esp_get_railway()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_railway.md),
  [`esp_get_rivers()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_landwater.md)
  and
  [`esp_get_roads()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_roads.md).

## mapSpain 0.1.2

CRAN release: 2021-01-05

- Fixed a warning when **sf** was not loaded first.
- Moved the package to the rOpenSpain organization.
- [`esp_get_can_box()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_can_box.md)
  gains a new `poly` option.
- [`esp_get_munic()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_munic.md)
  now covers additional years.
- `geogrid::calculate_grid()` now generates grid maps.

## mapSpain 0.1.1

CRAN release: 2020-11-30

- Fixed the **CRAN** submission.
- [`esp_get_grid_ccaa()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_gridmap.md)
  and
  [`esp_get_grid_prov()`](https://ropenspain.github.io/mapSpain/dev/reference/esp_get_gridmap.md)
  now provide grid maps.

## mapSpain 0.1.0

- Initial release.
