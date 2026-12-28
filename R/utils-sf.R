#' Read a spatial file or the first matching shapefile in a ZIP archive
#'
#' @param file_local Local path or URL of the spatial dataset.
#' @param q Optional SQL query passed to [sf::read_sf()].
#' @param ... Ignored.
#' @param shp_hint Regular expression matching a shapefile path inside the
#'   archive.
#'
#' @return An [`sf`][sf::st_sf] object or `NULL` for an empty path.
#' @noRd
read_geo_file_sf <- function(file_local, q = NULL, ..., shp_hint = NULL) {
  # Normalize NULL and empty values.
  file_local <- ensure_null(file_local)
  if (is.null(file_local)) {
    return(NULL)
  }

  # Warn for large files when no SQL query is provided.
  if (all(!grepl("^http", file_local), file.exists(file_local), is.null(q))) {
    fsize <- file.size(file_local)
    fsize_unit <- fsize
    class(fsize_unit) <- class(object.size("a"))
    thr <- 20 * (1024^2)
    if (fsize > thr) {
      fsize_unit <- paste0("({.val ", format(fsize_unit, units = "auto"), "}).")
      make_msg("warning", TRUE, "Reading a large file:", fsize_unit)
      make_msg("generic", TRUE, "This can take a while.")
    }
  }

  # Create and read the "vsizip" construct for zipped shapefiles.
  if (grepl(".zip$", file_local, ignore.case = TRUE)) {
    shp_zip <- unzip(file_local, list = TRUE)
    shp_zip <- shp_zip$Name
    shp_zip <- shp_zip[grepl("shp$", shp_zip)]
    shp_hint <- ensure_null(shp_hint)
    if (!is.null(shp_hint)) {
      shp_zip <- shp_zip[grepl(shp_hint, shp_zip)]
    }
    shp_end <- shp_zip[1]
    shp_end <- ensure_null(shp_end)
    if (is.null(shp_end)) {
      cli::cli_abort(c(
        "No matching shapefile found in {.file {file_local}}.",
        i = paste0(
          "Please open an issue at ",
          "{.url https://github.com/rOpenSpain/mapSpain/issues}."
        )
      ))
    }

    # Read with vsizip.
    file_local <- file.path("/vsizip/", file_local, shp_end)
    file_local <- gsub("//", "/", file_local, fixed = TRUE)
  }
  q <- ensure_null(q)
  if (!is.null(q)) {
    data_sf <- sf::read_sf(file_local, query = q)
  } else {
    data_sf <- sf::read_sf(file_local)
  }

  data_sf <- sanitize_sf(data_sf)

  data_sf
}

#' Combine SIANE layers with optional community codes
#'
#' @param urls Layer URLs in the order to read them.
#' @param cache Whether to download files to the cache before reading.
#' @param update_cache Whether to replace cached files.
#' @param cache_dir Base cache directory or `NULL` for the active directory.
#' @param verbose Whether to print progress messages.
#' @param codauto Optional community or city code for each URL.
#'
#' @return An [`sf`][sf::st_sf] object or `NULL` if a required download fails.
#' @noRd
read_siane_files <- function(
  urls,
  cache = TRUE,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE,
  codauto = NULL
) {
  if (cache) {
    files <- lapply(
      urls,
      download_url,
      cache_dir = cache_dir,
      subdir = "siane",
      update_cache = update_cache,
      verbose = verbose
    )
    missing_file <- vapply(
      files,
      function(x) {
        is.null(ensure_null(x))
      },
      FUN.VALUE = logical(1)
    )
    if (any(missing_file)) {
      return(NULL)
    }
    files <- unlist(files, use.names = FALSE)
  } else {
    files <- urls
    for (url in urls) {
      msg <- paste0("{.url ", url, "}.")
      make_msg("info", verbose, "Reading from", msg)
    }
  }

  data_sf <- lapply(seq_along(files), function(i) {
    sf_file <- read_geo_file_sf(files[i])
    if (!is.null(codauto)) {
      sf_file$codauto <- codauto[i]
    }
    sf_file
  })

  rbind_fill(data_sf)
}

#' Download a spatial dataset and read its features
#'
#' @param url Source URL.
#' @param subdir Subdirectory within the download cache.
#' @param name Local file name.
#' @param update_cache Whether to replace cached files.
#' @param cache_dir Base cache directory or `NULL` for the active directory.
#' @param verbose Whether to print progress messages.
#' @param ... Optional SQL query (`q`) or shapefile pattern (`shp_hint`)
#'   passed to `read_geo_file_sf()`.
#'
#' @return An [`sf`][sf::st_sf] object or `NULL` on download failure.
#' @noRd
download_and_read_geo_file <- function(
  url,
  subdir,
  name = basename(url),
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE,
  ...
) {
  file_local <- download_url(
    url,
    name = name,
    cache_dir = cache_dir,
    subdir = subdir,
    update_cache = update_cache,
    verbose = verbose
  )
  if (is.null(file_local)) {
    return(NULL)
  }

  read_geo_file_sf(file_local, ...)
}

#' Extract and read one spatial file from a ZIP archive
#'
#' @param url Source URL.
#' @param subdir Subdirectory within the download cache.
#' @param member File name after removing directories from archive paths.
#' @param update_cache Whether to replace cached files.
#' @param cache_dir Base cache directory or `NULL` for the active directory.
#' @param verbose Whether to print progress messages.
#'
#' @return An [`sf`][sf::st_sf] object or `NULL` on download failure.
#' @noRd
download_unzip_read_geo_file <- function(
  url,
  subdir,
  member,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE
) {
  file_local <- download_url(
    url,
    cache_dir = cache_dir,
    subdir = subdir,
    update_cache = update_cache,
    verbose = verbose
  )
  if (is.null(file_local)) {
    return(NULL)
  }

  path <- gsub(basename(file_local), "", file_local)
  unzip(file_local, exdir = path, junkpaths = TRUE)
  read_geo_file_sf(file.path(path, member))
}

#' Read a serialized object from the download cache
#'
#' @param url Source URL.
#' @param subdir Subdirectory within the download cache.
#' @param update_cache Whether to replace cached files.
#' @param cache_dir Base cache directory or `NULL` for the active directory.
#' @param verbose Whether to print progress messages.
#'
#' @return The deserialized object or `NULL` on download failure.
#' @noRd
download_rds <- function(
  url,
  subdir,
  update_cache = FALSE,
  cache_dir = NULL,
  verbose = FALSE
) {
  file_local <- download_url(
    url,
    cache_dir = cache_dir,
    subdir = subdir,
    update_cache = update_cache,
    verbose = verbose
  )
  if (is.null(file_local)) {
    return(NULL)
  }

  readRDS(file_local)
}

#' Dissolve geometries that share a grouping value
#'
#' @param data_sf Input [`sf`][sf::st_sf] object.
#' @param by Name of the grouping column.
#'
#' @return An [`sf`][sf::st_sf] object with one feature per group.
#' @noRd
union_sf_by <- function(data_sf, by) {
  values <- unique(data_sf[[by]])
  binded_sf <- lapply(values, function(x) {
    the_geom <- data_sf[data_sf[[by]] == x, ]
    if (nrow(the_geom) == 1) {
      return(the_geom)
    }

    g <- sf::st_union(sf::st_geometry(the_geom))
    out <- sf::st_sf(geometry = g)
    out[[by]] <- x
    out <- out[, c(by, "geometry")]
    out
  })

  rbind_fill(binded_sf)
}

#' Clean geometries before transforming their coordinates
#'
#' @param data_sf Input [`sf`][sf::st_sf] object.
#' @param epsg Target EPSG code.
#'
#' @return An [`sf`][sf::st_sf] object in the requested CRS.
#' @noRd
sanitize_transform_sf <- function(data_sf, epsg) {
  data_sf <- sanitize_sf(data_sf)
  sf::st_transform(data_sf, as.double(epsg))
}

#' Normalize spatial data and repair geometries
#'
#' @param data_sf Input [`sf`][sf::st_sf] object.
#'
#' @return An [`sf`][sf::st_sf] object with valid XY geometries and no empty
#'   features. The geometry column is named `geometry`.
#' @noRd
sanitize_sf <- function(data_sf) {
  # From sf/read.R - https://github.com/r-spatial/sf/blob/master/R/read.R
  set_utf8 <- function(x) {
    n <- names(x)
    Encoding(n) <- "UTF-8"
    to_utf8 <- function(x) {
      if (is.character(x)) {
        Encoding(x) <- "UTF-8"
      }
      x
    }
    structure(lapply(x, to_utf8), names = n)
  }
  # End set_utf8 helper.

  # Remove empty geometries.
  data_sf <- data_sf[!sf::st_is_empty(data_sf), ]

  # Convert names and character columns to UTF-8.
  names <- names(data_sf)
  g <- sf::st_geometry(data_sf)

  nm <- "geometry"
  data_utf8 <- as.data.frame(
    set_utf8(sf::st_drop_geometry(data_sf)),
    stringsAsFactors = FALSE
  )

  data_utf8 <- tibble::as_tibble(data_utf8)

  # Reconstruct the `sf` object with corrected encoding.
  data_sf <- sf::st_as_sf(data_utf8, g)

  # Rename the geometry column from "g" to "geometry".
  newnames <- names(data_sf)
  newnames[newnames == "g"] <- nm
  colnames(data_sf) <- newnames
  data_sf <- sf::st_set_geometry(data_sf, nm)

  # Some CRS definitions carry extra properties. Normalize with the EPSG code.
  epsg_num <- sf::st_crs(data_sf)$epsg
  epsg_num <- ensure_null(epsg_num)
  if (is.null(epsg_num)) {
    data_sf <- sf::st_set_crs(data_sf, sf::st_crs(NA))
  } else if (!identical(sf::st_crs(data_sf), sf::st_crs(epsg_num))) {
    data_sf <- sf::st_transform(data_sf, sf::st_crs(epsg_num))
  }

  data_sf <- sf::st_zm(data_sf)
  data_sf <- sf::st_make_valid(data_sf)

  data_sf
}

#' Get column names from a geospatial file
#'
#' @param file_local Local file path or URL to the geospatial file.
#'
#' @return A character vector of column names.
#' @noRd
get_geo_file_colnames <- function(file_local) {
  layer <- get_sf_layer_name(file_local)
  # Use LIMIT 1 to avoid loading the full dataset.
  q_base <- paste0("SELECT * FROM \"", layer, "\"")
  get_cols <- read_geo_file_sf(file_local, q = paste(q_base, "LIMIT 1"))

  names(get_cols)
}

#' Get column name for filtering from a geospatial file
#'
#' @param file_local Local file path or URL to the geospatial file.
#' @param candidates Character vector of candidate column names.
#'
#' @return Matching names in candidate order or `NULL` if none match.
#' @noRd
#'
get_col_name <- function(file_local, candidates = c("CNTR_ID", "CNTR_CODE")) {
  actual_names <- get_geo_file_colnames(file_local)
  match <- intersect(candidates, actual_names)
  if (length(match) == 0) {
    return(NULL)
  }
  match
}

#' Find the layer with the most features
#'
#' @param file_local Local path or URL of the spatial dataset.
#'
#' @return The selected layer name.
#' @noRd
get_sf_layer_name <- function(file_local) {
  layer <- sf::st_layers(file_local)
  layer <- layer[which.max(layer$features), ]$name

  layer
}
