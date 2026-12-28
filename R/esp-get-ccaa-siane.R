#' Autonomous Communities and Cities of Spain from SIANE
#'
#' @inheritSection esp_set_cache_dir Caching
#' @param year Reference date for selecting boundaries. Supply a `Date`, a
#'   string in `YYYY-MM-DD` format or a four-digit year to select December 31
#'   of that year. Use `Sys.Date()` (the default) for today's boundaries.
#'   Historical data start in 2005.
#' @param resolution Character string or number. Resolution of the geospatial
#'   data. One of:
#'   - `"10"`: 1:10 million.
#'   - `"6.5"`: 1:6.5 million.
#'   - `"3"`: 1:3 million.
#'
#' @param rawcols Logical. If `TRUE`, retains the raw columns of the resulting
#'   object as provided by IGN.
#'
#' @inheritParams esp_get_nuts
#' @inheritParams esp_get_ccaa
#' @inherit esp_get_ccaa description return details
#' @source
#' ```{r, echo=FALSE, results='asis'}
#' cat("CartoBase ANE (Atlas Nacional de Espa\u00f1a) provided by Instituto",
#'   "Geográfico Nacional (IGN),\n<https://www.ign.es/web/ign/portal>. Data",
#'   "are available from 2005 to the present.",
#'   sep = " "
#' )
#' ```
#'
#' Copyright:
#' <https://centrodedescargas.cnig.es/CentroDescargas/cartobase-ane>
#'
#' Always acknowledge authorship using the following statements:
#'
#' 1. When the original digital product is not modified or altered, use one of
#'    the following statements:
#'    - CartoBase ANE 2006-2026 CC-BY 4.0 ign.es.
#'    - CartoBase ANE 2006-2026 CC-BY 4.0 Instituto Geográfico Nacional.
#' 2. When a new product is generated:
#'    - Obra derivada de CartoBase ANE 2006-2026 CC-BY 4.0 ign.es.
#'
#' Data distributed through the `sianedata` data branch, see
#' <https://github.com/rOpenSpain/mapSpain/tree/sianedata>.
#'
#' @seealso [esp_get_ccaa()].
#'
#' @family siane
#' @concept political
#' @encoding UTF-8
#' @export
#'
#' @examplesIf esp_check_access() && requireNamespace("ggplot2", quietly = TRUE)
#' ccaas1 <- esp_get_ccaa_siane()
#' utils::head(ccaas1)
#'
#' # Low resolution.
#' ccaas_low <- esp_get_ccaa_siane(
#'   rawcols = TRUE, moveCAN = FALSE,
#'   resolution = 10, epsg = 3035
#' )
#'
#' library(ggplot2)
#'
#' ggplot(ccaas_low) +
#'   geom_sf(aes(fill = nuts1.name)) +
#'   scale_fill_viridis_d(option = "cividis")
#'
esp_get_ccaa_siane <- function(
  ccaa = NULL,
  year = Sys.Date(),
  epsg = 4258,
  cache = TRUE,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE,
  resolution = c(3, 6.5, 10),
  moveCAN = TRUE,
  rawcols = FALSE
) {
  init_epsg <- validate_epsg(epsg)
  res <- match_arg_pretty(resolution)
  res <- gsub("6.5", "6m5", res)

  url_penin <- paste0(
    "https://github.com/rOpenSpain/mapSpain/raw/sianedata/dist/",
    "se89_",
    res,
    "_admin_ccaa_a_x.gpkg"
  )

  url_can <- paste0(
    "https://github.com/rOpenSpain/mapSpain/raw/sianedata/dist/",
    "se89_",
    res,
    "_admin_ccaa_a_y.gpkg"
  )

  data_sf <- read_siane_files(
    c(url_penin, url_can),
    cache = cache,
    update_cache = update_cache,
    cache_dir = cache_dir,
    verbose = verbose
  )
  if (is.null(data_sf)) {
    return(NULL)
  }

  data_sf <- siane_filter_year(data_sf = data_sf, year = year)

  initcols <- colnames(sf::st_drop_geometry(data_sf))

  # Add `codauto`.
  data_sf$lab <- data_sf$rotulo

  data_sf$lab <- gsub("Ciudad de ", "", data_sf$lab, fixed = TRUE)
  data_sf$lab <- gsub("/Catalunya", "", data_sf$lab, fixed = TRUE)
  data_sf$lab <- gsub("/Euskadi", "", data_sf$lab, fixed = TRUE)
  data_sf$codauto <- esp_dict_region_code(data_sf$lab, destination = "codauto")

  # Filter Autonomous Communities and Cities.
  nuts_id <- ensure_null(ccaa)

  if (!is.null(nuts_id)) {
    nuts_id <- convert_to_nuts_ccaa(nuts_id)
    # Get Autonomous Community or City metadata.
    df <- mapSpain::esp_codelist
    dfl2 <- df[df$nuts2.code %in% nuts_id, ]$codauto
    dfl3 <- df[df$nuts3.code %in% nuts_id, ]$codauto

    finalcodauto <- as.vector(c(dfl2, dfl3))

    # Apply the filter.
    data_sf <- data_sf[data_sf$codauto %in% finalcodauto, ]
  }

  # Build final metadata with selected variables.
  df <- get_ccaa_codes_df()

  # Merge metadata.
  data_sf <- merge(data_sf, df, all.x = TRUE)

  # Add NUTS 1 metadata.
  data_sf <- merge(data_sf, get_nuts1_codes_df(), all.x = TRUE)

  # Move the Canary Islands.
  data_sf <- move_can(data_sf, moveCAN)

  # Restore and finish geometries.
  # Transform to the requested CRS.
  data_sf <- sf::st_transform(data_sf, as.double(init_epsg))

  # Order by Autonomous Community or City.
  data_sf <- data_sf[order(data_sf$codauto), ]

  # Select columns.
  if (rawcols) {
    data_sf <- data_sf[, unique(c(
      initcols,
      colnames(df),
      "nuts1.code",
      "nuts1.name"
    ))]
  } else {
    data_sf <- data_sf[, unique(c(colnames(df), "nuts1.code", "nuts1.name"))]
  }
  data_sf <- sanitize_sf(data_sf)

  data_sf
}
