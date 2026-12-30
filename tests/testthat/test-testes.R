dados_tst <- gr_dados_exemplo()

test_that("gr_testar_modelos devolve especificação e poder com a estrutura esperada", {
  tst <- suppressMessages(gr_testar_modelos(dados_tst, n_rep = 10, niveis = c(-0.02, 0.10),
                                            semente = 1))
  expect_s3_class(tst, "gr_testes")
  expect_named(tst$especificacao, c("amostra", "modelo", "n_disponivel", "rejeicao_positivo",
                                    "rejeicao_negativo"))
  expect_equal(nrow(tst$especificacao), 9 * 10)
  expect_equal(unique(tst$especificacao$modelo), unname(MAGER:::rotulos_testes))
  expect_true(all(tst$especificacao$amostra[1] == "Aleatória"))
  expect_true(all(tst$especificacao$rejeicao_positivo >= 0 & tst$especificacao$rejeicao_positivo <= 1))
  expect_equal(sort(unique(tst$poder$nivel)), c(-0.02, 0.10))
  # Manipulação de 10% do ativo é detectada na maioria das amostras
  expect_true(all(tst$poder$deteccao[tst$poder$nivel == 0.10] > 0.5))
  expect_output(print(tst), "Especifica")
  arq <- tempfile(fileext = ".xlsx")
  suppressMessages(gr_exportar_resultados(tst, arq))
  expect_equal(readxl::excel_sheets(arq), c("especificacao", "poder"))
  # Os gráficos têm cor e forma para os dez modelos
  skip_if_not_installed("ggplot2")
  for (g in list(gr_grafico(tst), gr_grafico(tst, "especificacao"))) {
    b <- ggplot2::ggplot_build(g)
    expect_false(anyNA(b$data[[length(b$data)]]$colour))
  }
})

test_that("a semente torna os resultados reprodutíveis e independentes dos outros níveis", {
  a <- suppressMessages(gr_testar_modelos(dados_tst, modelos = c("jones", "kothari"), n_rep = 5,
                                          niveis = c(0.02, 0.04), semente = 7))
  b <- suppressMessages(gr_testar_modelos(dados_tst, modelos = c("jones", "kothari"), n_rep = 5,
                                          niveis = 0.04, semente = 7))
  expect_identical(a$especificacao, b$especificacao)
  expect_identical(a$poder[a$poder$nivel == 0.04, ], b$poder)
  expect_equal(unique(a$especificacao$modelo), c("Jones", "Kothari (ROA t)"))
})

test_that("gr_testar_modelos valida argumentos e omite o poder com niveis = NULL", {
  expect_error(gr_testar_modelos(dados_tst, modelos = "mcnichols"))
  expect_error(suppressMessages(gr_testar_modelos(dados_tst, n_amostra = 1e5, niveis = NULL)),
               "n_amostra")
  tst <- suppressMessages(gr_testar_modelos(dados_tst, modelos = "jones", n_rep = 3, niveis = NULL,
                                            estratos = FALSE, semente = 1))
  expect_equal(nrow(tst$poder), 0)
  expect_equal(nrow(tst$especificacao), 1)
  expect_output(print(tst), "Jones")
})

test_that("induzir_manipulacao soma o nível aos accruals, ao ROA e às vendas a prazo", {
  p <- tibble::tibble(ta_esc = c(0, 0), roa = c(0.1, 0.1), roa2 = c(0.01, 0.01),
                      drec_esc = 0, dcr_esc = 0, rec_esc = 1)
  m <- MAGER:::induzir_manipulacao(p, 2, 0.04, 0.5)
  expect_equal(m$ta_esc, c(0, 0.04))
  expect_equal(m$roa, c(0.1, 0.14))
  expect_equal(m$roa2, c(0.01, 0.14^2))
  expect_equal(m$drec_esc, c(0, 0.02))
  expect_equal(m$dcr_esc, c(0, 0.02))
  expect_equal(m$rec_esc, c(1, 1.02))
})
