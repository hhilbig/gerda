# To do: correct the year ranges in the dataset catalog

Written 2026-11-06. Not started.

## Problem

`gerda_data_list()` reports year ranges for several datasets that are shorter than what the files contain. A user who checks the list first concludes, for example, that there is no county-level federal data for 2025 and no state election data after 2019. The data loads correctly; only the catalog metadata (`year_min`, `year_max` and the year range written into each `description`) is wrong. The CRAN release 0.8.1 has the same values, so users of the released package see them.

The ranges live in `R/gerda_catalog.R`, one `ds(...)` call per dataset.

## Datasets to correct

The "Correct" column is the Years column of the Data page on german-elections.com (`election-data.md` in the website repo). For the three marked "checked", the files themselves were read on 2026-11-06 and agree with the Data page. The others still need that check before release.

| Dataset | Catalog now | Correct | Checked against file |
|---|---|---|---|
| `federal_cty_unharm` | 1953–2021 | 1953–2025 | yes |
| `federal_cty_harm` | 1990–2021 | 1990–2025 | yes |
| `state_unharm` | 2006–2019 | 1946–2026 | no |
| `state_harm_21`, `state_harm_23`, `state_harm_25` | NA | 1990–2026 | no |
| `municipal_unharm` | 1984–2026 | 1969–2026 | yes |
| `european_muni_unharm`, `european_muni_harm` | NA | 2009–2024 | no |
| `county_elec_unharm` | NA | 1948–2026 | no |
| `county_elec_harm_21_cty` | NA | 1990–2026 | no |
| `county_elec_harm_21_muni` | NA | 1991–2026 | no |
| `mayoral_unharm`, `mayoral_harm`, `mayoral_candidates`, `mayor_panel`, `mayor_panel_harm`, `mayor_panel_annual`, `mayor_panel_annual_harm` | NA | 1945–2026 | no |

`state_harm` (no suffix) also says 2006–2019 but has no row on the Data page. Decide whether it is still published before changing it.

## Steps

1. For each dataset above, read the file's minimum and maximum `election_year` and confirm the Data page value.
2. Update `year_min`, `year_max` and the year range in `description` in `R/gerda_catalog.R`.
3. Add an offline test to `tests/testthat/test-gerda_catalog.R` that fixes the expected ranges for these datasets, plus an online test (skipped on CRAN) that compares each dataset's catalog years with its file.
4. Add a NEWS.md entry, run `devtools::test()` and `devtools::check()`, and submit a patch release to CRAN.
