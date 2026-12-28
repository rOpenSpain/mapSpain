#' Validate a built-in or custom tile provider
#'
#' @param type Provider name or custom provider list.
#' @param call Calling environment for error messages.
#'
#' @return A list of provider settings for static maps.
#' @noRd
validate_provider <- function(type = "PNOA", call = parent.frame()) {
  if (!any(is.list(type), is.character(type))) {
    cli::cli_abort(
      paste0(
        "{.arg type} must be a named list (see ",
        "{.fn mapSpain::esp_make_provider}) or the name of a provider (see ",
        "{.help mapSpain::esp_tiles_providers}), not ",
        "{.obj_type_friendly {type}}."
      ),
      call = call
    )
  }

  # Validate custom provider lists.
  if (is.list(type)) {
    # Require at least `id` and `q`.
    valid <- c("id", "q")
    has_valid <- valid %in% names(type)
    if (!all(has_valid)) {
      valid_msg <- cli_vec_no_oxford(valid) # nolint
      missing_msg <- cli_vec_no_oxford(valid[!has_valid]) # nolint
      cli::cli_abort(
        paste0(
          "A custom provider must be a named list with fields ",
          "{.field {valid_msg}}. Missing {.field {missing_msg}} field{?/s}. ",
          "See {.fn mapSpain::esp_make_provider}."
        ),
        call = call
      )
    }

    formatted_type <- provider_to_list(type)
    return(formatted_type)
  }
  # Check built-in providers.

  # Add derived fields to the provider definition.
  prov_list <- mapSpain::esp_tiles_providers
  type <- match_arg_pretty(type, names(prov_list), call = call)

  db_prov <- prov_list[type][[1]]$static
  db_prov$id <- type

  min_zoom <- ensure_null(prov_list[type][[1]]$leaflet$minZoom)
  db_prov$min_zoom <- min_zoom

  # Order tile options.
  ord <- unique(c(c("attribution", "id", "q"), names(db_prov)))
  db_prov <- db_prov[ord]
  # Remove NULL and NA values.
  db_prov <- lapply(db_prov, ensure_null)
  db_prov <- db_prov[lengths(db_prov) > 0]
  db_prov
}

#' Parse service parameters from a custom provider URL
#'
#' @param type Custom provider list with `id` and `q`.
#'
#' @return A provider list with query parameters in separate fields when
#'   applicable.
#' @noRd
provider_to_list <- function(type) {
  id <- type$id

  q <- type$q

  split <- unlist(strsplit(q, "?", fixed = TRUE))

  if (!any(grepl("service=WM", split, fixed = TRUE))) {
    return(type)
  }

  urlsplit <- list(id = id)
  urlsplit$q <- paste0(split[1], "?")

  opts <- unlist(strsplit(split[2], "&"))

  parts <- lapply(opts, function(x) {
    split_part <- unlist(strsplit(x, "=", fixed = TRUE))
    if (length(split_part) < 2) {
      return(NULL)
    }

    l <- list(split_part[[2]])
    names(l) <- split_part[[1]]
    l
  })

  parts <- do.call("c", parts)

  urlsplit <- modifyList(urlsplit, parts)

  if (guess_provider_type(urlsplit) == "WMTS") {
    # Ensure required WMTS parameters.

    urlsplit$tilematrixset <- "GoogleMapsCompatible"
    urlsplit$tilematrix <- "{z}"
    urlsplit$tilerow <- "{y}"
    urlsplit$tilecol <- "{x}"
  }

  urlsplit
}

#' Identify the map service from provider settings
#'
#' @param prov_list Provider settings for static maps.
#'
#' @return The service name in uppercase, defaulting to `"WMTS"`.
#' @noRd
guess_provider_type <- function(prov_list) {
  serv <- unlist(prov_list[tolower(names(prov_list)) == "service"])

  serv <- ensure_null(serv)
  # Assuming WMTS, for example:
  # https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png
  if (is.null(serv)) {
    return("WMTS")
  }

  serv <- unname(unlist(serv))
  toupper(serv)
}

#' Determine the coordinate system for a tile request
#'
#' @param prov_list Provider settings for static maps.
#'
#' @return A CRS string, defaulting to `"EPSG:3857"`.
#' @noRd
get_tile_crs <- function(prov_list) {
  # Get the tile CRS.
  crs <- unlist(prov_list[
    tolower(names(prov_list)) %in% c("crs", "srs", "tilematrixset")
  ])
  crs <- ensure_null(crs)
  # Handle WMTS providers without an explicit CRS.
  if (is.null(crs)) {
    crs <- "EPSG:3857"
  }

  if (tolower(crs) == tolower("GoogleMapsCompatible")) {
    crs <- "EPSG:3857"
  }
  crs <- unname(toupper(crs))

  crs
}

#' Apply request options and update the provider cache key
#'
#' @param prov_list Provider settings for static maps.
#' @param options Named list of provider overrides.
#'
#' @return A provider list with the requested overrides.
#' @noRd
modify_provider_list <- function(prov_list, options = NULL) {
  options <- ensure_null(options)
  if (is.null(options)) {
    return(prov_list)
  }

  names(options) <- tolower(names(options))
  type_prov <- guess_provider_type(prov_list)

  if (type_prov == "WMS" && "version" %in% names(options)) {
    # WMS 1.3.0 and later use `crs`, earlier versions use `srs`.
    v_wms <- unlist(modifyList(
      list(v = prov_list$version),
      list(v = options$version)
    ))

    if (v_wms >= "1.3.0") {
      names(prov_list) <- gsub("srs", "crs", names(prov_list), fixed = TRUE)
      names(options) <- gsub("srs", "crs", names(options), fixed = TRUE)
    } else {
      names(prov_list) <- gsub("crs", "srs", names(prov_list), fixed = TRUE)
      names(options) <- gsub("crs", "srs", names(options), fixed = TRUE)
    }
  }

  # Ignore TileMatrix fields in WMTS.
  if (type_prov == "WMTS") {
    options <- options[names(options) != "tilematrix"]
  }

  prov_list <- modifyList(prov_list, options)

  # Modify `id`.
  newdir <- paste0(names(options), "=", options, collapse = "&")
  new_id <- file.path(prov_list$id, cli::hash_raw_md5(charToRaw(newdir)))

  prov_list$id <- new_id
  prov_list
}

#' Infer the tile extension from the format or URL
#'
#' @param prov_list Provider settings for static maps.
#'
#' @return The file extension without a leading period.
#' @noRd
get_tile_ext <- function(prov_list) {
  # Handle MapBox as a special case.
  if (grepl("mapbox", prov_list$q, fixed = TRUE)) {
    return("png")
  }

  fmt <- ensure_null(prov_list$format)

  # Handle non-OGC WMTS providers.
  if (is.null(fmt)) {
    # Infer the extension from the URL.
    if (grepl("?", prov_list$q, fixed = TRUE)) {
      no_api_key <- unlist(strsplit(prov_list$q, "?", fixed = TRUE))[1]
      ext <- tools::file_ext(no_api_key)
      return(ext)
    }

    ext <- tools::file_ext(prov_list$q)
    return(ext)
  }
  ext <- basename(fmt)

  ext
}

#' Expand the request extent around its center
#'
#' @param geom Input [`sfc`][sf::st_sfc] geometry.
#' @param bbox_expand Fraction to add to each dimension.
#' @param prov_type Service type, either `WMS` or `WMTS`.
#'
#' @return An [`sfc`][sf::st_sfc] rectangle, square for WMS requests.
#' @noRd
get_tile_bbox <- function(geom, bbox_expand = 0.05, prov_type = "WMS") {
  bbox <- as.double(sf::st_bbox(geom))

  # Expand in planar coordinates.
  dimx <- (bbox[3] - bbox[1])
  dimy <- (bbox[4] - bbox[2])
  center <- c(bbox[1] + dimx / 2, bbox[2] + dimy / 2)

  bbox_expand <- 1 + bbox_expand

  if (prov_type == "WMS") {
    maxdist <- max(dimx, dimy)
    dimy <- maxdist
    dimx <- dimy
  }

  newbbox <- c(
    center[1] - bbox_expand * dimx / 2,
    center[2] - bbox_expand * dimy / 2,
    center[1] + bbox_expand * dimx / 2,
    center[2] + bbox_expand * dimy / 2
  )

  class(newbbox) <- "bbox"

  newbbox <- sf::st_as_sfc(newbbox)

  sf::st_crs(newbbox) <- sf::st_crs(geom)

  newbbox
}
