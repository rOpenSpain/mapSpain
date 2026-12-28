#' Convert region names and codes to NUTS identifiers
#'
#' @param region Region names, NUTS codes or ISO 3166-2 codes.
#'
#' @return Sorted unique NUTS codes or `NULL` if no valid inputs remain.
#' @noRd
convert_to_nuts <- function(region) {
  clean_region <- clean_region_arg(region)
  if (is.null(clean_region)) {
    cli::cli_warn(
      "Empty {.arg region}. No NUTS codes found. Returning {.code NULL}."
    )
    return(NULL)
  }

  code_type <- detect_region_code_type(clean_region, iso = TRUE)
  nuts_id <- rep(NA, length(clean_region))

  for (i in seq_along(clean_region)) {
    code <- clean_region[i]
    type <- code_type[i]
    if (type == "nuts") {
      nuts_id[i] <- code
      next
    }

    suppressWarnings(nuts_id[i] <- esp_dict_region_code(code, type, "nuts"))
  }
  if (all(is.na(nuts_id))) {
    warn_no_spanish_codes("NUTS", clean_region)
    return(NULL)
  }

  if (anyNA(nuts_id)) {
    warn_no_spanish_codes("NUTS", clean_region[is.na(nuts_id)])
  }

  sort(unique(nuts_id[!is.na(nuts_id)]))
}

#' Expand regions to NUTS 2 codes
#'
#' @param region Region names, NUTS codes, ISO 3166-2 codes or INE codes for
#'   Autonomous Communities and Cities.
#'
#' @return Unique NUTS 2 codes or `NULL` for empty input. If no supplied region
#'   matches, the function raises an error.
#' @noRd
convert_to_nuts_ccaa <- function(region) {
  clean_region <- clean_region_arg(region)
  if (is.null(clean_region)) {
    return(NULL)
  }

  code_type <- detect_region_code_type(clean_region, digit_type = "codauto")
  ccaa_id <- rep(NA, length(clean_region))

  for (i in seq_along(clean_region)) {
    code <- clean_region[i]
    type <- code_type[i]

    if (type == "nuts") {
      ccaa_id[i] <- code
      next
    }

    if (type == "codauto") {
      suppressWarnings(code <- esp_dict_region_code(code, "codauto", "nuts"))
    }

    suppressWarnings(res <- convert_to_nuts(code))
    if (is.null(res)) {
      res <- NA
    }
    ccaa_id[i] <- res
  }

  if (all(is.na(ccaa_id))) {
    abort_no_spanish_codes("Autonomous Communities and Cities", clean_region)
  }

  # Map Ceuta and Melilla to their Autonomous Community or City codes.
  ccaa_id[grep("ES640", ccaa_id, fixed = TRUE)] <- "ES64"
  ccaa_id[grep("ES630", ccaa_id, fixed = TRUE)] <- "ES63"

  novalid <- is.na(ccaa_id) | nchar(ccaa_id) > 4

  if (all(novalid)) {
    abort_no_spanish_codes("Autonomous Communities and Cities", clean_region)
  }

  if (any(novalid)) {
    warn_no_spanish_codes(
      "Autonomous Communities and Cities",
      clean_region[novalid]
    )
  }

  ccaa_id <- ccaa_id[!novalid]

  lev1 <- nchar(ccaa_id) == 3

  if (any(lev1)) {
    dfall <- mapSpain::esp_codelist

    nutslev1 <- dfall[dfall$nuts1.code %in% ccaa_id[lev1], ]$nuts2.code
    ccaa_id <- ccaa_id[!lev1]
    ccaa_id <- unique(c(ccaa_id, nutslev1))
  }

  end <- sort(unique(ccaa_id[!is.na(ccaa_id)]))
  end
}

#' Expand regions to province and island NUTS 3 codes
#'
#' @param region Region names, NUTS codes, ISO 3166-2 codes or INE province
#'   codes.
#'
#' @return Unique NUTS 3 codes or `NULL` for empty input. If no supplied region
#'   matches, the function raises an error.
#' @noRd
convert_to_nuts_prov <- function(region) {
  clean_region <- clean_region_arg(region)
  if (is.null(clean_region)) {
    return(NULL)
  }

  # Handle island cases where NUTS 3 and province codes diverge.
  clean_region[clean_region == "ES-GC"] <- "35"
  clean_region[clean_region == "ES-TF"] <- "38"
  clean_region[clean_region == "ES-PM"] <- "ES53"
  clean_region[clean_region == "ES-IB"] <- "ES53"
  clean_region[clean_region == "07"] <- "ES53"

  code_type <- detect_region_code_type(
    clean_region,
    digit_type = "cpro",
    iso = TRUE
  )
  nuts_cpros <- resolve_island_provinces(clean_region, code_type)

  code_type <- detect_region_code_type(
    nuts_cpros,
    digit_type = "cpro",
    iso = TRUE
  )

  # Build the province-to-NUTS lookup table.
  cpro_to_nuts <- get_prov_to_nuts_df()

  for (i in seq_along(nuts_cpros)) {
    code <- nuts_cpros[i]
    type <- code_type[i]

    if (type == "cpro") {
      cpro_nuts <- countrycode::countrycode(
        code,
        origin = "cpro",
        destination = "nuts",
        custom_dict = cpro_to_nuts,
        nomatch = "NOMATCH"
      )
      nuts_cpros[i] <- cpro_nuts
    } else {
      # Convert to NUTS.
      suppressWarnings(res <- convert_to_nuts(code))
      if (is.null(res)) {
        res <- NA
      }
      nuts_cpros[i] <- res
    }
  }

  if (all(is.na(nuts_cpros))) {
    abort_no_spanish_codes("province", clean_region)
  }

  # Remove island NUTS 3 codes that do not correspond to provinces.
  esp_codes <- mapSpain::esp_codelist
  not_provs <- esp_codes[
    !is.na(esp_codes$nuts3.code) & is.na(esp_codes$nuts.prov.code),
  ]$nuts3.code

  nuts_cpros[nuts_cpros %in% not_provs] <- "NOMATCH"
  nuts_cpros[is.na(nuts_cpros)] <- "NOMATCH"

  nomatch <- nuts_cpros == "NOMATCH"
  if (all(nomatch)) {
    abort_no_spanish_codes("province", clean_region)
  }

  if (any(nomatch)) {
    warn_no_spanish_codes("province", clean_region[nomatch])
  }

  nuts_cpros[nomatch] <- NA

  nuts_cpros <- nuts_cpros[!is.na(nuts_cpros)]

  # Expand GC and TF codes to their constituent NUTS 3 codes.
  if ("ES-TF" %in% nuts_cpros) {
    nuts <- mapSpain::esp_codelist
    vec_codes <- nuts[nuts$iso2.prov.code == "ES-TF", ]$nuts3.code
    nuts_cpros <- c(nuts_cpros[!nuts_cpros == "ES-TF"], vec_codes)
  }
  if ("ES-GC" %in% nuts_cpros) {
    nuts <- mapSpain::esp_codelist
    vec_codes <- nuts[nuts$iso2.prov.code == "ES-GC", ]$nuts3.code
    nuts_cpros <- c(nuts_cpros[!nuts_cpros == "ES-GC"], vec_codes)
  }

  nuts_id <- sort(unique(nuts_cpros))

  lev1 <- nchar(nuts_id) == 3

  if (any(lev1)) {
    dfall <- mapSpain::esp_codelist

    nutslev1 <- dfall[dfall$nuts1.code %in% nuts_id[lev1], ]$nuts3.code
    nuts_id <- nuts_id[!lev1]
    nuts_id <- sort(unique(c(nuts_id, nutslev1)))
  }

  lev2 <- nchar(nuts_id) == 4

  if (any(lev2)) {
    dfall <- mapSpain::esp_codelist

    nutslev2 <- dfall[dfall$nuts2.code %in% nuts_id[lev2], ]$nuts3.code
    nuts_id <- nuts_id[!lev2]
    nuts_id <- sort(unique(c(nuts_id, nutslev2)))
  }

  nuts_id
}

#' Remove duplicates and missing region identifiers
#'
#' @param region A vector of region names or codes.
#'
#' @return Distinct nonmissing identifiers or `NULL` for empty input.
#' @noRd
clean_region_arg <- function(region) {
  clean_region <- unique(ensure_null(region))
  if (is.null(clean_region)) {
    return(NULL)
  }

  clean_region[!is.na(clean_region)]
}

#' Classify region identifiers before conversion
#'
#' @param region Region names or codes.
#' @param digit_type Label for values starting with a digit.
#' @param iso Whether to recognize codes starting with `ES-`.
#'
#' @return One code type per input, defaulting to `"text"`.
#' @noRd
detect_region_code_type <- function(region, digit_type = NULL, iso = FALSE) {
  code_type <- rep("text", length(region))

  if (!is.null(digit_type)) {
    code_type[grepl("^[[:digit:]]", region)] <- digit_type
  }
  if (iso) {
    code_type[grepl("^ES-", region)] <- "iso2"
  }

  code_type[region %in% get_all_nuts_codes()] <- "nuts"
  code_type
}

#' Map province codes to NUTS and ISO 3166-2 codes
#'
#' @return A table of province codes with ISO codes as a fallback for missing
#'   NUTS codes.
#' @noRd
get_prov_to_nuts_df <- function() {
  df <- mapSpain::esp_codelist
  l3 <- unique(df[, c("iso2.prov.code", "cpro", "nuts.prov.code")])
  names(l3) <- c("iso2", "cpro", "nuts")
  rownames(l3) <- NULL
  l3 <- l3[order(l3$cpro, l3$nuts), c("cpro", "nuts", "iso2")]
  l3$nuts <- ifelse(is.na(l3$nuts), l3$iso2, l3$nuts)
  l3 <- l3[!is.na(l3$nuts), ]

  l3
}

#' List Spanish NUTS identifiers at levels 1 to 3
#'
#' @return A sorted vector of distinct codes.
#' @noRd
get_all_nuts_codes <- function() {
  df <- mapSpain::esp_codelist

  nuts <- c(df$nuts1.code, df$nuts2.code, df$nuts3.code)
  allcodes <- unique(sort(nuts[!is.na(nuts)]))

  allcodes
}

#' Resolve island province names before expanding NUTS codes
#'
#' @param clean_region Distinct region identifiers.
#' @param code_type Detected type of each identifier.
#'
#' @return Region identifiers with recognized island names replaced by codes.
#' @noRd
resolve_island_provinces <- function(clean_region, code_type) {
  nuts_cpros <- clean_region

  # Convert text to CPRO to check the Canary Islands and Balearic Islands.
  for (i in seq_along(clean_region)) {
    code <- nuts_cpros[i]
    type <- code_type[i]

    # Convert Canary Islands and Balearic Islands names to province codes.
    if (type == "text") {
      suppressWarnings(name_es <- esp_dict_translate(code, "es"))

      if (is.na(name_es)) {
        nuts_cpros[i] <- NA
        next
      }
      if (name_es == "Las Palmas") {
        nuts_cpros[i] <- "35"
        next
      }
      if (name_es == "Santa Cruz de Tenerife") {
        nuts_cpros[i] <- "38"
        next
      }
      if (name_es == "Baleares") {
        nuts_cpros[i] <- "ES53"
        next
      }
    }
  }
  nuts_cpros
}
