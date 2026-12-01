# cran-comments.md — gerda 0.8.3

## Purpose of this release

A catalog update. No exported function changed its signature or behaviour.

- The dataset catalog returned by `gerda_data_list()` gains three federal
  municipal-level datasets that use an alternative allocation of joint mail-in
  votes (`federal_muni_unharm_raked`, `federal_muni_harm_21_raked`,
  `federal_muni_harm_25_raked`). The catalog now lists 50 datasets.
- The agent-workflow vignette's catalog filter excludes the new files so that
  it still selects a single default dataset.

## Test environments

- Local: macOS 26.6 (arm64), R 4.5.2 — `R CMD check --as-cran`: 0 errors,
  0 warnings, 1 note (local HTML Tidy too old to validate the HTML manual; a
  property of the check machine, not the package).

## R CMD check results

0 errors | 0 warnings | 0 notes expected on CRAN. The CRAN incoming
feasibility check passes locally.

## Network-dependent tests and examples

Tests that exercise `load_gerda_web()` download datasets from GitHub
(<https://github.com/awiedem/german_election_data>) and are guarded with
`skip_on_cran()`, so CRAN check farms do not hit the network. A new test that
compares the catalog with every published file is additionally opt-in
(`GERDA_TEST_YEARS=true`). Parameter-validation, fuzzy-matching,
catalog-structure, cache-helper, join diagnostic, and party-crosswalk tests run
on CRAN and use a temporary `R_USER_CACHE_DIR`. Every example that calls
`load_gerda_web()` is wrapped in `\dontrun{}`, so checking the package makes no
network requests and writes nothing outside `tempdir()`.

## Reverse dependencies

No reverse dependencies on CRAN. Confirmed on 2026-12-01:

```r
tools::package_dependencies("gerda", reverse = TRUE,
                            db = available.packages())$gerda
#> character(0)
```

## Contact

Maintainer: Hanno Hilbig <hhilbig@ucdavis.edu>
