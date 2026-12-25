# cran-comments.md — gerda 0.8.5

## Purpose of this release

A catalog, lookup-table and documentation update following the December 2026
GERDA data releases. CRAN has 0.8.3; 0.8.4 was released on GitHub only, so this
submission contains the changes of both versions. No exported function changed
its signature.

- `gerda_data_list()` lists 59 datasets (was 50): new first-vote files,
  `_proportional` versions of the federal and European municipal files, and
  the lists of the Bayern 2020 council elections. Year ranges are corrected. The
  three `_raked` names of 0.8.3 now load the default file with a warning.
- `party_crosswalk()` gains three PolPaL ID destinations; the internal lookup
  table in `R/sysdata.rda` has 121 rows (was 117).
- `?load_gerda_web` states the correct denominator of federal vote shares.
- `add_gerda_census()` now merges county files whose 8-digit `ags` codes end in
  `000` at the county level; before, most of their rows got missing values.

## Test environments

- Local: macOS 26.6.2 (arm64), R 4.5.2 — `R CMD check --as-cran`, 2026-12-25.

## R CMD check results

0 errors | 0 warnings | 1 note

- "checking HTML version of manual": validation was skipped because the local
  HTML Tidy is too old. This concerns the local machine, not the package.

## Network-dependent tests and examples

Tests that exercise `load_gerda_web()` download datasets from GitHub
(<https://github.com/awiedem/german_election_data>) and are guarded with
`skip_on_cran()`, so CRAN check farms do not hit the network. The test that
compares the catalog with every published file is additionally opt-in
(`GERDA_TEST_YEARS=true`).
