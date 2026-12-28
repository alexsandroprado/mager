fontes_teste <- function(md5 = "abc") {
  tibble::tibble(arquivo = "dfp_cia_aberta_2099.zip", ano = 2099L, tamanho_bytes = 1, md5 = md5,
                 baixado_em = as.POSIXct("2026-12-01 10:00:00", tz = "UTC"),
                 conferido_em = as.POSIXct("2026-12-02 10:00:00", tz = "UTC"))
}

test_that("download fica anotado no registro, e as fontes trazem MD5 e data", {
  pasta <- withr::local_tempdir()
  zip <- file.path(pasta, "dfp_cia_aberta_2099.zip")
  file.copy(test_path("fixtures", "dfp_cia_aberta_2099.zip"), zip)
  expect_equal(nrow(cvm_fontes(pasta = pasta)), 1)
  expect_true(is.na(cvm_fontes(pasta = pasta)$baixado_em))
  MAGER:::registrar_download(zip, "https://exemplo/dfp_cia_aberta_2099.zip")
  f <- cvm_fontes(pasta = pasta)
  expect_equal(f$arquivo, "dfp_cia_aberta_2099.zip")
  expect_equal(f$ano, 2099L)
  expect_equal(f$md5, unname(tools::md5sum(zip)))
  expect_false(is.na(f$baixado_em))
  # A data do download só vale para a mesma versão do arquivo
  cat("x", file = zip, append = TRUE)
  expect_true(is.na(cvm_fontes(pasta = pasta)$baixado_em))
  expect_equal(nrow(cvm_fontes(pasta = withr::local_tempdir())), 0)
})

test_that("conferir fontes aponta arquivos iguais, atualizados e ausentes", {
  pasta <- withr::local_tempdir()
  writeLines("a", file.path(pasta, "dfp_cia_aberta_2098.zip"))
  writeLines("b", file.path(pasta, "dfp_cia_aberta_2099.zip"))
  f <- cvm_fontes(pasta = pasta)
  f <- dplyr::bind_rows(f, dplyr::mutate(f[1, ], arquivo = "dfp_cia_aberta_2097.zip"))
  writeLines("b2", file.path(pasta, "dfp_cia_aberta_2099.zip"))
  expect_message(r <- cvm_conferir_fontes(f, pasta), "1 de 3 arquivos")
  expect_equal(r$situacao, c("igual", "diferente", "ausente"))
  expect_error(cvm_conferir_fontes(gr_dados_exemplo(), pasta), "registro de fontes")
})

test_that("fontes acompanham o preparo, a estimação, a impressão e a exportação", {
  d <- gr_dados_exemplo()
  expect_null(cvm_fontes(d))
  attr(d, "fontes_cvm") <- fontes_teste()
  expect_equal(cvm_fontes(gr_preparar(d)), fontes_teste())
  res <- suppressMessages(gr_estimar_todos(d, verbose = FALSE))
  expect_equal(cvm_fontes(res), fontes_teste())
  expect_output(print(res), "Dados da CVM: DFP 2099 \\(1 arquivo, de 01/12/2026\\)")
  arq <- tempfile(fileext = ".xlsx")
  suppressMessages(gr_exportar_resultados(res, arq))
  expect_true("fontes_cvm" %in% readxl::excel_sheets(arq))
  lida <- readxl::read_excel(arq, sheet = "fontes_cvm")
  expect_equal(lida$md5, "abc")
  expect_equal(lida$baixado_em, "2026-12-01 10:00:00")
  b <- gr_dados_exemplo("bancos")
  attr(b, "fontes_cvm") <- fontes_teste("def")
  expect_equal(cvm_fontes(gr_dllp(b))$md5, "def")
})

test_that("layout exportado com fontes as repassa aos resultados", {
  emp <- gr_dados_exemplo("empresas")[, MAGER:::colunas_layout_empresas]
  ban <- gr_dados_exemplo("bancos")
  ban$carteira_liquida <- NA
  ban <- ban[, MAGER:::colunas_layout_bancos]
  arq <- tempfile(fileext = ".xlsx")
  MAGER:::escrever_layout(arq, emp, ban, TRUE, fontes_teste())
  res <- suppressMessages(suppressWarnings(gr_layout_estimar(arq)))
  f <- cvm_fontes(res)
  expect_equal(f$md5, "abc")
  expect_equal(f$baixado_em, as.POSIXct("2026-12-01 10:00:00", tz = "UTC"))
  expect_equal(cvm_fontes(res$empresas)$md5, "abc")
})

test_that("limpar o cache remove os arquivos pedidos e atualiza o registro", {
  pasta <- file.path(withr::local_tempdir(), "cache")
  dir.create(pasta)
  for (a in 2023:2024) writeLines("x", file.path(pasta, sprintf("dfp_cia_aberta_%d.zip", a)))
  writeLines("x", file.path(pasta, "cad_cia_aberta.csv"))
  for (a in 2023:2024) MAGER:::registrar_download(file.path(pasta, sprintf("dfp_cia_aberta_%d.zip", a)), "u")
  expect_message(r <- cvm_limpar_cache(2023, pasta = pasta, perguntar = FALSE), "1 arquivo")
  expect_equal(basename(r), "dfp_cia_aberta_2023.zip")
  expect_true(file.exists(file.path(pasta, "cad_cia_aberta.csv")))
  expect_equal(MAGER:::ler_registro(pasta)$arquivo, "dfp_cia_aberta_2024.zip")
  expect_message(cvm_limpar_cache(pasta = pasta, perguntar = FALSE), "2 arquivo")
  expect_false(dir.exists(pasta))
  expect_message(cvm_limpar_cache(pasta = pasta, perguntar = FALSE), "existe")
})
