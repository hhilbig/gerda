test_that("gerda_census returns a data frame with expected structure", {
  census <- gerda_census()

  expect_s3_class(census, "data.frame")
  expect_gt(nrow(census), 0)
  expect_true("ags" %in% names(census))
  expect_true("population_census22" %in% names(census))
  expect_true("share_migration_bg_census22" %in% names(census))
  expect_true("share_50to59_census22" %in% names(census))
  expect_true("share_60plus_census22" %in% names(census))
  expect_false("share_50to64_census22" %in% names(census))
  expect_false("share_65plus_census22" %in% names(census))
  expect_true("avg_household_size_census22" %in% names(census))
  expect_true("vacancy_rate_census22" %in% names(census))
})

test_that("gerda_census_codebook returns a data frame with expected structure", {
  codebook <- gerda_census_codebook()

  expect_s3_class(codebook, "data.frame")
  expect_gt(nrow(codebook), 0)
  expect_true(all(c("variable", "label", "unit", "source") %in% names(codebook)))

  # All census data variables should be documented
  census <- gerda_census()
  census_vars <- names(census)
  documented_vars <- codebook$variable
  expect_setequal(census_vars, documented_vars)

  age_rows <- codebook[match(
    c("share_50to59_census22", "share_60plus_census22"),
    codebook$variable
  ), ]
  expect_equal(
    age_rows$label,
    c("Share of population aged 50-59", "Share of population aged 60+")
  )
})

test_that("add_gerda_census validates input", {
  expect_error(add_gerda_census("not a data frame"), "must be a data frame")

  # Missing required columns
  bad_data <- data.frame(x = 1:3)
  expect_error(add_gerda_census(bad_data), "must contain either")
})

test_that("add_gerda_census works with municipality-level data", {
  census <- gerda_census()
  sample_ags <- head(census$ags, 5)

  # Create mock municipal election data
  muni_data <- data.frame(
    ags = sample_ags,
    election_year = 2021,
    votes = c(100, 200, 150, 300, 250),
    stringsAsFactors = FALSE
  )

  result <- add_gerda_census(muni_data)

  # Should keep all original rows
  expect_equal(nrow(result), nrow(muni_data))

  # Should add census columns
  expect_true("population_census22" %in% names(result))
  expect_true("share_migration_bg_census22" %in% names(result))
  expect_true("share_50to59_census22" %in% names(result))
  expect_true("share_60plus_census22" %in% names(result))
  expect_true("vacancy_rate_census22" %in% names(result))

  # Original columns should be preserved
  expect_true("votes" %in% names(result))
  expect_true("election_year" %in% names(result))
})

test_that("add_gerda_census works with county-level data", {
  census <- gerda_census()
  # Get some county codes from census AGS
  sample_counties <- unique(substr(census$ags, 1, 5))[1:3]

  county_data <- data.frame(
    county_code = sample_counties,
    election_year = 2021,
    votes = c(1000, 2000, 1500),
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(add_gerda_census(county_data))

  # Should keep all original rows
  expect_equal(nrow(result), nrow(county_data))

  # Should add aggregated census columns (suffixed with _census22)
  census_cols <- grep("_census22$", names(result), value = TRUE)
  expect_gt(length(census_cols), 0)
  expect_true(all(c("share_50to59_census22", "share_60plus_census22") %in% census_cols))

  # Original columns should be preserved
  expect_true("votes" %in% names(result))
})

test_that("add_gerda_census prefers ags over county_code when both present", {
  census <- gerda_census()
  sample_ags <- head(census$ags, 3)

  both_data <- data.frame(
    ags = sample_ags,
    county_code = substr(sample_ags, 1, 5),
    election_year = 2021,
    stringsAsFactors = FALSE
  )

  # Should use ags and emit a message
  expect_message(add_gerda_census(both_data), "Using 'ags'")
})

test_that("add_gerda_census treats 8-digit county codes as counties", {
  census <- gerda_census()
  counties <- setdiff(
    unique(substr(census$ags, 1, 5)),
    substr(census$ags[endsWith(census$ags, "000")], 1, 5)
  )[1:3]
  city <- census$ags[endsWith(census$ags, "000")][1]
  codes <- c(paste0(counties, "000"), city)

  by_county_code <- suppressMessages(add_gerda_census(
    data.frame(county_code = substr(codes, 1, 5)),
    unmatched = "error"
  ))
  census_cols <- grep("_census22$", names(census), value = TRUE)

  # Only `ags`, as in landrat_unharm
  only_ags <- suppressMessages(add_gerda_census(
    data.frame(ags = codes, election_year = 2021),
    unmatched = "error"
  ))
  expect_equal(only_ags[census_cols], by_county_code[census_cols])
  expect_false("county_code" %in% names(only_ags))
  expect_equal(gerda_join_diagnostics(only_ags)$data_level, "county")

  # `ags` and `county_code`, as in county_elec_harm_21_cty; missing codes stay
  # unmatched
  both <- suppressMessages(add_gerda_census(
    data.frame(ags = c(codes, NA), county_code = c(substr(codes, 1, 5), NA)),
    unmatched = "ignore"
  ))
  expect_equal(both[seq_along(codes), census_cols], by_county_code[census_cols])
  expect_true(is.na(both$population_census22[length(codes) + 1]))
})

test_that("add_gerda_census keeps the municipality merge for independent cities", {
  census <- gerda_census()
  cities <- census$ags[endsWith(census$ags, "000")]
  result <- add_gerda_census(data.frame(ags = cities), unmatched = "error")

  expect_equal(gerda_join_diagnostics(result)$data_level, "municipality")
  expect_equal(result$population_census22,
               census$population_census22[match(cities, census$ags)])

  # One other municipality is enough to rule out a county file
  other <- census$ags[!endsWith(census$ags, "000")][1]
  mixed <- suppressWarnings(
    add_gerda_census(data.frame(ags = c(other, "01051000")))
  )
  expect_equal(gerda_join_diagnostics(mixed)$data_level, "municipality")
})
