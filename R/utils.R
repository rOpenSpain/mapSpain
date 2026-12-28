#' Create messages by type
#'
#' @param type Character string. Message type. Accepted values are
#'   `"generic"`, `"success"`, `"warning"`, `"danger"` or `"info"`.
#'
#' @param verbose Logical. Whether to print the message.
#' @param ... Character strings to be combined into the message.
#'
#' @return Invisible `NULL`.
#' @noRd
make_msg <- function(type = "generic", verbose, ...) {
  if (!verbose) {
    return(invisible())
  }
  dots <- list(...)
  msg <- paste(dots, collapse = " ")

  alert <- switch(type,
    generic = cli::cli_alert,
    success = cli::cli_alert_success,
    warning = cli::cli_alert_warning,
    danger = cli::cli_alert_danger,
    info = cli::cli_alert_info,
    cli::cli_alert
  )
  alert(msg)
  invisible()
}

#' Format a list without a serial comma
#'
#' @param x Values to display.
#' @param last Conjunction before the final item.
#'
#' @return A vector formatted for use in a \CRANpkg{cli} message.
#' @noRd
cli_vec_no_oxford <- function(x, last = "and") {
  last_sep <- paste0(" ", last, " ")
  cli::cli_vec(x, style = list("vec-sep2" = last_sep, "vec-last" = last_sep))
}

#' Match an argument with an informative error
#'
#' @param arg The argument to match.
#' @param choices The possible choices for the argument.
#' @param call The execution environment to use in error messages.
#'
#' @return The matched choice.
#' @noRd
match_arg_pretty <- function(arg, choices, call = parent.frame()) {
  arg_name <- as.character(substitute(arg)) # nolint

  if (missing(choices)) {
    sys_par <- sys.parent()
    formal_args <- formals(sys.function(sys_par))
    choices <- eval(
      formal_args[[as.character(substitute(arg))]],
      envir = sys.frame(sys_par)
    )
  }
  choices <- as.character(choices)

  if (is.null(arg)) {
    return(choices[1L])
  }

  arg <- as.character(arg)

  if (identical(arg, choices)) {
    return(arg[1])
  }

  if (length(arg) == 1 && arg %in% choices) {
    return(arg)
  }

  choices_msg <- cli_vec_no_oxford(choices, "or") # nolint
  arg_msg <- cli_vec_no_oxford(arg, "or") # nolint

  hint <- NULL
  if (length(arg) == 1) {
    partial_match <- pmatch(arg, choices)[1]
    if (!is.na(partial_match)) {
      hint <- paste0("Did you mean {.str ", choices[partial_match], "}?")
    }
  }

  cli::cli_abort(
    c(
      paste0(
        "{.arg {arg_name}} must be {.str {choices_msg}}, not ",
        "{.str {arg_msg}}."
      ),
      i = hint
    ),
    call = call
  )
}

#' Row-bind data frames filling missing columns with `NA`
#'
#' @param a_list A list of data frames or lists to combine by row.
#'
#' @return The combined rows or `NULL` if there are no non-null inputs.
#' @noRd
rbind_fill <- function(a_list) {
  # Drop NULL entries.
  is_null <- vapply(a_list, is.null, FUN.VALUE = logical(1))
  a_list <- a_list[!is_null]
  if (length(a_list) == 0) {
    return(NULL)
  }
  # Collect all column names across data frames.
  nms <- unique(unlist(lapply(a_list, names)))

  a_list <- lapply(a_list, function(x) {
    for (i in nms[!nms %in% names(x)]) {
      x[[i]] <- NA
    }
    x
  })
  names(a_list) <- NULL
  binded <- do.call(rbind, a_list)
  binded
}

#' Select SIANE features valid on a reference date
#'
#' @param data_sf SIANE features with start and end dates.
#' @param year Date or year. A year denotes December 31.
#'
#' @return Rows whose validity interval includes the date.
#' @noRd
siane_filter_year <- function(data_sf, year = Sys.Date()) {
  mindate <- min(data_sf$fecha_alta)
  maxdate <- Sys.Date() + 1
  year <- as.character(year)
  sel_date <- as.character(year)

  if (nchar(year) != 10) {
    sel_date <- paste(year, "12", "31", sep = "-")
  }

  if (nchar(sel_date) != 10) {
    cli::cli_abort(paste0(
      "Date {.val {sel_date}} is not valid. ",
      "Use the {.code YYYY} or {.code YYYY-MM-DD} format. ",
      "See {.fn base::as.Date}."
    ))
  }

  sel_date <- as.Date(sel_date, tryFormats = "%Y-%m-%d")

  check_date_range <- mindate <= sel_date & sel_date <= maxdate

  if (!check_date_range) {
    cli::cli_abort(paste0(
      "Year or date {.val {year}} is not available. Use a value between ",
      "{.val {mindate}} and {.val {maxdate}}."
    ))
  }

  df <- data_sf
  # Filter rows to those valid at the selected date.
  fecha_alta <- df$fecha_alta
  fecha_bajamod <- df$fecha_baja
  fecha_bajamod[is.na(fecha_bajamod)] <- maxdate

  df <- df[fecha_alta <= sel_date & sel_date <= fecha_bajamod, ]

  df
}
#' Treat missing or empty input as an absent filter
#'
#' @param x Value to check.
#'
#' @return The original input or `NULL` if every element is missing or empty.
#' @noRd
ensure_null <- function(x) {
  x_init <- x
  x <- as.vector(x)
  x[is.null(x)] <- NA
  x[is.na(x)] <- NA
  x[!nzchar(as.character(x), keepNA = TRUE)] <- NA
  if (all(is.na(x))) {
    return(NULL)
  }

  x_init
}

#' Check that the caller supplied an argument
#'
#' @param arg Argument to check.
#' @param call Calling environment for error messages.
#'
#' @return The supplied value. A missing argument raises an error.
#' @noRd
validate_non_empty_arg <- function(arg, call = parent.frame(1)) {
  arg_name <- as.character(substitute(arg)) # nolint

  if (missing(arg)) {
    cli::cli_abort("{.arg {arg_name}} must be supplied.", call = call)
  }

  arg
}

#' Match an EPSG code against supported projections
#'
#' @param epsg Requested EPSG code.
#' @param choices Supported EPSG codes.
#' @param call Calling environment for error messages.
#'
#' @return The matched EPSG code as a character string.
#' @noRd
validate_epsg <- function(
  epsg,
  choices = c("4326", "4258", "3035", "3857"),
  call = parent.frame()
) {
  match_arg_pretty(epsg, choices, call = call)
}

#' Check whether the Canary Islands should be displaced
#'
#' @param moveCAN Displacement flag or coordinate pair.
#'
#' @return `TRUE` for `TRUE` or a vector of length two or more, otherwise
#'   `FALSE`.
#' @noRd
is_moving_can <- function(moveCAN) {
  isTRUE(moveCAN) | length(moveCAN) > 1
}

#' Join SIANE field values to their descriptions
#'
#' @param data_sf Input [`sf`][sf::st_sf] object.
#' @param field Field identifier in the SIANE value dictionary.
#' @param names Names for the join key and description columns.
#'
#' @return All input rows with matching descriptions.
#' @noRd
merge_db_value_desc <- function(data_sf, field, names) {
  values <- db_valores[db_valores$campo == field, 2:3]
  names(values) <- names

  merge(data_sf, values, all.x = TRUE)
}

#' Warn when a spatial query returns no features
#'
#' @param data_sf Empty `sf` result.
#' @param warning Warning text to display before the return message.
#' @param .envir Environment for interpolating the warning.
#'
#' @return The supplied empty object.
#' @noRd
return_empty_sf <- function(data_sf, warning, .envir = parent.frame()) {
  cli::cli_warn(
    c(warning, i = "Returning an empty {.cls sf} object."),
    .envir = .envir
  )
  data_sf
}

#' Report an empty result for a name filter
#'
#' @param data_sf Empty `sf` result.
#' @param name Name or pattern used in the filter.
#'
#' @return The supplied empty object after a warning.
#' @noRd
return_empty_name_sf <- function(data_sf, name) {
  return_empty_sf(data_sf, "No results for {.arg name} = {.str {name}}.")
}

#' Report an empty result for combined filters
#'
#' @param data_sf Empty `sf` result.
#' @param arg Name of the argument combined with `region`.
#'
#' @return The supplied empty object after a warning.
#' @noRd
return_empty_combination_sf <- function(data_sf, arg) {
  return_empty_sf(
    data_sf,
    paste0(
      "The selected {.arg region}, {.arg {arg}} or filter combination does ",
      "not return any results."
    )
  )
}

#' Warn about unmatched Spanish region codes
#'
#' @param code_type Coding scheme or administrative level.
#' @param values Unmatched input values.
#'
#' @return The warning condition, invisibly.
#' @noRd
warn_no_spanish_codes <- function(code_type, values) {
  values <- cli_vec_no_oxford(values)
  cli::cli_warn(
    "No Spanish {.emph {code_type}} codes found for {.str {values}}."
  )
}

#' Stop when no Spanish region codes match
#'
#' @param code_type Coding scheme or administrative level.
#' @param values Unmatched input values.
#' @param call Calling environment for error messages.
#'
#' @return This function always raises an error.
#' @noRd
abort_no_spanish_codes <- function(code_type, values, call = parent.frame()) {
  values <- cli_vec_no_oxford(values)
  cli::cli_abort(
    "No Spanish {.emph {code_type}} codes found for {.str {values}}.",
    call = call
  )
}

#' Warn about dictionary entries without a match
#'
#' @param values Unmatched values.
#' @param destination Optional target coding scheme.
#'
#' @return Invisible `NULL`.
#' @noRd
warn_no_match <- function(values, destination = NULL) {
  values <- cli_vec_no_oxford(values)
  if (is.null(destination)) {
    cli::cli_warn("No match found for {.str {values}}.")
    return(invisible())
  }

  cli::cli_warn(paste0(
    "No match found for {.str {values}} when {.arg destination} is ",
    "{.str {destination}}."
  ))
  invisible()
}

#' Report a failed request and return `NULL`
#'
#' @return `NULL` after printing a status message.
#' @noRd
alert_return_null <- function() {
  cli::cli_alert("Returning {.code NULL}.")
  NULL
}

#' Show the link for reporting a possible bug
#'
#' @return The result of [cli::cli_alert_info()].
#' @noRd
alert_open_issue <- function() {
  cli::cli_alert_info(paste0(
    "If you think this is a bug, please consider opening an issue at ",
    "{.url https://github.com/rOpenSpain/mapSpain/issues}."
  ))
}
