# cran-comments.md — gerda 0.8.4

## Purpose of this release

A catalog and lookup-table update following the December 2026 GERDA data
release. No exported function changed its signature.

- `gerda_data_list()` lists 58 datasets (was 50): new first-vote files and
  `_proportional` versions of the federal and European municipal files. The
  three `_raked` names of 0.8.3 now load the default file with a warning.
- `party_crosswalk()` gains three PolPaL ID destinations; the internal lookup
  table in `R/sysdata.rda` has 121 rows (was 117).

## Test environments

- Local: macOS 26.6 (arm64), R 4.5.2 — `R CMD check --as-cran`: see below.

## R CMD check results

0 errors | 0 warnings | 0 notes expected on CRAN.

## Network-dependent tests and examples

Tests that exercise `load_gerda_web()` download datasets from GitHub
(<https://github.com/awiedem/german_election_data>) and are guarded with
`skip_on_cran()`, so CRAN check farms do not hit the network. The test that
compares the catalog with every published file is additionally opt-in
(`GERDA_TEST_YEARS=true`).
