#' Map GERDA Party Names to ParlGov Attributes and PolPaL IDs
#'
#' @description
#' Looks up GERDA party names in a crosswalk to ParlGov's `view_party` attributes
#' (2024 release) and to PolPaL party IDs (snapshot of 2026-12-04). The crosswalk has
#' one row per party column of the federal municipality files. If a party name is not
#' found, or the source has no entry for the party, the corresponding output element is
#' `NA`. This function expects GERDA party names (lowercase, underscores); other naming
#' schemes will mostly return `NA`.
#'
#' @details
#' Six party columns hold one party up to an election and a different party from then
#' on: `grune` and `gruene` (Die Gruenen, then Buendnis 90/Die Gruenen from 1994),
#' `die_linke` and `linke_pds` (PDS, then Die Linke from 2009), and `graue` and
#' `die_grauen` (Die Grauen - Graue Panther, then Die Grauen - Fuer alle Generationen
#' from 2017). For these, `polpal_id` is the party of the column's latest election,
#' `polpal_id_earlier` the party before, and `polpal_id_since` the first federal
#' election year of `polpal_id`. The PolPaL ID for a given election year is
#' `ifelse(!is.na(polpal_id_since) & election_year < polpal_id_since,
#' polpal_id_earlier, polpal_id)`. The rule uses the year only: in 1990, `gruene` in
#' the unharmonized and harmonized federal files holds the East German list
#' Buendnis 90/Gruene (`b90_gr`, PolPaL 865) in East German municipalities, and both
#' Green lists in Berlin, which is a single row.
#' The ParlGov attributes of `graue` and `die_grauen` describe the Graue Panther and
#' do not apply to the 2017 and 2021 votes.
#'
#' Many smaller parties, and the newer parties BSW and WerteUnion, are not in
#' ParlGov. For these, the name destinations are filled where known, but every
#' ParlGov attribute (party family, ideology scales, identifiers) is `NA`. ParlGov
#' values were last refreshed on 2026-11-06.
#'
#' @param party_gerda A character vector containing the GERDA party names to be converted.
#' @param destination A single string naming the target column. Available destinations:
#'   \itemize{
#'     \item \strong{Names}: `party_name`, `party_name_ascii`, `party_name_short`, `party_name_english`
#'     \item \strong{Party family}: `family_name`, `family_name_short`
#'     \item \strong{Ideology scales (ParlGov)}: `left_right`, `state_market`, `liberty_authority`, `eu_anti_pro`
#'     \item \strong{IDs in other datasets, as recorded by ParlGov}: `cmp`, `euprofiler`, `ees`, `castles_mair`, `huber_inglehart`, `ray`, `benoit_laver`, `chess`
#'     \item \strong{ParlGov IDs}: `country_id`, `party_id`, `family_id`
#'     \item \strong{PolPaL}: `polpal_id`, `polpal_id_earlier`, `polpal_id_since`
#'   }
#' @return A vector of the same length as `party_gerda` with the mapped values.
#' @source
#' ParlGov: Doering, H., C. Huber and P. Manow (2024). ParlGov 2024 Release. Harvard
#' Dataverse. \doi{10.7910/DVN/2VZ5ZC}.
#'
#' PolPaL: Bederke, P. and L. Kaftan (2026). PolPaL - Political Party Links, snapshot
#' of 2026-12-04. <https://polpal.org>. Licensed under the Open Data Commons
#' Attribution License (ODC-By 1.0): cite PolPaL when you use the `polpal_*`
#' destinations.
#' @export
#' @examples
#' party_crosswalk(c("cdu", "spd", "linke_pds", NA), "left_right")
#' party_crosswalk(c("cdu", "afd"), "family_name_short")
#' party_crosswalk(c("cdu", "grune", "dkp"), "polpal_id")
#'
party_crosswalk <- function(party_gerda, destination) {
    lt <- lookup_table
    available <- setdiff(colnames(lt), "party_gerda")

    # Length of destination must be 1
    if (length(destination) != 1) {
        stop("destination must be a single character string. Available destinations: ",
             paste(available, collapse = ", "))
    }

    # Check if destination is a column name of lt
    if (!destination %in% colnames(lt)) {
        stop("'", destination, "' is not a valid destination. Available destinations: ",
             paste(available, collapse = ", "))
    }

    # Check if party_gerda is a character vector
    if (!is.character(party_gerda)) {
        stop("party_gerda must be a character vector")
    }

    # Determine the type of NA to use based on the destination column
    na_value <- if (is.numeric(lt[[destination]])) NA_real_ else NA_character_

    # Match party_gerda values with lookup table and return corresponding destination values
    lookup_result <- lt[[destination]][match(party_gerda, lt$party_gerda)]

    # Replace any NA results with the appropriate NA type
    lookup_result[is.na(lookup_result)] <- na_value

    return(lookup_result)
}
