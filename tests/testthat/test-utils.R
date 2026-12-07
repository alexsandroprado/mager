test_that("lag_consec não salta anos ausentes", {
  ano <- c(2016L, 2018L, 2019L)
  expect_equal(MAGER:::lag_consec(c(100, 300, 310), ano), c(NA, NA, 300))
  expect_equal(MAGER:::lead_consec(c(100, 300, 310), ano), c(NA, 310, NA))
})

test_that("lag_consec não cruza bases diferentes (consolidado x individual)", {
  ano <- 2018:2020
  fonte <- c("ind", "con", "con")
  expect_equal(MAGER:::lag_consec(c(1, 2, 3), ano, fonte), c(NA, NA, 2))
})

test_that("manter_nivel_mais_alto descarta contas filhas", {
  df <- tibble::tibble(cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"),
                       cd_conta = c("1.01.03", "1.01.03.01", "1.02.01.03"),
                       vl_conta = c(500, 450, 120))
  out <- MAGER:::manter_nivel_mais_alto(df)
  expect_equal(sort(out$cd_conta), c("1.01.03", "1.02.01.03"))
})

test_that("no_exercicio distingue ÚLTIMO e PENÚLTIMO só pelo prefixo", {
  ordem <- c("PENÚLTIMO", "ÚLTIMO")
  expect_equal(MAGER:::no_exercicio(ordem, "ultimo"), c(FALSE, TRUE))
  expect_equal(MAGER:::no_exercicio(ordem, "penultimo"), c(TRUE, FALSE))
})

test_that("winsorizar limita as caudas e p = 0 não altera", {
  x <- c(-100, 1:98, 100)
  w <- MAGER:::winsorizar(x, 0.01)
  expect_true(max(w) < 100 && min(w) > -100)
  expect_identical(MAGER:::winsorizar(x, 0), x)
})

test_that("origem não informada (NA) não bloqueia a defasagem", {
  ano <- 2018:2021
  expect_equal(MAGER:::lag_consec(c(1, 2, 3, 4), ano, c("con", NA, "con", "ind")),
               c(NA, 1, 2, NA))
})

test_that("library(MAGER) mostra a mensagem de boas-vindas", {
  expect_message(MAGER:::.onAttach(NULL, "MAGER"), "Bem-vindo ao MAGER")
  expect_message(MAGER:::.onAttach(NULL, "MAGER"), "citation\\(\"MAGER\"\\)")
})
