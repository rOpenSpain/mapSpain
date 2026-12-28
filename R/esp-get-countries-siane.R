#' Countries of the world from SIANE
#'
#' @description
#' This dataset contains worldwide country-level administrative boundaries.
#'
#' The data included in this cartographic database do not imply any opinion of
#' the IGN regarding its legal status.
#'
#' @inheritSection esp_set_cache_dir Caching
#' @param country Character vector of country codes. Accepts country names,
#'   ISO3 country codes or ISO2 country codes. See also
#'   [countrycode::countrycode()].
#'
#' @inheritParams esp_get_ccaa_siane
#' @inherit esp_get_ccaa_siane source return
#' @seealso [giscoR::gisco_get_countries()].
#'
#' @family siane
#' @concept political
#' @encoding UTF-8
#' @export
#'
#' @examplesIf esp_check_access() && requireNamespace("ggplot2", quietly = TRUE)
#' cntries <- esp_get_countries_siane()
#'
#' library(ggplot2)
#' ggplot(cntries) +
#'   geom_sf()
esp_get_countries_siane <- function(
  year = Sys.Date(),
  epsg = 4258,
  cache = TRUE,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE,
  country = NULL
) {
  init_epsg <- validate_epsg(epsg)

  url <- paste0(
    "https://github.com/rOpenSpain/mapSpain/raw/sianedata/dist/",
    "ww84_60_admin_pais_a.gpkg"
  )

  data_sf <- read_siane_files(
    url,
    cache = cache,
    update_cache = update_cache,
    cache_dir = cache_dir,
    verbose = verbose
  )
  if (is.null(data_sf)) {
    return(NULL)
  }
  data_sf <- sanitize_transform_sf(data_sf, init_epsg)
  data_sf <- siane_filter_year(data_sf = data_sf, year = year)
  data_sf <- filter_country(data_sf, country)

  if (nrow(data_sf) == 0) {
    data_sf <- return_empty_sf(
      data_sf,
      "The values in {.arg country} do not return any results."
    )
  }

  data_sf
}

#' Filter an `sf` object by country
#'
#' @param data_sf An [`sf`][sf::st_sf] object.
#' @param country Character vector of country codes or names.
#' @param call The execution environment to use in error messages.
#'
#' @return The filtered `sf` object. An absent ISO column or empty country
#'   filter leaves the input unchanged.
#' @noRd
filter_country <- function(data_sf, country = NULL, call = parent.frame()) {
  if (!"id_iso3" %in% names(data_sf)) {
    return(data_sf)
  }
  fil_codes <- convert_country_code(country, call = call)
  if (is.null(fil_codes)) {
    return(data_sf)
  }

  data_sf <- data_sf[data_sf$id_iso3 %in% fil_codes, ]

  data_sf
}
