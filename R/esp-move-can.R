#' Displace an `sf` or `sfc` object located in the Canary Islands
#'
#' @description
#' Helper function to displace an external `sf` or `sfc` object,
#' potentially representing a location in the Canary Islands, to align it with
#' \CRANpkg{mapSpain} objects generated with `moveCAN = TRUE`.
#'
#' @details
#' This helper function makes it easier to represent objects located in the
#' Canary Islands that have been obtained from sources other than
#' \CRANpkg{mapSpain}.
#'
#' # Displacing the Canary Islands
#'
#' While `moveCAN` is useful for visualization, it will alter the actual
#' geographic position of the Canary Islands. When using the output for
#' spatial analysis or tiles (for example, with [esp_get_tiles()] or
#' [addProviderEspTiles()]), set this option to `FALSE` to get the actual
#' coordinates instead of the modified ones.
#'
#' @param x An [`sf`][sf::st_sf] or [`sfc`][sf::st_sfc] object.
#' @inheritParams esp_get_nuts
#'
#' @return An [`sf`][sf::st_sf] or [`sfc`][sf::st_sfc] object of the same class
#'   and with the same CRS as `x`, displaced accordingly.
#'
#' @family can_helpers
#' @encoding UTF-8
#' @export
#'
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' library(sf)
#' teide <- data.frame(
#'   name = "Teide Peak",
#'   lon = -16.6437593,
#'   lat = 28.2722883
#' )
#'
#' teide_sf <- st_as_sf(teide, coords = c("lon", "lat"), crs = 4326)
#'
#' # A mapSpain object with moveCAN = TRUE is displaced.
#'
#' esp <- esp_get_spain(moveCAN = c(13, 0))
#'
#' library(ggplot2)
#'
#' ggplot(esp) +
#'   geom_sf() +
#'   geom_sf(data = teide_sf, color = "red") +
#'   labs(
#'     title = "Canary Islands displaced",
#'     subtitle = "But not the external Teide object"
#'   )
#'
#' # Displace the external object too.
#'
#' teide_sf_disp <- esp_move_can(teide_sf, moveCAN = c(13, 0))
#'
#' ggplot(esp) +
#'   geom_sf() +
#'   geom_sf(data = teide_sf_disp, color = "red") +
#'   labs(
#'     title = "Canary Islands displaced",
#'     subtitle = "And also the external Teide object"
#'   )
#'
esp_move_can <- function(x, moveCAN = TRUE) {
  x <- validate_non_empty_arg(x)

  if (!any(inherits(x, "sf"), inherits(x, "sfc"))) {
    cli::cli_abort(paste0(
      "{.arg x} must be an {.cls sf} ",
      "or {.cls sfc} object, not {.obj_type_friendly {x}}."
    ))
  }

  is_sfc <- inherits(x, "sfc")

  # Return empty geometries unchanged.
  g <- sf::st_geometry(x)

  if (length(g) == 0) {
    return(x)
  }

  if (is_moving_can(moveCAN)) {
    offset <- c(550000, 920000)

    if (length(moveCAN) > 1) {
      coords <- sf::st_point(moveCAN[1:2])
      coords <- sf::st_sfc(coords, crs = sf::st_crs(4326))
      coords <- sf::st_transform(coords, 3857)
      coords <- sf::st_coordinates(coords)
      offset <- offset + as.double(coords)
    }

    data_3857 <- sf::st_transform(x, 3857)
    if (is_sfc) {
      data_3857 <- sf::st_sf(x = 1, geometry = data_3857)
    }

    # Move the Canary Islands.
    geom_mov <- sf::st_geometry(data_3857) + offset
    df <- sf::st_drop_geometry(data_3857)
    can <- sf::st_sf(df, geometry = geom_mov, crs = 3857)

    # Regenerate the CRS.
    x_out <- sf::st_transform(can, sf::st_crs(x))

    if (is_sfc) {
      x_out <- sf::st_geometry(x_out)
    } else {
      # Rename the sf column.
      sf::st_geometry(x_out) <- attr(x, "sf_column")
    }
  } else {
    x_out <- x
  }
  x_out
}

#' Displace only features in the Canary Islands
#'
#' @param data_sf Input [`sf`][sf::st_sf] object.
#' @param moveCAN Logical flag or longitude and latitude adjustment in degrees.
#'
#' @return The input with the selected geometries repositioned.
#' @noRd
move_can <- function(data_sf, moveCAN = TRUE) {
  if (isFALSE(moveCAN)) {
    return(data_sf)
  }
  # Identify Canary Islands features.
  prepare_can <- data_sf
  if ("codauto" %in% names(data_sf)) {
    prepare_can$is_can <- prepare_can$codauto == "05"
  }
  if ("NUTS_ID" %in% colnames(data_sf)) {
    prepare_can$is_can <- grepl("^ES7", data_sf$NUTS_ID)
  }

  moving <- is_moving_can(moveCAN) & any(prepare_can$is_can)

  if (moving) {
    penin <- prepare_can[!prepare_can$is_can, ]
    can <- prepare_can[prepare_can$is_can, ]

    can <- esp_move_can(can, moveCAN = moveCAN)

    # Restore original columns.
    keep_n <- names(data_sf)
    data_sf <- rbind_fill(list(penin, can))
    data_sf <- data_sf[, keep_n]
  }

  data_sf
}
