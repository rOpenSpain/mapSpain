#' Set your \CRANpkg{mapSpain} cache directory
#'
#' @description
#' Set the cache directory for the current session. Use `install = TRUE` to
#' save the path for future sessions. To check the active directory, use
#' [esp_detect_cache_dir()] or `Sys.getenv("MAPSPAIN_CACHE_DIR")`.
#'
#' @details
#' By default, when no `cache_dir` is set, the package uses a folder inside
#' [base::tempdir()] (files are temporary and removed when the \R session
#' ends). To persist a cache across \R sessions, use
#' `esp_set_cache_dir(cache_dir, install = TRUE)`, which writes the chosen
#' path to a configuration file under `tools::R_user_dir("mapSpain", "config")`.
#'
#' @section Caching:
#'
#' Functions that download data store files in `cache_dir`. When `cache_dir`
#' is `NULL`, they use the active package cache, which defaults to a temporary
#' directory. Set `update_cache = TRUE` to replace an existing cached file.
#' See **Caching strategies** in [esp_set_cache_dir()] to configure a
#' persistent cache.
#'
#' @section Caching strategies:
#'
#' Some files can be read from their online source without caching using the
#' option `cache = FALSE`. Otherwise the source files are downloaded to
#' your computer. \CRANpkg{mapSpain} implements the following caching options:
#'
#' - For occasional use, rely on the default [base::tempdir()]-based cache (no
#'   install).
#' - Modify the cache for a single session by setting
#'   `esp_set_cache_dir(cache_dir = "a/path/here")`.
#' - For reproducible workflows, install a persistent cache with
#'   `esp_set_cache_dir(cache_dir = "a/path/here", install = TRUE)`, which
#'   persists across \R sessions.
#' - For caching specific files, use the `cache_dir` argument in the
#'   corresponding function.
#'
#' Sometimes cached files may be corrupted. In that case, try re-downloading
#' the data by setting `update_cache = TRUE` in the corresponding function.
#'
#' If you experience download problems, try downloading the file by another
#' method and save it to your `cache_dir`. Use `verbose = TRUE` to debug the
#' API query and [esp_detect_cache_dir()] to identify your cache path.
#'
#' @param cache_dir A path to a cache directory. When `NULL`, the function
#'   stores cached files in a temporary directory (see [base::tempdir()]).
#' @param install Logical. Set to `TRUE` to save the path for future sessions.
#'   Defaults to `FALSE`. If `cache_dir` is `NULL`, the function sets `install`
#'   to `FALSE`.
#' @param overwrite Logical. Set to `TRUE` to replace the saved cache path
#'   when `install = TRUE`.
#'
#' @inheritParams esp_get_nuts
#' @return
#' `esp_set_cache_dir()` returns an invisible character string with the path
#' to your `cache_dir`. It is primarily called for its side effect.
#'
#' @note
#' In \CRANpkg{mapSpain} >= 1.0.0, the configuration file location has
#' moved from `rappdirs::user_config_dir("mapSpain", "R")` to
#' `tools::R_user_dir("mapSpain", "config")`. A migration function automatically
#' transfers previous configuration files from the old to the new location.
#' A message appears once during this migration.
#'
#' @seealso [tools::R_user_dir()].
#'
#' @family cache utilities
#' @rdname esp_set_cache_dir
#'
#' @encoding UTF-8
#' @export
#' @examples
#'
#' # Do not run this. It would modify your current state.
#' \dontrun{
#' my_cache <- esp_detect_cache_dir()
#'
#' # Set an example cache.
#' ex <- file.path(tempdir(), "example", "cachenew")
#' esp_set_cache_dir(ex)
#'
#' esp_detect_cache_dir()
#'
#' # Restore the initial cache.
#' esp_set_cache_dir(my_cache)
#' identical(my_cache, esp_detect_cache_dir())
#' }
#'
esp_set_cache_dir <- function(
  cache_dir = NULL,
  overwrite = FALSE,
  install = FALSE,
  verbose = TRUE
) {
  cache_dir <- ensure_null(cache_dir)

  # Use a temporary cache directory when no path is provided.
  if (is.null(cache_dir)) {
    make_msg(
      "info",
      verbose,
      "Using a temporary cache directory (see {.fn base::tempdir}).",
      "To reuse the cache, supply {.arg cache_dir}",
      "and set {.arg install} to {.code TRUE}."
    )

    # Create a folder in the temporary directory.
    cache_dir <- file.path(tempdir(), "mapSpain")
    is_temp <- TRUE
    install <- FALSE
  } else {
    is_temp <- FALSE
  }

  # Create and expand the cache directory.
  cache_dir <- create_cache_dir(cache_dir)
  msg <- paste0("{.pkg mapSpain} cache directory is {.path ", cache_dir, "}.")
  make_msg("info", verbose, msg)

  # Install the path in the environment variable.

  if (install) {
    write_installed_cache_dir(cache_dir, overwrite)
  } else {
    make_msg(
      "info",
      verbose && !is_temp,
      "To save {.arg cache_dir} for future sessions,",
      "run this function with {.arg install} set to {.code TRUE}."
    )
  }

  Sys.setenv(MAPSPAIN_CACHE_DIR = cache_dir)
  invisible(cache_dir)
}

#' @return
#' `esp_detect_cache_dir()` returns the path to the `cache_dir` used in the
#' current session.
#'
#' @rdname esp_set_cache_dir
#' @export
#' @examples
#'
#' esp_detect_cache_dir()
#'
esp_detect_cache_dir <- function() {
  cd <- detect_cache_dir_muted()
  cli::cli_alert_info("Cache directory: {.path {cd}}.")
  cd
}

#' Clear your \CRANpkg{mapSpain} cache directory
#'
#' @description
#' **Use this function with caution.** By default, [esp_clear_cache()] deletes
#' the active cache directory and all its contents. Set `cached_data = FALSE`
#' to keep the files. Set `config = TRUE` to also delete the saved configuration
#' in `tools::R_user_dir("mapSpain", "config")`.
#'
#' The function always sets `MAPSPAIN_CACHE_DIR` to an empty string in the
#' current session.
#'
#' @param config Logical. If `TRUE`, deletes the configuration folder of
#'   \CRANpkg{mapSpain}.
#' @param cached_data Logical. If `TRUE`, deletes your `cache_dir` and all
#'   its contents.
#' @inheritParams esp_set_cache_dir
#'
#' @return Invisible `NULL`. This function is called for its side effects.
#'
#' @seealso [tools::R_user_dir()].
#'
#' @family cache utilities
#' @rdname esp_clear_cache
#'
#' @encoding UTF-8
#' @export
#' @examples
#'
#' # Do not run this. It would modify your current state.
#' \dontrun{
#' my_cache <- esp_detect_cache_dir()
#'
#' # Set an example cache.
#' ex <- file.path(tempdir(), "example", "cache")
#' esp_set_cache_dir(ex, verbose = FALSE)
#'
#' # Restore the initial cache.
#' esp_clear_cache(verbose = TRUE)
#'
#' esp_set_cache_dir(my_cache)
#' identical(my_cache, esp_detect_cache_dir())
#' }
esp_clear_cache <- function(
  config = FALSE,
  cached_data = TRUE,
  verbose = FALSE
) {
  migrate_cache()

  config_dir <- cache_config_dir()
  data_dir <- detect_cache_dir_muted()

  if (config && dir.exists(config_dir)) {
    unlink(config_dir, recursive = TRUE, force = TRUE)

    if (verbose) {
      cli::cli_alert_success("{.pkg mapSpain} cache configuration deleted.")
    }
  }
  if (cached_data && dir.exists(data_dir)) {
    siz <- cache_dir_size(data_dir)
    unlink(data_dir, recursive = TRUE, force = TRUE)
    if (verbose) {
      msg <- paste0(
        "{.pkg mapSpain} data deleted from {.path ",
        data_dir,
        "} ({.val ",
        siz,
        "})."
      )
      cli::cli_alert_success(msg)
    }
  }

  Sys.setenv(MAPSPAIN_CACHE_DIR = "")

  # Reset the cache directory.
  invisible()
}

# Internal functions ----

#' Find the active cache directory without printing its path
#'
#' @return The active directory path.
#' @noRd
detect_cache_dir_muted <- function() {
  migrate_cache()

  # Try the environment variable.
  getvar <- Sys.getenv("MAPSPAIN_CACHE_DIR")
  getvar <- ensure_null(getvar)

  if (is.null(getvar)) {
    cached_path <- read_installed_cache_dir()

    if (is.null(cached_path)) {
      return(esp_set_cache_dir(overwrite = TRUE, verbose = FALSE))
    }

    Sys.setenv(MAPSPAIN_CACHE_DIR = cached_path)
    cached_path
  } else {
    getvar
  }
}

#' Locate the package configuration directory
#'
#' @return The directory path for the current user.
#' @noRd
cache_config_dir <- function() {
  tools::R_user_dir("mapSpain", "config")
}

#' Locate the file that stores the cache path
#'
#' @return The configuration file path.
#' @noRd
cache_config_file <- function() {
  file.path(cache_config_dir(), "mapSpain_cache_dir")
}

#' Read the saved cache path
#'
#' @return The saved path or `NULL` if missing or empty.
#' @noRd
read_installed_cache_dir <- function() {
  cache_config <- cache_config_file()
  if (!file.exists(cache_config)) {
    return(NULL)
  }

  ensure_null(readLines(cache_config))
}

#' Save the cache path for future sessions
#'
#' @param cache_dir Cache directory to save.
#' @param overwrite Whether to replace an existing setting.
#'
#' @return The path, invisibly.
#' @noRd
write_installed_cache_dir <- function(cache_dir, overwrite = FALSE) {
  config_dir <- cache_config_dir()
  if (!dir.exists(config_dir)) {
    dir.create(config_dir, recursive = TRUE)
  }

  mapspain_file <- cache_config_file()
  if (!file.exists(mapspain_file) || overwrite) {
    writeLines(cache_dir, con = mapspain_file)
    return(invisible(cache_dir))
  }

  cli::cli_abort(c(
    "A path is already configured for {.arg cache_dir}.",
    i = "Set {.arg overwrite} to {.code TRUE} to replace it."
  ))
}

#' Measure the total size of cached files
#'
#' @param data_dir Directory to scan recursively.
#'
#' @return A formatted size including units.
#' @noRd
cache_dir_size <- function(data_dir) {
  siz <- file.size(list.files(data_dir, recursive = TRUE, full.names = TRUE))
  siz <- sum(siz, na.rm = TRUE)
  class(siz) <- class(object.size("a"))

  format(siz, unit = "auto")
}

#' Create the cache directory if needed
#'
#' @param cache_dir Directory to create or `NULL` for the active cache.
#'
#' @return The expanded directory path.
#' @noRd
create_cache_dir <- function(cache_dir = NULL) {
  cache_dir <- ensure_null(cache_dir)

  # Check the cache directory from options if it is not set.
  if (is.null(cache_dir)) {
    cache_dir <- detect_cache_dir_muted()
  }

  cache_dir <- path.expand(cache_dir)

  # Create the cache directory if needed.
  if (isFALSE(dir.exists(cache_dir))) {
    dir.create(cache_dir, recursive = TRUE)
  }
  cache_dir
}

#' Migrate the cache settings and remove the old directory
#'
#' @param old Legacy configuration directory.
#' @param new Current configuration directory.
#'
#' @return Invisible `NULL`.
#' @noRd
migrate_cache <- function(
  old = rappdirs::user_config_dir("mapSpain", "R"),
  new = tools::R_user_dir("mapSpain", "config")
) {
  old_fname <- file.path(old, basename(cache_config_file()))
  new_fname <- file.path(new, basename(cache_config_file()))

  if (file.exists(new_fname)) {
    unlink(old, force = TRUE, recursive = TRUE)
    return(invisible())
  }

  if (file.exists(old_fname)) {
    cache_dir <- readLines(old_fname)
    esp_set_cache_dir(cache_dir, install = TRUE, verbose = FALSE)
    cli::cli_alert_success(paste0(
      "Migrated the cache configuration for {.pkg mapSpain} 1.0.0 and later. ",
      "See {.strong Note} in {.fn mapSpain::esp_set_cache_dir} for details."
    ))
    cli::cli_alert_info(
      "This is a one-time message. It will not be displayed again."
    )
  }
  unlink(old, force = TRUE, recursive = TRUE)

  invisible()
}
