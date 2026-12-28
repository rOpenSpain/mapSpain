#' Convert and translate Spanish subdivision names and codes
#'
#' @description
#' Convert Spanish subdivision names or identifiers among coding schemes such
#' as NUTS, ISO 3166-2 and province codes. The function can also return
#' human-readable names.
#'
#' @details
#' This function uses internal dictionaries together with \CRANpkg{countrycode}
#' to map between schemes. When `origin` and `destination` are both `"text"`,
#' the function returns normalized names. For example, `"Ciudad de Ceuta"`
#' becomes `"Ceuta"`. Mixing names from different administrative levels, such
#' as a province and an Autonomous Community, may produce `NA` values.
#'
#' @param sourcevar Character string. Vector that contains the codes or names
#'   to be converted.
#' @param origin,destination Character string. Coding scheme of origin and
#'   destination. One of `"text"`, `"nuts"`, `"iso2"`, `"codauto"` or `"cpro"`.
#'
#' @return
#'
#' `esp_dict_region_code()` returns a character vector with converted
#' subdivision identifiers or names. If a value cannot be matched, the
#' corresponding element will be `NA` and a warning is emitted via
#' [cli::cli_warn()].
#'
#' @seealso
#' - [countrycode::countrycode()] converts country codes and names.
#' - [esp_codelist] documents the supported Spanish subdivision codes.
#'
#' @family dictionary
#' @rdname esp_dict
#' @name esp_dict_region_code
#' @encoding UTF-8
#' @export
#'
#' @examples
#' vals <- c("Errioxa", "Coruna", "Gerona", "Madrid")
#'
#' esp_dict_region_code(vals)
#' esp_dict_region_code(vals, destination = "nuts")
#' esp_dict_region_code(vals, destination = "cpro")
#' esp_dict_region_code(vals, destination = "iso2")
#'
#' # Convert ISO 3166-2 subdivision codes to other codes.
#'
#' iso2vals <- c("ES-M", "ES-S", "ES-SG")
#' esp_dict_region_code(iso2vals, origin = "iso2")
#' esp_dict_region_code(iso2vals,
#'   origin = "iso2",
#'   destination = "nuts"
#' )
#' esp_dict_region_code(iso2vals,
#'   origin = "iso2",
#'   destination = "cpro"
#' )
#'
#' # Mixing levels.
#' valsmix <- c("Centro", "Andalucia", "Seville", "Menorca")
#' esp_dict_region_code(valsmix, destination = "nuts")
#'
#' esp_dict_region_code(valsmix, destination = "codauto")
#' esp_dict_region_code(valsmix, destination = "iso2")
#'
esp_dict_region_code <- function(
  sourcevar,
  origin = "text",
  destination = "text"
) {
  validvars <- c("text", "nuts", "iso2", "codauto", "cpro")
  origin <- match_arg_pretty(origin, validvars)
  destination <- match_arg_pretty(destination, validvars)

  sourcevar <- normalize_region_sourcevar(sourcevar)
  initsourcevar <- sourcevar

  if (origin == destination && origin == "text") {
    make_msg(
      "info",
      TRUE,
      paste0(
        "No conversion performed because {.arg origin} and ",
        "{.arg destination} are both {.str ",
        origin,
        "}."
      )
    )
    return(initsourcevar)
  }

  if (origin == "text") {
    sourcevar <- text_to_nuts_sourcevar(sourcevar, initsourcevar, destination)
    origin <- "nuts"
  }

  if (destination == "text") {
    out <- region_code_to_text(sourcevar, origin)
  } else {
    out <- region_code_to_code(sourcevar, origin, destination)
  }

  sanitize_region_code_output(out, sourcevar, initsourcevar, destination)
}

#' Normalize common variants of Spanish region names
#'
#' @param sourcevar Region names or codes.
#'
#' @return Names with city prefixes removed and abbreviations expanded.
#' @noRd
normalize_region_sourcevar <- function(sourcevar) {
  sourcevar <- gsub("Ciudad de ceuta", "Ceuta", sourcevar, ignore.case = TRUE)
  sourcevar <- gsub(
    "Ciudad de melilla",
    "Melilla",
    sourcevar,
    ignore.case = TRUE
  )
  sourcevar <- gsub("sta. cruz", "Santa Cruz", sourcevar, ignore.case = TRUE)
  gsub("sta cruz", "Santa Cruz", sourcevar, ignore.case = TRUE)
}

#' Index regional names by dictionary key
#'
#' @return A table of unique keys and names.
#' @noRd
get_region_names_dict <- function() {
  dict <- names_full
  unique(dict[grep("name", dict$variable, fixed = TRUE), c("key", "value")])
}

#' Match region names to NUTS codes for further conversion
#'
#' @param sourcevar Normalized names.
#' @param initsourcevar Original values for unmatched names.
#' @param destination Target coding scheme.
#'
#' @return NUTS codes with unmatched inputs restored.
#' @noRd
text_to_nuts_sourcevar <- function(sourcevar, initsourcevar, destination) {
  sourcevar <- countrycode::countrycode(
    tolower(sourcevar),
    origin = "value",
    destination = "key",
    custom_dict = get_region_names_dict(),
    nomatch = "NOMATCH"
  )

  sourcevar <- countrycode::countrycode(
    sourcevar,
    origin = "key",
    destination = "nuts",
    custom_dict = get_master_nuts_nm(),
    nomatch = "NOMATCH"
  )

  sourcevar[sourcevar == "NOMATCH"] <- initsourcevar[sourcevar == "NOMATCH"]

  sourcevar[sourcevar == "ES3"] <- "ES30"
  sourcevar[sourcevar == "ES7"] <- "ES70"

  if (destination == "iso2") {
    sourcevar[sourcevar == "ES64"] <- "ES640"
    sourcevar[sourcevar == "ES63"] <- "ES630"
  }

  if (destination == "cpro") {
    nchar <- nchar(sourcevar)
    sourcevar[nchar == 4] <- paste0(sourcevar[nchar == 4], "0")
  }

  sourcevar
}

#' Look up region names via NUTS identifiers
#'
#' @param sourcevar Regional codes.
#' @param origin Source coding scheme.
#'
#' @return Region names with `"NOMATCH"` for unknown codes.
#' @noRd
region_code_to_text <- function(sourcevar, origin) {
  sourcevar <- countrycode::countrycode(
    sourcevar,
    origin,
    "nuts",
    custom_dict = get_master_codes(),
    nomatch = "NOMATCH"
  )

  dict_nutsall <- sf::st_drop_geometry(mapSpain::esp_nuts_2024)

  countrycode::countrycode(
    sourcevar,
    "NUTS_ID",
    "NUTS_NAME",
    custom_dict = dict_nutsall,
    nomatch = "NOMATCH"
  )
}

#' Convert between regional coding schemes
#'
#' @param sourcevar Regional codes.
#' @param origin Source coding scheme.
#' @param destination Target coding scheme.
#'
#' @return Converted codes including special cases for island provinces and
#'   cities.
#' @noRd
region_code_to_code <- function(sourcevar, origin, destination) {
  if (origin == "nuts") {
    sourcevar[sourcevar == "ES64"] <- "ES640"
    sourcevar[sourcevar == "ES63"] <- "ES630"
  }

  if (destination == "codauto") {
    sourcevar[sourcevar == "ES640"] <- "ES64"
    sourcevar[sourcevar == "ES630"] <- "ES63"
  }

  out <- countrycode::countrycode(
    sourcevar,
    origin,
    destination,
    custom_dict = get_master_codes(),
    nomatch = "NOMATCH"
  )

  if (destination == "cpro") {
    out[sourcevar == "ES530"] <- "07"
  }
  if (origin == "iso2" && destination == "codauto") {
    out[sourcevar == "ES-CE"] <- "18"
    out[sourcevar == "ES-ML"] <- "19"
  }

  out
}

#' Report unmatched codes and replace placeholders
#'
#' @param out Conversion results.
#' @param sourcevar Values used for the lookup.
#' @param initsourcevar Original labels for warnings.
#' @param destination Target coding scheme.
#'
#' @return Converted values with `NA` for unmatched inputs.
#' @noRd
sanitize_region_code_output <- function(
  out,
  sourcevar,
  initsourcevar,
  destination
) {
  out[out %in% c("XXXXX", "YYYYY")] <- "NOMATCH"

  if (length(out[out != "NOMATCH"]) != length(sourcevar)) {
    warn_no_match(initsourcevar[out == "NOMATCH"], destination)
  }
  out[out == "NOMATCH"] <- NA

  out
}

#'
#' @param lang Character string. Target language code. Available values are
#'   `"es"` (Spanish), `"en"` (English), `"ca"` (Catalan), `"ga"` (Galician)
#'   and `"eu"` (Basque).
#'
#' @param all Logical. If `TRUE` the function returns all possible translations
#'   for each input as a named list. When `FALSE` (default), a single preferred
#'   translation per input is returned as a character vector.
#'
#' @return
#'
#' `esp_dict_translate()` translates a vector of names from one language to
#' another. If `all = FALSE`, it returns a character vector with the translated
#' name for each element of `sourcevar`. If `all = TRUE`, it returns a named
#' [`list`][base::list] where each element contains all available translations
#' for the corresponding input value.
#'
#' @rdname esp_dict
#' @name esp_dict_translate
#'
#' @export
#'
#' @examples
#' vals <- c("La Rioja", "Sevilla", "Madrid", "Jaen", "Orense", "Baleares")
#'
#' esp_dict_translate(vals)
#' esp_dict_translate(vals, lang = "es")
#' esp_dict_translate(vals, lang = "ca")
#' esp_dict_translate(vals, lang = "eu")
#' esp_dict_translate(vals, lang = "ga")
#'
#' esp_dict_translate(vals, lang = "ga", all = TRUE)
esp_dict_translate <- function(sourcevar, lang = "en", all = FALSE) {
  avlang <- c("es", "en", "ca", "ga", "eu")
  lang <- match_arg_pretty(lang, avlang)

  dict <- prepare_translation_dict()
  tokeys <- translate_source_to_keys(sourcevar, dict)

  if (any(tokeys == "NOMATCH")) {
    warn_no_match(sourcevar[tokeys == "NOMATCH"])
  }

  dict_tolang <- translation_lang_dict(dict, lang)
  namestrans <- translate_keys_to_lang(tokeys, dict_tolang, all)

  format_translation_output(namestrans, sourcevar, all)
}

#' Set the priority of regional name sources
#'
#' @return The translation dictionary with sortable source labels.
#' @noRd
prepare_translation_dict <- function() {
  dict <- names_full
  dict$variable <- gsub("prov", "a_prov", dict$variable, fixed = TRUE)
  dict$variable <- gsub("ccaa", "b_ccaa", dict$variable, fixed = TRUE)
  dict$variable <- gsub("nuts", "c_nuts", dict$variable, fixed = TRUE)
  dict
}

#' Match names to translation keys
#'
#' @param sourcevar Names to look up.
#' @param dict Regional translation dictionary.
#'
#' @return A vector of keys with `"NOMATCH"` for unknown names.
#' @noRd
translate_source_to_keys <- function(sourcevar, dict) {
  names_dict <- unique(dict[
    grep("name", dict$variable, fixed = TRUE),
    c("key", "value")
  ])

  countrycode::countrycode(
    tolower(sourcevar),
    origin = "value",
    destination = "key",
    custom_dict = names_dict,
    nomatch = "NOMATCH"
  )
}

#' Prioritize short names in the requested language
#'
#' @param dict Regional translation dictionary.
#' @param lang Target language code.
#'
#' @return A table of keys and names in preference order.
#' @noRd
translation_lang_dict <- function(dict, lang) {
  dict_tolang <- unique(dict[grep(paste0("name.", lang), dict$variable), ])
  shrt <- grep("short", dict_tolang$variable, fixed = TRUE)
  dict_tolang[shrt, ]$variable <- paste0("aa", dict_tolang[shrt, ]$variable)

  unique(dict_tolang[order(dict_tolang$variable), c("key", "value")])
}

#' Look up translations for each key
#'
#' @param tokeys Dictionary keys.
#' @param dict_tolang Names in the target language.
#' @param all Whether to keep every translation.
#'
#' @return A list of translations with `NA` for unmatched keys.
#' @noRd
translate_keys_to_lang <- function(tokeys, dict_tolang, all) {
  lapply(seq_along(tokeys), function(x) {
    if (tokeys[x] == "NOMATCH") {
      return(NA)
    }

    all_trans <- dict_tolang[dict_tolang$key == tokeys[x], "value"]
    all_trans <- unlist(all_trans)
    if (isFALSE(all)) {
      all_trans <- all_trans[1]
    }
    unname(all_trans)
  })
}

#' Format translations for the requested output mode
#'
#' @param namestrans Translations grouped by input.
#' @param sourcevar Original names used as list labels.
#' @param all Whether to keep every translation.
#'
#' @return A named list of alternatives or a vector of preferred names.
#' @noRd
format_translation_output <- function(namestrans, sourcevar, all) {
  if (all) {
    names(namestrans) <- sourcevar
    return(namestrans)
  }

  unlist(namestrans)
}
