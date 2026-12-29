## Submission

This is a new submission. MAGER ("Mensuração e Análise do Gerenciamento de
Resultados", i.e. measurement and analysis of earnings management) downloads
the annual financial statements that Brazilian listed companies file with the
Brazilian securities regulator (CVM) and estimates the discretionary accrual
models used in the earnings management literature.

## Test environments

* Local: Ubuntu 24.04, R 4.3.3 (`R CMD check --as-cran`, with `--run-donttest`).
* GitHub Actions:
  * Windows Server 2025, R 4.6.2 (release);
  * macOS 26 (arm64), R 4.6.2 (release);
  * Ubuntu 26.04, R 4.6.2 (release), R 4.5.3 (oldrel-1) and R-devel
    (4.7.0 development version).

## R CMD check results

0 errors | 0 warnings | 1 note

* "New submission".

The incoming checks may also list "possibly misspelled words" in the
DESCRIPTION: the package documentation is written in Portuguese and the
DESCRIPTION declares `Language: pt-BR`. Acronyms used in the DESCRIPTION:
CVM (Comissão de Valores Mobiliários, the Brazilian securities and exchange
commission) and DFP (Demonstrações Financeiras Padronizadas, the standardized
annual financial statements filed with the CVM).

## Notes for the reviewers

* Internet access: the functions that download data use the CVM open data
  portal (https://dados.cvm.gov.br). Downloads write to a temporary file and
  only replace the local copy when they succeed; on failure the functions give
  a warning or an informative error and keep the previous copy. Tests that
  need the internet are skipped on CRAN.
* Examples wrapped in `\dontrun{}` build panels from the full CVM files
  (each annual file has 9 to 14 MB, about 140 MB for 2014 to 2025, and
  processing takes several minutes), so they are not run. The small download
  of the company register (about 1.5 MB, to `tempdir()`) is in `\donttest{}`.
  All other examples run on simulated data shipped with the package and write
  only to `tempdir()`.
* Cache: by default, downloaded files are stored in
  `tools::R_user_dir("MAGER", "cache")` so that they are not downloaded again
  in every session. Outdated files are replaced (not accumulated),
  `cvm_limpar_cache()` removes them, `cvm_fontes()` lists them with their
  sizes, and `options(MAGER.pasta = tempdir())` keeps everything in the
  session's temporary directory. Nothing is written outside this folder,
  `tempdir()` or a path given explicitly by the user.
