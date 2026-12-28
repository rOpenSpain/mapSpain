#' Check access to SIANE data resources
#'
#' @description
#' Check access to a sample SIANE file. The function skips the request when
#' offline or when the session is treated as a CRAN check.
#'
#' @return `TRUE` if the request succeeds or `FALSE` if it is skipped or the
#'   server returns an HTTP error.
#'
#' @seealso [giscoR::gisco_check_access()].
#'
#' @keywords internal
#' @encoding UTF-8
#' @export
#' @examples
#'
#' esp_check_access()
esp_check_access <- function() {
  if (!is_httr2_online()) {
    return(FALSE)
  }
  if (on_cran()) {
    return(FALSE)
  }

  url <- api_entry_for_checks()
  req <- httr2::request(url)
  req <- httr2::req_timeout(req, esp_timeout())
  req <- httr2::req_url_path_append(req, "dist/se89_3_admin_ccaa_a_y.gpkg")
  req <- httr2::req_error(req, is_error = function(x) {
    FALSE
  })
  req <- httr2::req_method(req, "HEAD")
  resp <- esp_req_perform(req)
  if (httr2::resp_is_error(resp)) {
    FALSE
  } else {
    TRUE
  }
}

#' Decide whether to skip network requests during checks
#'
#' @return A logical value based on `NOT_CRAN` or, if unset, session
#'   interactivity.
#' @noRd
on_cran <- function() {
  env <- Sys.getenv("NOT_CRAN")
  if (identical(env, "")) {
    !interactive()
  } else {
    !isTRUE(as.logical(env))
  }
}

#' Check connectivity before requesting SIANE data
#'
#' @return A logical value from [httr2::is_online()].
#' @noRd
is_httr2_online <- function() {
  httr2::is_online()
}

#' Get the base URL for the SIANE access check
#'
#' @return The URL of the SIANE data branch.
#' @noRd
api_entry_for_checks <- function() {
  "https://github.com/rOpenSpain/mapSpain/raw/sianedata/"
}
