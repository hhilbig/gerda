# Tests for the internal catalog (single source of truth) and the structured
# metadata it surfaces through gerda_data_list(). These are all offline.

test_that("gerda_catalog() has the expected shape", {
    cat <- gerda_catalog()
    expect_s3_class(cat, "data.frame")
    expect_equal(nrow(cat), 59)
    expect_setequal(
        colnames(cat),
        c("data_name", "description", "path", "election_type",
          "geographic_level", "year_start", "year_end", "boundary",
          "formats", "candidate_info")
    )
    # Keys and paths are unique and non-empty.
    expect_equal(length(cat$data_name), length(unique(cat$data_name)))
    expect_equal(length(cat$path), length(unique(cat$path)))
    expect_true(all(nchar(cat$data_name) > 0))
    expect_true(all(nchar(cat$path) > 0))
})

test_that("catalog metadata values are in their allowed sets", {
    cat <- gerda_catalog()

    expect_true(all(cat$election_type %in% c(
        "municipal", "state", "federal", "county-kreistag",
        "european", "mayoral", "landrat", "crosswalk", "covariate"
    )))
    expect_true(all(cat$geographic_level %in%
        c("municipality", "county", "wahlkreis", "person")))
    expect_true(all(cat$boundary %in% c(
        "unharmonized", "harmonized", "raw",
        "2021", "2023", "2025", NA_character_
    )))
    expect_true(all(cat$formats %in% c("csv,rds", "rds")))
    expect_type(cat$candidate_info, "logical")
    expect_false(any(is.na(cat$candidate_info)))
})

test_that("year ranges are internally consistent", {
    cat <- gerda_catalog()
    both <- !is.na(cat$year_start) & !is.na(cat$year_end)
    expect_true(all(cat$year_start[both] <= cat$year_end[both]))
    # Years, where present, are plausible German-election years (Landrat
    # elections reach back to 1945).
    yrs <- c(cat$year_start[!is.na(cat$year_start)], cat$year_end[!is.na(cat$year_end)])
    expect_true(all(yrs >= 1945 & yrs <= 2030))
})

test_that("RDS-only datasets are flagged as rds-only", {
    cat <- gerda_catalog()
    rds_only <- c(
        "crosswalk_ags_2023_to_2025",
        "crosswalk_ags_2023_24_to_2025",
        "crosswalk_ags_2024_to_2025"
    )
    expect_equal(cat$formats[cat$data_name %in% rds_only], rep("rds", 3))
    # Everything else offers both formats.
    expect_true(all(cat$formats[!cat$data_name %in% rds_only] == "csv,rds"))
})

test_that("candidate_info flags the person-level candidate datasets", {
    cat <- gerda_catalog()
    expect_setequal(
        cat$data_name[cat$candidate_info],
        c("mayoral_candidates", "mayor_panel", "mayor_panel_harm",
          "mayor_panel_annual", "mayor_panel_annual_harm", "landrat_candidates")
    )
})

test_that("gerda_data_list() exposes structured metadata columns", {
    dl <- gerda_data_list(print_table = FALSE)
    # data_name/description remain the first two columns (back-compat).
    expect_equal(colnames(dl)[1:2], c("data_name", "description"))
    expect_true(all(c(
        "election_type", "geographic_level", "year_start", "year_end",
        "boundary", "formats", "candidate_info"
    ) %in% colnames(dl)))
    # The internal-only `path` column is not surfaced to users.
    expect_false("path" %in% colnames(dl))
})

test_that("catalog year ranges match the files (pinned 2026-12-25)", {
    # Ranges read from each file's election_year on 2026-12-25, without rows that
    # have no geographic code (state_harm has 54 empty ones). Update this
    # table, and the matching description text, when upstream coverage changes.
    expected <- list(
        municipal_unharm = c(1969, 2026), municipal_harm = c(1990, 2026),
        municipal_harm_25 = c(1969, 2026),
        state_unharm = c(1946, 2026), state_harm = c(1990, 2020),
        state_harm_21 = c(1946, 2026), state_harm_23 = c(1946, 2026),
        state_harm_25 = c(1946, 2026),
        federal_cty_unharm = c(1953, 2025), federal_cty_harm = c(1990, 2025),
        county_elec_unharm = c(1948, 2026), county_elec_harm_21_cty = c(1990, 2026),
        county_elec_harm_21_muni = c(1990, 2026),
        european_muni_unharm = c(2009, 2024), european_muni_harm = c(2009, 2024),
        mayoral_unharm = c(1945, 2026), mayoral_harm = c(1945, 2026),
        mayoral_candidates = c(1945, 2026), mayor_panel = c(1945, 2026),
        mayor_panel_harm = c(1945, 2026), mayor_panel_annual = c(1945, 2026),
        mayor_panel_annual_harm = c(1945, 2026)
    )
    cat <- gerda_catalog()
    for (nm in names(expected)) {
        row <- cat[cat$data_name == nm, ]
        expect_equal(c(row$year_start, row$year_end), as.integer(expected[[nm]]),
                     label = nm)
        # The description states the same range.
        expect_true(grepl(paste0(expected[[nm]][1], "-", expected[[nm]][2]),
                          row$description, fixed = TRUE), label = nm)
    }
})

test_that("municipal_lists_unharm is cataloged as Bayern 2020 only", {
    cat <- gerda_catalog()
    row <- cat[cat$data_name == "municipal_lists_unharm", ]
    expect_equal(nrow(row), 1)
    expect_equal(row$path, "municipal_elections/final/municipal_lists_unharm")
    expect_equal(c(row$year_start, row$year_end), c(2020L, 2020L))
    expect_equal(row$boundary, "unharmonized")
    expect_equal(row$formats, "csv,rds")
    expect_match(row$description, "2020", fixed = TRUE)
    expect_match(row$description, "Bayern", fixed = TRUE)
})

test_that("year ranges in descriptions agree with year_start/year_end", {
    cat <- gerda_catalog()
    both <- !is.na(cat$year_start) & !is.na(cat$year_end) &
        cat$year_start != cat$year_end
    span <- paste0(cat$year_start[both], "-", cat$year_end[both])
    expect_true(all(mapply(grepl, span, cat$description[both], fixed = TRUE)),
                info = paste(cat$data_name[both][!mapply(grepl, span,
                             cat$description[both], fixed = TRUE)], collapse = ", "))
})

test_that("catalog year ranges match the published files", {
    skip_on_cran()
    skip_if_offline()
    skip_if_not(identical(Sys.getenv("GERDA_TEST_YEARS"), "true"),
                "Set GERDA_TEST_YEARS=true to download every dataset (~200 MB).")
    cat <- gerda_catalog()
    cat <- cat[!is.na(cat$year_start) & !is.na(cat$year_end), ]
    for (i in seq_len(nrow(cat))) {
        d <- load_gerda_web(cat$data_name[i], file_format = "rds", on_error = "stop")
        ycol <- intersect(c("election_year", "year"), names(d))[1]
        if (is.na(ycol)) next
        # Rows without a geographic code hold no results.
        id <- intersect(c("ags", "county_code", "county", "wkr_nr"), names(d))[1]
        if (!is.na(id)) d <- d[!is.na(d[[id]]), ]
        yrs <- range(as.integer(d[[ycol]]), na.rm = TRUE)
        expect_equal(yrs, c(cat$year_start[i], cat$year_end[i]),
                     label = cat$data_name[i])
    }
})
