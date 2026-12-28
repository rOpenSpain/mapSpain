#' Territorial Spanish units for statistics (NUTS) dataset
#'
#' @description
#' The GISCO statistical unit dataset represents NUTS (Nomenclature of
#' Territorial Units for Statistics) and statistical regions using
#' multipart polygon, polyline and point topology. The NUTS geographical
#' information is completed by attribute tables and a set of cartographic
#' help lines to better visualize multipart polygonal regions.
#'
#' NUTS is a hierarchical system divided into three levels:
#'
#' - NUTS 1: major socioeconomic regions.
#' - NUTS 2: basic regions for the application of regional policies.
#' - NUTS 3: small regions for specific diagnoses.
#'
#' There is also a NUTS 0 level, which usually corresponds to the national
#' boundaries.
#'
#' @details
#' The NUTS nomenclature is a hierarchical classification of statistical
#' regions and subdivides the EU economic territory into regions of three
#' different levels (NUTS 1, 2 and 3, moving respectively from larger to smaller
#' territorial units). NUTS 1 is the most aggregated level. An additional
#' country level (NUTS 0) is also available for countries where the nation at
#' statistical level does not coincide with the administrative boundaries.
#'
#' The NUTS classification has been officially established through Commission
#' Delegated Regulation 2019/1755. An unofficial NUTS-like classification has
#' been defined for the EFTA countries, candidate countries and potential
#' candidates based on a bilateral agreement between Eurostat and the respective
#' statistical agencies.
#'
#' @inheritSection esp_set_cache_dir Caching
#' @param year Year character string or number. Release year of the file. See
#'   [giscoR::gisco_get_nuts()] for valid values.
#' @param epsg Character string or number. Projection of the map: 4-digit
#'   [EPSG code](https://epsg.io/). One of:
#'   - `"4258"`: [ETRS89](https://epsg.io/4258).
#'   - `"4326"`: [WGS84](https://epsg.io/4326).
#'   - `"3035"`: [ETRS89 / ETRS-LAEA](https://epsg.io/3035).
#'   - `"3857"`: [Pseudo-Mercator](https://epsg.io/3857).
#' @param cache Logical. Whether to cache downloaded files. Defaults to `TRUE`.
#'   See **Caching**.
#' @param update_cache Logical. If `TRUE`, refreshes the cached file and forces
#'   a new download. Defaults to `FALSE`.
#' @param cache_dir Character string. A path to a cache directory. See
#'   **Caching**.
#' @param region Optional. A vector of region names, NUTS or ISO codes
#'   (see [esp_dict_region_code()]).
#'
#' @param spatialtype Character string. Type of geometry to be returned.
#'   Options available are:
#'   - `"RG"`: regions, returned as a `MULTIPOLYGON/POLYGON` object.
#'   - `"LB"`: labels, returned as a `POINT` object.
#' @param moveCAN Use `TRUE` to move the Canary Islands closer to mainland Spain
#'   or `FALSE` to keep their original coordinates. To adjust the default
#'   displacement, supply `c(lon, lat)` in degrees. For example, `c(13, 0)`
#'   moves the islands farther east. See [esp_move_can()].
#' @param ext Character. Extension of the file (default `"gpkg"`). See
#'   [giscoR::gisco_get_nuts()].
#'
#' @inheritParams giscoR::gisco_get_nuts
#' @inherit giscoR::gisco_get_nuts return source
#'
#' @note
#' Please check the download and usage provisions on
#' [giscoR::gisco_attributions()].
#'
#' @seealso
#' - [giscoR::gisco_get_nuts()] retrieves NUTS data from GISCO.
#' - [esp_dict_region_code()] converts Spanish subdivision identifiers.
#'
#' @family nuts
#' @family gisco
#' @concept political
#' @encoding UTF-8
#' @export
#'
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' nuts1 <- esp_get_nuts(nuts_level = 1, moveCAN = TRUE)
#'
#' library(ggplot2)
#'
#' ggplot(nuts1) +
#'   geom_sf() +
#'   labs(
#'     title = "NUTS 1: Displacing Canary Islands",
#'     caption = giscoR::gisco_attributions()
#'   )
#'
#' nuts1_alt <- esp_get_nuts(nuts_level = 1, moveCAN = c(15, 0))
#'
#' ggplot(nuts1_alt) +
#'   geom_sf() +
#'   labs(
#'     title = "NUTS 1: Displacing Canary Islands",
#'     subtitle = "to the right",
#'     caption = giscoR::gisco_attributions()
#'   )
#'
#' nuts1_orig <- esp_get_nuts(nuts_level = 1, moveCAN = FALSE)
#'
#' ggplot(nuts1_orig) +
#'   geom_sf() +
#'   labs(
#'     title = "NUTS 1",
#'     subtitle = "Canary Islands in their true location",
#'     caption = giscoR::gisco_attributions()
#'   )
#'
#' and_orient <- esp_get_nuts(region = c(
#'   "Almeria", "Granada",
#'   "Jaen", "Malaga"
#' ))
#'
#' ggplot(and_orient) +
#'   geom_sf()
#'
#' random_regions <- esp_get_nuts(region = c("ES1", "ES300", "ES51"))
#'
#' ggplot(random_regions) +
#'   geom_sf() +
#'   labs(title = "Random Regions")
#'
#' mixing_codes <- esp_get_nuts(region = c("ES4", "ES-PV", "Valencia"))
#'
#' ggplot(mixing_codes) +
#'   geom_sf() +
#'   labs(title = "Mixing Codes")
esp_get_nuts <- function(
  year = 2024,
  epsg = 4258,
  cache = TRUE,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE,
  resolution = 1,
  spatialtype = c("RG", "LB"),
  region = NULL,
  nuts_level = c("all", "0", "1", "2", "3"),
  moveCAN = TRUE,
  ext = "gpkg"
) {
  # Dispatch to gisco_get_nuts and handle the package-specific EPSG value.
  epsg <- validate_epsg(epsg, c("4258", "4326", "3035", "3857"))
  gisco_epsg <- ifelse(epsg == "4258", "4326", epsg)
  cache_dir <- create_cache_dir(cache_dir)
  spatialtype <- match_arg_pretty(spatialtype)

  nuts_level <- match_arg_pretty(nuts_level)

  # Check whether the call uses the default parameters.

  if (
    all(
      year == 2024,
      epsg == "4258",
      resolution == 1,
      spatialtype == "RG",
      ext == "gpkg",
      isFALSE(update_cache)
    )
  ) {
    data_sf <- mapSpain::esp_nuts_2024

    make_msg(
      "info",
      verbose,
      "Loaded from the bundled {.code mapSpain::esp_nuts_2024} dataset.",
      "Set {.arg update_cache} to {.code TRUE} to reload from the source file."
    )
  } else {
    data_sf <- giscor_get_nuts(
      year = year,
      epsg = gisco_epsg,
      cache = cache,
      update_cache = update_cache,
      cache_dir = cache_dir,
      verbose = verbose,
      resolution = resolution,
      spatialtype = spatialtype,
      country = "ES",
      nuts_level = nuts_level,
      ext = ext
    )
    if (is.null(data_sf)) {
      return(NULL)
    }
    if (gisco_epsg != epsg) {
      data_sf <- sf::st_transform(data_sf, as.numeric(epsg))
    }
  }

  data_sf <- data_sf[order(data_sf$LEVL_CODE, data_sf$NUTS_ID), ]

  if (nuts_level %in% c("0", "1", "2", "3")) {
    data_sf <- data_sf[data_sf$LEVL_CODE == nuts_level, ]
  }

  # Get the region identifier.
  region <- ensure_null(region)
  if (all(!is.null(region), "NUTS_ID" %in% names(data_sf))) {
    nuts_id <- convert_to_nuts(region)

    nuts_id <- nuts_id[!is.na(nuts_id)]
    nuts_id <- unique(nuts_id)

    data_sf <- data_sf[data_sf$NUTS_ID %in% nuts_id, ]

    if (nrow(data_sf) == 0) {
      return(return_empty_sf(
        data_sf,
        "No matches for {.arg region} {.str {region}}."
      ))
    }
  }

  # Move the Canary Islands.
  data_sf <- move_can(data_sf, moveCAN)

  data_sf <- sanitize_sf(data_sf)
  data_sf
}

#' Wrap [giscoR::gisco_get_nuts()] for testing
#'
#' @param ... Arguments passed to [giscoR::gisco_get_nuts()].
#'
#' @return The result of [giscoR::gisco_get_nuts()].
#' @noRd
giscor_get_nuts <- function(...) {
  giscoR::gisco_get_nuts(...)
}
