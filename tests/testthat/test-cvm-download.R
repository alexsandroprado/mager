
test_that("avisa uma vez quando a DFP pedida ainda está incompleta", {
  rm(list = ls(MAGER:::avisos_dfp), envir = MAGER:::avisos_dfp)
  hoje <- as.Date("2026-03-15")
  expect_message(MAGER:::avisar_dfp_incompleta(2023:2026, hoje), "2025 e 2026")
  expect_silent(MAGER:::avisar_dfp_incompleta(2025:2026, hoje))
  expect_silent(MAGER:::avisar_dfp_incompleta(2014:2024, as.Date("2026-12-05")))
  rm(list = ls(MAGER:::avisos_dfp), envir = MAGER:::avisos_dfp)
  expect_message(MAGER:::avisar_dfp_incompleta(2025:2026, as.Date("2026-12-05")), "DFP de 2026 ainda")
  rm(list = ls(MAGER:::avisos_dfp), envir = MAGER:::avisos_dfp)
})
