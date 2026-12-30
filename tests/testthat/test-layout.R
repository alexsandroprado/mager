test_that("layout vazio tem as abas e colunas esperadas", {
  arq <- tempfile(fileext = ".xlsx")
  gr_layout_modelo(arq)
  expect_equal(readxl::excel_sheets(arq), c("instrucoes", "empresas", "bancos", "dicionario"))
  emp <- readxl::read_excel(arq, "empresas")
  expect_true(all(c("firma", "ano", "setor", "ativo_total", "cfo") %in% names(emp)))
  expect_null(gr_layout_ler(arq, "empresas"))
  expect_error(gr_layout_estimar(arq), "tem dados")
  expect_error(gr_layout_modelo(arq), "existe")
})

test_that("layout preenchido é estimado de ponta a ponta", {
  arq <- tempfile(fileext = ".xlsx")
  saida <- tempfile(fileext = ".xlsx")
  gr_layout_modelo(arq, exemplo = TRUE)
  res <- suppressMessages(gr_layout_estimar(arq, arquivo_saida = saida))
  expect_s3_class(res, "gr_layout_resultado")
  expect_s3_class(res$empresas, "gr_resultado")
  expect_s3_class(res$bancos, "gr_dllp")
  expect_true(all(c("accruals_discricionarios", "qualidade_accruals", "suavizacao", "coeficientes",
                    "instrumentos_ks", "pcld_discricionaria", "coeficientes_pcld") %in%
                    readxl::excel_sheets(saida)))
  ks <- readxl::read_excel(saida, "instrumentos_ks")
  expect_equal(nrow(ks), nrow(res$empresas$diagnostico_ks))
  expect_true(all(c("cragg_donald", "aceito") %in% names(ks)))
})

test_that("estimar pelo layout dá o mesmo resultado que estimar direto", {
  arq <- tempfile(fileext = ".xlsx")
  gr_layout_modelo(arq, exemplo = TRUE)
  via_layout <- suppressMessages(gr_layout_estimar(arq))$empresas$da
  direto <- suppressMessages(gr_estimar_todos(gr_dados_exemplo()))$da
  expect_equal(via_layout$da_jones, direto$da_jones)
  expect_equal(via_layout$da_mcnichols, direto$da_mcnichols)
})

test_that("layout rejeita firma-ano repetido, setor vazio e ano não inteiro", {
  base <- gr_dados_exemplo()[1:30, ]
  arq <- tempfile(fileext = ".xlsx")
  writexl::write_xlsx(list(empresas = rbind(base, base[1, ])), arq)
  expect_error(gr_layout_ler(arq, "empresas"), "repetidos")
  b2 <- base
  b2$setor[3] <- NA
  writexl::write_xlsx(list(empresas = b2), arq)
  expect_error(gr_layout_ler(arq, "empresas"), "setor")
  b3 <- base
  b3$ano <- b3$ano + 0.5
  writexl::write_xlsx(list(empresas = b3), arq)
  expect_error(gr_layout_ler(arq, "empresas"), "inteiros")
})

test_that("CSV com vírgula decimal é lido corretamente", {
  base <- gr_dados_exemplo()[1:5, ]
  arq <- tempfile(fileext = ".csv")
  txt <- base
  txt$ativo_total <- format(base$ativo_total, decimal.mark = ",", scientific = FALSE, nsmall = 2)
  utils::write.table(txt, arq, sep = ";", row.names = FALSE, quote = FALSE)
  lido <- gr_layout_ler(arq, "empresas")
  expect_equal(lido$ativo_total, base$ativo_total, tolerance = 1e-6)
})

test_that("CSV salvo pelo Excel em português (Windows-1252) mantém os acentos", {
  base <- gr_dados_exemplo()[1:20, ]
  base$setor <- ifelse(base$firma %% 2 == 0, "Energia Elétrica", "Construção Civil")
  arq <- tempfile(fileext = ".csv")
  # Grava os bytes em Windows-1252 diretamente, sem depender da localidade
  # da sessão (em localidade C, write.table não escreve acentos).
  txt <- lapply(base, function(x) {
    if (is.numeric(x)) gsub(".", ",", format(x, scientific = FALSE, trim = TRUE), fixed = TRUE)
    else enc2utf8(as.character(x))
  })
  linhas <- c(paste(names(base), collapse = ";"), do.call(paste, c(txt, sep = ";")))
  bytes <- iconv(paste0(paste(linhas, collapse = "\r\n"), "\r\n"), from = "UTF-8", to = "CP1252",
                 toRaw = TRUE)[[1]]
  writeBin(bytes, arq)
  lido <- gr_layout_ler(arq, "empresas")
  expect_true(all(validUTF8(lido$setor)))
  expect_setequal(unique(lido$setor), c("Energia Elétrica", "Construção Civil"))
  expect_equal(lido$ativo_total, base$ativo_total, tolerance = 1e-6)
})

test_that("coluna fonte preenchida em parte não descarta observações", {
  d <- gr_dados_exemplo()
  d2 <- d
  d2$fonte[seq(1, nrow(d2), by = 7)] <- NA
  expect_equal(nrow(gr_preparar(d2)), nrow(gr_preparar(d)))
})

test_that("números em texto: separadores de milhar e decimal são detectados", {
  pn <- MAGER:::para_numero
  expect_equal(pn(c("1.234,56", "10,5"), "x"), c(1234.56, 10.5))
  expect_equal(pn(c("1,234.56", "10.5"), "x"), c(1234.56, 10.5))
  expect_equal(pn(c("1.234.567", "2.345.678"), "x"), c(1234567, 2345678))
  expect_equal(pn(c("1,234,567", "2,345"), "x"), c(1234567, 2345))
  expect_equal(pn(c("R$ 1.234,56", "(2.000,00)", "− 5"), "x"), c(1234.56, -2000, -5))
  # ambíguo: ponto decimal por padrão, milhar em CSV com ";"
  expect_equal(pn(c("123.456", "1.5"), "x"), c(123.456, 1.5))
  expect_equal(pn(c("123.456", "234.567"), "x", ambiguo = ","), c(123456, 234567))
  expect_equal(pn(c("123.456", "234.567"), "x", decimal = "."), c(123.456, 234.567))
})

test_that("CSV do Excel em português com milhar e sem decimais é lido em reais", {
  base <- gr_dados_exemplo()[1:24, ]
  txt <- as.data.frame(base)
  for (v in names(txt)) if (is.double(txt[[v]])) {
    x <- round(txt[[v]] / 1000)
    txt[[v]] <- paste0(ifelse(x < 0, "-", ""),
                       gsub("(\\d)(?=(\\d{3})+$)", "\\1.", format(abs(x), scientific = FALSE, trim = TRUE),
                            perl = TRUE))
  }
  arq <- tempfile(fileext = ".csv")
  utils::write.table(txt, arq, sep = ";", row.names = FALSE, quote = FALSE, fileEncoding = "UTF-8")
  lido <- gr_layout_ler(arq, "empresas")
  expect_equal(lido$ativo_total, round(base$ativo_total / 1000))
})

test_that("DuckDB aceita o resultado do layout", {
  skip_if_not_installed("duckdb")
  skip_if_not_installed("DBI")
  arq <- tempfile(fileext = ".xlsx")
  gr_layout_modelo(arq, exemplo = TRUE)
  res <- suppressMessages(gr_layout_estimar(arq))
  db <- tempfile(fileext = ".duckdb")
  suppressMessages(gr_salvar_duckdb(db, layout = res))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = db, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  expect_setequal(DBI::dbListTables(con), c("layout_empresas_dados", "layout_empresas_da",
                                             "layout_empresas_aq", "layout_empresas_suavizacao",
                                             "layout_empresas_diagnostico_ks",
                                             "layout_bancos_dados"))
})

test_that("célula de texto no xlsx não altera as células numéricas da coluna", {
  celulas <- list(1019966016.0123, "1071358072,77", NA, 5)
  out <- MAGER:::desfazer_celulas(celulas, TRUE, "ativo_total")
  expect_equal(out, c(1019966016.0123, 1071358072.77, NA, 5))
  out2 <- MAGER:::desfazer_celulas(list(1023, "PETR4", NA), FALSE, "firma")
  expect_equal(out2, c("1023", "PETR4", NA))
  expect_equal(MAGER:::desfazer_celulas(list(1023, 906, NA), FALSE, "firma"), c(1023, 906, NA))
})

test_that("carteira_liquida do layout aceita 1/0, sim/não e TRUE/FALSE e quebra a variação", {
  b <- gr_dados_exemplo("bancos")
  b <- b[b$firma == b$firma[1], ][1:4, ]
  b$carteira_liquida <- c("sim", "1", "não", "0")
  arq <- tempfile(fileext = ".xlsx")
  writexl::write_xlsx(list(bancos = b), arq)
  lido <- gr_layout_ler(arq, "bancos")
  expect_identical(lido$carteira_liquida, c(TRUE, TRUE, FALSE, FALSE))
  prep <- gr_preparar_dllp(lido)
  expect_false(b$ano[3] %in% prep$ano)
  b$carteira_liquida <- c(TRUE, TRUE, FALSE, FALSE)
  writexl::write_xlsx(list(bancos = b), arq)
  expect_identical(gr_layout_ler(arq, "bancos")$carteira_liquida, c(TRUE, TRUE, FALSE, FALSE))
  b$carteira_liquida <- c("talvez", "1", "0", "0")
  writexl::write_xlsx(list(bancos = b), arq)
  expect_error(gr_layout_ler(arq, "bancos"), "reconhecidos na coluna")
})

test_that("fonte do layout ignora espaços e recusa valores fora de con/ind", {
  d <- gr_dados_exemplo()[1:30, ]
  d$fonte <- "con"
  d$fonte[3] <- " CON "
  arq <- tempfile(fileext = ".xlsx")
  writexl::write_xlsx(list(empresas = d), arq)
  expect_true(all(gr_layout_ler(arq, "empresas")$fonte == "con"))
  d$fonte[3] <- "consolidado"
  writexl::write_xlsx(list(empresas = d), arq)
  expect_error(gr_layout_ler(arq, "empresas"), "con")
})
