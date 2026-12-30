dados_an <- gr_dados_exemplo()
res_an <- suppressMessages(gr_estimar_todos(dados_an))

test_that("o teste de descontinuidade confere com o cálculo manual", {
  v <- c(rep(-0.015, 40), rep(-0.005, 20), rep(0.005, 70), rep(0.015, 60), rep(0.5, 110))
  d <- data.frame(firma = seq_along(v), ano = 2020, roa = v)
  t <- gr_descontinuidade(d)$teste
  N <- 300
  z <- function(n, a, b) {
    p <- n / N; q <- (a + b) / N
    (n - (a + b) / 2) / sqrt(N * p * (1 - p) + N * q * (1 - q) / 4)
  }
  expect_equal(t$posicao, c("abaixo", "acima"))
  expect_equal(t$n_total, c(300, 300))   # inclui as observações fora de `limites`
  expect_equal(t$n_obs, c(20, 70))
  expect_equal(t$esperado, c(55, 40))
  expect_equal(t$z, c(z(20, 40, 70), z(70, 20, 60)))
  expect_equal(t$p_valor, c(pnorm(t$z[1]), 1 - pnorm(t$z[2])))
})

test_that("valores no limite dos intervalos vão para o intervalo certo", {
  expect_equal(indice_intervalo(c(0, 0.03, 0.07, -0.03, -1e-12, 0.0299), 0.01, 0),
               c(0, 3, 7, -3, -1, 2))
  expect_equal(indice_intervalo(c(0.1, 0.13, 0.09999), 0.01, 0.1), c(0, 3, -1))
  i <- contar_intervalos(c(-0.05, 0, 0.05), 0.01, 0, c(-0.1, 0.1))
  expect_equal(nrow(i), 20)
  expect_equal(range(c(i$inicio, i$fim)), c(-0.1, 0.1))
  expect_equal(sum(i$n_obs), 3)
})

test_that("o teste detecta um salto e não o encontra numa distribuição suave", {
  withr::with_seed(1, v <- rnorm(5000, 0.03, 0.08))
  base <- data.frame(firma = seq_along(v), ano = 2020, roa = v)
  expect_true(all(gr_descontinuidade(base)$teste$p_valor > 0.01))
  salto <- base
  i <- which(salto$roa < 0 & salto$roa > -0.01)
  salto$roa[i[seq_len(length(i) / 2)]] <- 0.005
  expect_true(all(gr_descontinuidade(salto)$teste$p_valor < 0.01))
})

test_that("gr_descontinuidade aceita os três formatos de entrada e grupos", {
  prep <- gr_preparar(dados_an)
  a <- gr_descontinuidade(res_an); b <- gr_descontinuidade(prep); c <- gr_descontinuidade(dados_an)
  expect_equal(a$teste, b$teste)
  expect_equal(b$teste, c$teste)
  # Variação do lucro: a mesma conta feita à mão (sem winsorizar)
  p0 <- gr_preparar(dados_an, winsorizar = 0)
  l <- dados_an$lucro_liquido[match(paste(p0$firma, p0$ano - 1), paste(dados_an$firma, dados_an$ano))]
  expect_equal(p0$dlucro_esc, (p0$lucro_liquido - l) / p0$ativo_total_t1)
  g <- gr_descontinuidade(prep, "dlucro_esc", por = "setor", largura = NULL)
  expect_equal(sort(unique(g$teste$grupo)), sort(unique(prep$setor)))
  expect_equal(nrow(g$sensibilidade), 4 * 4 * 2)
  expect_equal(g$parametros$largura, 2 * IQR(prep$dlucro_esc) / nrow(prep)^(1 / 3))
  expect_output(print(g), "Setor A")
  expect_output(print(a), "Burgstahler")
})

test_that("gr_descontinuidade recusa argumentos inválidos", {
  expect_error(gr_descontinuidade(res_an, "nao_existe"), "nao_existe")
  expect_error(gr_descontinuidade(res_an, "nome"), "num")
  expect_error(gr_descontinuidade(res_an, largura = 0), "largura")
  expect_error(gr_descontinuidade(res_an, limites = c(0.01, 0.1)), "limites")
  expect_error(gr_descontinuidade(res_an, n_min = 1e6), "menos de")
  expect_error(gr_descontinuidade("x"), "gr_estimar_todos")
})

test_that("gr_descritiva resume e correlaciona as medidas", {
  d <- gr_descritiva(res_an)
  v <- res_an$da$da_kothari
  l <- d$descritivas[d$descritivas$variavel == "da_kothari", ]
  expect_equal(l$n_obs, sum(!is.na(v)))
  expect_equal(l$media, mean(v, na.rm = TRUE))
  expect_equal(l$mediana, median(v, na.rm = TRUE))
  expect_equal(l$media_abs, mean(abs(v), na.rm = TRUE))
  k <- d$correlacoes[d$correlacoes$variavel_1 == "da_jones" & d$correlacoes$variavel_2 == "da_kothari", ]
  expect_equal(k$pearson, cor(res_an$da$da_jones, v, use = "complete.obs"))
  expect_equal(k$spearman, cor(res_an$da$da_jones, v, use = "complete.obs", method = "spearman"))
  expect_null(d$diferencas)
  expect_output(print(d), "Pearson")
  expect_error(gr_descritiva(res_an, "nome"), "num")
  expect_error(gr_descritiva(res_an, por = "xyz"), "xyz")
})

test_that("gr_descritiva compara dois grupos com erros agrupados por firma", {
  p <- dados_an
  p$grupo <- ifelse(p$firma %% 3 == 0, "B", "A")
  r <- suppressMessages(gr_estimar_todos(p))
  d <- gr_descritiva(r, "da_jones", por = "grupo")
  dd <- merge(r$da, unique(p[, c("firma", "grupo")]))
  dd <- dd[!is.na(dd$da_jones), ]
  m <- lm(abs(da_jones) ~ grupo, dd)
  f <- d$diferencas[d$diferencas$medida == "valor absoluto", ]
  expect_equal(f$diferenca, unname(coef(m)[2]))
  expect_equal(f$erro_padrao, sqrt(sandwich::vcovCL(m, cluster = dd$firma, type = "HC1")[2, 2]))
  expect_output(print(d), "B - A")
  # Observações sem grupo ficam fora, com aviso
  r$dados$grupo[1:5] <- NA
  expect_message(gr_descritiva(r, "da_jones", por = "grupo"), "5 observa")
  expect_equal(nrow(gr_descritiva(r, "da_jones", por = "ano")$descritivas),
               length(unique(r$da$ano)))
  expect_s3_class(gr_descritiva(gr_dllp(gr_dados_exemplo("bancos"))), "gr_descritiva")
})

test_that("as tabelas de análise são exportadas para o Excel", {
  arq <- withr::local_tempfile(fileext = ".xlsx")
  suppressMessages(gr_exportar_resultados(gr_descontinuidade(res_an), arq))
  expect_equal(readxl::excel_sheets(arq), c("teste", "intervalos", "sensibilidade"))
  suppressMessages(gr_exportar_resultados(gr_descritiva(res_an), arq))
  expect_equal(readxl::excel_sheets(arq), c("descritivas", "correlacoes"))
})

test_that("gr_grafico monta todos os tipos de gráfico", {
  skip_if_not_installed("ggplot2")
  montar <- function(g) expect_no_warning(expect_no_error(ggplot2::ggplot_build(g)))
  montar(gr_grafico(gr_descontinuidade(res_an)))
  montar(gr_grafico(gr_descontinuidade(res_an, por = "setor")))
  montar(gr_grafico(res_an))
  montar(gr_grafico(res_an, c("da_jones", "da_jones_mod", "da_kothari", "da_paulo", "rem"), absoluto = FALSE))
  montar(gr_grafico(res_an, "rem", por = "setor"))
  montar(gr_grafico(res_an, "da_kothari", por = "ano"))
  montar(gr_grafico(res_an, "da_kothari", firma = 7))
  banc <- gr_dllp(gr_dados_exemplo("bancos"))
  montar(gr_grafico(banc))
  montar(gr_grafico(banc, firma = 1001))
  muitos <- suppressMessages(gr_estimar_todos(gr_dados_exemplo(n_firmas = 160, n_setores = 8)))
  g <- gr_grafico(muitos, "da_jones", por = "setor")
  montar(g)
  expect_equal(nrow(g$data), 8)
  # Os valores do gráfico são os da tabela
  m <- gr_grafico(res_an, "da_kothari")$data
  t <- gr_descritiva(res_an, "da_kothari", por = "ano")$descritivas
  expect_equal(m$valor, t$media_abs[match(m$ano, t$grupo)])
})

test_that("gr_grafico recusa combinações inválidas", {
  skip_if_not_installed("ggplot2")
  expect_error(gr_grafico(1), "gr_estimar_todos")
  expect_error(gr_grafico(res_an, c("da_jones", "rem"), por = "setor"), "uma s")
  expect_error(gr_grafico(res_an, por = "setor", firma = 1), "por")
  expect_error(gr_grafico(res_an, firma = 99999), "encontrada")
})

test_that("as notas de interpretação correspondem aos resultados", {
  skip_if_not_installed("ggplot2")
  nota <- function(g) gsub("\n", " ", ggplot2::ggplot_build(g)$plot$labels$caption)
  d <- gr_descontinuidade(res_an)
  com_p <- function(abaixo, acima) { d$teste$p_valor <- c(abaixo, acima); nota(gr_grafico(d)) }
  expect_match(com_p(0.001, 0.002), "a 1% dos dois lados")
  expect_match(com_p(0.001, 0.03), "a 5% dos dois lados")
  expect_match(com_p(0.40, 0.002), "parcial, com mais pequenos lucros")
  expect_match(com_p(0.002, 0.40), "parcial, com menos pequenos")
  expect_match(com_p(0.40, 0.40), "sem salto")
  expect_match(com_p(0.40, 0.40), "1,64 a 5%")

  v <- mean(abs(res_an$da$da_kothari), na.rm = TRUE)
  expect_match(nota(gr_grafico(res_an, "da_kothari")), num_br(100 * v, 1), fixed = TRUE)
  expect_match(nota(gr_grafico(res_an, c("da_jones", "da_mcnichols"))), "deflator de cada medida")
  expect_match(nota(gr_grafico(res_an, "da_mcnichols")), "ativo m")

  da <- res_an$da
  f <- da[da$firma == 7 & !is.na(da$da_kothari), ]
  fora <- sum(vapply(seq_len(nrow(f)), function(i) {
    q <- quantile(da$da_kothari[da$setor == f$setor[i] & da$ano == f$ano[i]], c(.25, .75), na.rm = TRUE)
    f$da_kothari[i] < q[1] || f$da_kothari[i] > q[2]
  }, logical(1)))
  g <- gr_grafico(res_an, "da_kothari", firma = 7)
  expect_match(nota(g), paste("em", fora, "de", nrow(f)))
  expect_match(nota(gr_grafico(res_an, "ab_desp", firma = 7)), "Abaixo de zero")
  expect_match(nota(gr_grafico(gr_dllp(gr_dados_exemplo("bancos")), firma = 1001)), "reduz o lucro")
  expect_null(ggplot2::ggplot_build(gr_grafico(res_an, interpretar = FALSE))$plot$labels$caption)
})

test_that("gr_grafico mostra a qualidade dos accruals", {
  skip_if_not_installed("ggplot2")
  nota <- function(g) gsub("\n", " ", ggplot2::ggplot_build(g)$plot$labels$caption)
  expect_no_warning(ggplot2::ggplot_build(gr_grafico(res_an, "aq_dd")))
  aq <- res_an$aq
  f <- aq$firma[5]
  melhores <- round(100 * mean(aq$aq_dd[-5] < aq$aq_dd[5]))
  expect_match(nota(gr_grafico(res_an, "aq_dd", firma = f)), paste0(" ", melhores, "% das demais"))

  # Por grupo: cada firma conta uma vez, no grupo do seu último ano
  r <- res_an
  r$dados$grupo <- ifelse(r$dados$ano == max(r$dados$ano), "novo", "antigo")
  ultimo <- tapply(r$dados$ano, r$dados$firma, max)
  g <- gr_grafico(r, "aq_dd", por = "grupo")
  expect_no_warning(ggplot2::ggplot_build(g))
  novos <- names(ultimo)[ultimo == max(r$dados$ano)]
  expect_equal(g$data$n[g$data$serie == "novo"], sum(aq$firma %in% novos))
  expect_equal(g$data$valor[g$data$serie == "novo"], median(aq$aq_dd[aq$firma %in% novos]))

  expect_error(gr_grafico(res_an, c("aq_dd", "da_jones")), "aq_dd")
  expect_error(gr_grafico(res_an, "aq_dd", firma = 99999), "sem qualidade")
})

test_that("gr_grafico mostra o poder e a especificação dos modelos", {
  skip_if_not_installed("ggplot2")
  nota <- function(g) gsub("\n", " ", ggplot2::ggplot_build(g)$plot$labels$caption)
  mods <- c("Jones", "Paulo")
  tst <- structure(list(
    especificacao = tibble::tibble(amostra = rep(c("Aleat\u00F3ria", "ROA: quartil superior"), each = 2),
                                   modelo = rep(mods, 2), n_disponivel = 500,
                                   rejeicao_positivo = c(0.05, 0.06, 0.98, 0.01),
                                   rejeicao_negativo = c(0.024, 0.08, 0, 0.084)),
    poder = tibble::tibble(nivel = rep(c(0.01, 0.025, 0.10), each = 2), modelo = rep(mods, 3),
                           deteccao = c(0.1, 0.1, 0.85, 0.3, 1, 0.9)),
    n_base = 500, parametros = list(n_amostra = 100, n_rep = 250, alfa = 0.05)), class = "gr_testes")
  expect_equal(faixa_especificacao(tst$parametros), c(0.024, 0.08))
  expect_match(nota(gr_grafico(tst)), "2,5% do ativo (Jones)", fixed = TRUE)
  expect_no_match(nota(gr_grafico(tst)), "rejeitam demais")
  mal <- tst; mal$especificacao$rejeicao_positivo[1] <- 0.15
  expect_match(nota(gr_grafico(mal)), "infla o poder: Jones.", fixed = TRUE)
  neg <- tst; neg$poder$nivel <- -neg$poder$nivel
  expect_match(nota(gr_grafico(neg)), "2,5% do ativo (Jones)", fixed = TRUE)
  fraco <- tst; fraco$poder$deteccao <- 0.2
  expect_match(nota(gr_grafico(fraco)), "Nenhum modelo")

  # Os limites da faixa contam como dentro do esperado
  e <- gr_grafico(tst, "especificacao")
  expect_no_warning(ggplot2::ggplot_build(e))
  expect_equal(as.vector(table(e$data$classe)), c(2, 4, 2))
  expect_match(nota(e), "Jones, 1 de 4; Paulo, 1 de 4", fixed = TRUE)
  tst$poder <- tst$poder[0, ]
  expect_error(gr_grafico(tst), "especificacao")

  real <- suppressMessages(gr_testar_modelos(dados_an, modelos = c("jones", "kothari"), n_rep = 5,
                                             niveis = 0.10, semente = 1))
  expect_no_warning(ggplot2::ggplot_build(gr_grafico(real)))
  expect_no_warning(ggplot2::ggplot_build(gr_grafico(real, "especificacao")))
})
