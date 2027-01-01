dados_fx <- gr_dados_exemplo()
prep_fx <- gr_preparar(dados_fx)

test_that("gr_preparar calcula as variáveis dos modelos com fluxo de caixa", {
  base <- tibble::tibble(
    firma = 1, ano = 2018:2021, setor = "S",
    ativo_total = c(100, 120, 150, 160), contas_receber = c(10, 12, 15, 14), imobilizado = 30,
    receita = c(80, 90, 100, 120), lucro_liquido = c(5, 8, 6, 9), cfo = c(7, 6, 9, -2)
  )
  p <- suppressMessages(gr_preparar(base, winsorizar = 0))
  r <- p[p$ano == 2021, ]
  a1 <- 150
  expect_equal(r$drec_dcr_esc, ((120 - 100) - (14 - 15)) / a1)
  expect_equal(r$dcfo_esc, (-2 - 9) / a1)
  expect_equal(r$cfo_tm1_esc, 9 / a1)
  expect_equal(r$ta_tm1_esc, (6 - 9) / a1)
  expect_equal(r$dta_esc, ((9 + 2) - (6 - 9)) / a1)
  expect_equal(r$d_cfo_neg, 1)
  expect_equal(r$cfo_x_dneg, -2 / a1)
  r20 <- p[p$ano == 2020, ]
  expect_equal(r20$d_cfo_neg, 0)
  expect_equal(r20$cfo_x_dneg, 0)
  expect_equal(r20$ta_tm1_esc, (8 - 6) / 120)
  # A dummy vem do sinal antes da winsorização
  pw <- suppressMessages(gr_preparar(dados_fx, winsorizar = 0.05))
  expect_equal(pw$d_cfo_neg, as.numeric(pw$cfo < 0))
})

test_that("Kasznik, Pae, Ball-Shivakumar e Dechow et al. reproduzem as regressões por grupo", {
  g <- prep_fx[prep_fx$setor == "Setor B" & prep_fx$ano == 2020L, ]
  casos <- list(
    list(f = gr_kasznik, col = "da_kasznik",
         form = ta_esc ~ inv_at1 + drec_dcr_esc + ppe_esc + dcfo_esc),
    list(f = gr_pae, col = "da_pae",
         form = ta_esc ~ inv_at1 + drec_esc + ppe_esc + cfo_esc + cfo_tm1_esc + ta_tm1_esc),
    list(f = gr_ball_shivakumar, col = "da_ball_shivakumar",
         form = ta_esc ~ inv_at1 + drec_esc + ppe_esc + cfo_esc + d_cfo_neg + cfo_x_dneg),
    list(f = gr_dechow_reversao, col = "da_dhks",
         form = ta_esc ~ inv_at1 + drec_dcr_esc + ppe_esc + ta_t1_esc))
  for (cs in casos) {
    out <- cs$f(prep_fx)
    expect_named(out, c("firma", "ano", "setor", cs$col))
    m <- stats::lm(cs$form, data = g)
    o <- out[out$setor == "Setor B" & out$ano == 2020L, ]
    o <- o[match(g$firma, o$firma), ]
    esperado <- rep(NA_real_, nrow(g))
    esperado[as.integer(names(stats::residuals(m)))] <- stats::residuals(m)
    expect_equal(o[[cs$col]], esperado)
  }
  # Sem intercepto
  sem <- gr_kasznik(prep_fx, intercepto = FALSE)
  m0 <- stats::lm(ta_esc ~ inv_at1 + drec_dcr_esc + ppe_esc + dcfo_esc - 1, data = g)
  o0 <- sem[sem$setor == "Setor B" & sem$ano == 2020L, ]
  expect_equal(o0$da_kasznik[match(g$firma, o0$firma)], unname(stats::residuals(m0)))
  # Grupos pequenos recebem NA; dados vazios devolvem a coluna
  expect_true(all(is.na(gr_pae(prep_fx, n_min = 1e4)$da_pae)))
  expect_named(gr_ball_shivakumar(prep_fx[0, ]), c("firma", "ano", "setor", "da_ball_shivakumar"))
  expect_error(gr_kasznik(dplyr::select(prep_fx, -dcfo_esc)), "gr_preparar")
})

test_that("o pareamento escolhe a firma do grupo com o ROA mais próximo", {
  da <- tibble::tibble(firma = 1:5, ano = 2020L, setor = c("A", "A", "A", "A", "B"),
                       da_jones_mod = c(0.10, 0.02, -0.03, 0.05, 0.07),
                       roa = c(0.05, 0.06, 0.20, 0.08, 0.01), roa_t1 = c(0.25, 0.75, 0.5, NA, 0))
  pd <- gr_pareamento_desempenho(da)
  # Firma 1 (ROA 0,05) pareia com a 2 (0,06), e a 2 com a 1; a 3 pareia com
  # a 4; a 4 com a 2; a 5 está sozinha no grupo
  expect_equal(pd$firma_par, c(2L, 1L, 4L, 2L, NA))
  expect_equal(pd$da_pareado, c(0.10 - 0.02, 0.02 - 0.10, -0.03 - 0.05, 0.05 - 0.02, NA))
  expect_equal(pd$dif_roa, c(-0.01, 0.01, 0.12, 0.02, NA))
  # ROA de t-1: a firma 4 não tem ROA e fica de fora; a 3 empata entre a 1 e
  # a 2 e fica com a de menor ROA (1)
  pd1 <- gr_pareamento_desempenho(da, roa = "t-1")
  expect_equal(pd1$firma_par, c(3L, 3L, 1L, NA, NA))
  # Com o painel preparado separado
  jm <- gr_jones_modificado(prep_fx)
  p2 <- gr_pareamento_desempenho(jm, prep_fx)
  expect_equal(nrow(p2), nrow(jm))
  g <- dplyr::left_join(p2, dplyr::select(prep_fx, firma, ano, roa), by = c("firma", "ano"))
  par <- dplyr::left_join(dplyr::select(g, firma = firma_par, ano),
                          dplyr::select(prep_fx, firma, ano, setor, roa), by = c("firma", "ano"))
  expect_equal(g$setor, par$setor)
  expect_equal(g$dif_roa, g$roa - par$roa)
  expect_false(any(g$firma == g$firma_par, na.rm = TRUE))
  expect_error(gr_pareamento_desempenho(jm), "roa")
})

test_that("gr_suavizacao calcula as medidas de Leuz, Nanda e Wysocki", {
  sv <- gr_suavizacao(prep_fx)
  f1 <- prep_fx[prep_fx$firma == 1, ]
  ok <- is.finite(f1$roa) & is.finite(f1$cfo_esc) & is.finite(f1$ta_esc)
  okv <- is.finite(f1$dta_esc) & is.finite(f1$dcfo_esc)
  r <- sv[sv$firma == 1, ]
  expect_equal(r$n_obs, sum(ok))
  expect_equal(r$em1, stats::sd(f1$roa[ok]) / stats::sd(f1$cfo_esc[ok]))
  expect_equal(r$em2, stats::cor(f1$dta_esc[okv], f1$dcfo_esc[okv], method = "spearman"))
  expect_equal(r$em3, stats::median(abs(f1$ta_esc[ok]) / abs(f1$cfo_esc[ok])))
  # Janela móvel: a última janela da firma usa só os cinco anos finais
  jn <- gr_suavizacao(prep_fx, janela = 5)
  ult <- jn[jn$firma == 1 & jn$ano == max(f1$ano), ]
  f5 <- f1[f1$ano > max(f1$ano) - 5, ]
  expect_equal(ult$em1, stats::sd(f5$roa) / stats::sd(f5$cfo_esc))
  expect_true(all(jn$n_obs <= 5))
  # Por grupo
  sg <- gr_suavizacao(prep_fx, nivel = "grupo", grupos = "setor")
  expect_named(sg, c("setor", "n_firmas", "n_obs", "em1", "em2", "em3", "em4", "em_agregado"))
  gA <- prep_fx[prep_fx$setor == "Setor A", ]
  rA <- sg[sg$setor == "Setor A", ]
  expect_equal(rA$em4, sum(gA$roa >= 0 & gA$roa <= 0.01) / sum(gA$roa >= -0.01 & gA$roa < 0))
  okA <- is.finite(gA$dta_esc) & is.finite(gA$dcfo_esc)
  expect_equal(rA$em2, stats::cor(gA$dta_esc[okA], gA$dcfo_esc[okA], method = "spearman"))
  expect_equal(rA$em1, stats::median(sv$em1[sv$firma %in% gA$firma]))
  pos <- cbind(rank(-sg$em1), rank(-sg$em2), rank(sg$em3), rank(sg$em4))
  expect_equal(sg$em_agregado, rowMeans(pos))
  # Aceita o resultado de gr_estimar_todos() e valida os argumentos
  res <- suppressMessages(gr_estimar_todos(dados_fx))
  expect_equal(gr_suavizacao(res), sv)
  expect_equal(res$suavizacao, sv)
  expect_error(gr_suavizacao(prep_fx, n_min_anos = 2), "n_min_anos")
  expect_error(gr_suavizacao(prep_fx, janela = 3), "janela")
  expect_error(gr_suavizacao(prep_fx, nivel = "grupo", janela = 5), "janela")
})

test_that("as medidas agregadas de atividades reais seguem as definições", {
  ry <- gr_roychowdhury(prep_fx)
  expect_equal(ry$rem_cfo_desp, -ry$ab_cfo - ry$ab_desp)
  ok <- is.finite(ry$ab_prod) & is.finite(ry$ab_desp) & is.finite(ry$ab_cfo)
  z <- function(x) (x - mean(x)) / stats::sd(x)
  esperado <- z(-ry$ab_cfo[ok]) + z(ry$ab_prod[ok]) + z(-ry$ab_desp[ok])
  expect_equal(ry$rem_padronizado[ok], esperado)
  expect_true(all(is.na(ry$rem_padronizado[!ok])))
})

test_that("o teste de reversão detecta accruals inflados que revertem", {
  p <- prep_fx
  set.seed(3)
  p$evento <- p$ano == 2019L & p$firma %in% sample(unique(p$firma), 40)
  ev <- paste(p$firma, p$ano)[p$evento]
  rev1 <- paste(p$firma, p$ano - 1) %in% ev
  p$ta_esc <- p$ta_esc + 0.05 * p$evento - 0.05 * rev1
  tr <- gr_teste_reversao(p, "evento")
  expect_s3_class(tr, "gr_reversao")
  expect_equal(nrow(tr$teste), 4)
  expect_gt(tr$teste$estimativa[1], 0.03)
  expect_lt(tr$teste$estimativa[2], -0.03)
  expect_lt(tr$teste$p_valor[4], 0.01)
  # Combinação e erro-padrão conferem com o modelo e a matriz agrupada
  b <- stats::coef(tr$modelo)[c("part", "part_r1", "part_r2")]
  w <- c(1, -1, -1)
  expect_equal(tr$teste$estimativa[4], sum(w * b))
  expect_equal(tr$teste$erro_padrao[4],
               sqrt(drop(t(w) %*% tr$vcov[names(b), names(b)] %*% w)))
  # Na direção oposta, o p-valor é o complemento
  tm <- gr_teste_reversao(p, "evento", alternativa = "menor")
  expect_equal(tm$teste$p_valor[4], 1 - tr$teste$p_valor[4])
  t1 <- gr_teste_reversao(p, "evento", reversao = 1, controles = "kothari", efeitos = character())
  expect_equal(t1$teste$termo[3], "b - c")
  expect_true("roa" %in% names(stats::coef(t1$modelo)))
  expect_output(print(tr), "revers")
  arq <- tempfile(fileext = ".xlsx")
  suppressMessages(gr_exportar_resultados(tr, arq))
  expect_equal(readxl::excel_sheets(arq), "teste")
  # Aceita o resultado de gr_estimar_todos() e trata NA como sem evento
  res <- suppressMessages(gr_estimar_todos(dados_fx))
  res$dados$evento <- res$dados$ano == 2019L & res$dados$firma %in% unique(p$firma[p$evento])
  expect_s3_class(gr_teste_reversao(res, "evento"), "gr_reversao")
  pna <- p
  pna$evento[!pna$evento] <- NA
  expect_equal(gr_teste_reversao(pna, "evento")$teste, tr$teste)
  p$sem <- FALSE
  expect_error(gr_teste_reversao(p, "sem"), "nenhuma")
  p$texto <- "a"
  expect_error(gr_teste_reversao(p, "texto"), "0/1")
  expect_error(gr_teste_reversao(p, "evento", reversao = 3), "reversao")
})

test_that("gr_tabela seleciona os modelos agrupados", {
  skip_if_not_installed("modelsummary")
  res <- suppressMessages(gr_estimar_todos(dados_fx))
  arq <- tempfile(fileext = ".md")
  gr_tabela(res, arq, modelos = c("Kasznik (1999)", "Ball e Shivakumar (2006)"))
  md <- paste(readLines(arq, encoding = "UTF-8"), collapse = "\n")
  expect_match(md, "Kasznik")
  expect_match(md, "CFO < 0")
  expect_false(grepl("Paulo", md))
  arq2 <- tempfile(fileext = ".md")
  gr_tabela(res, arq2, modelos = 7)
  expect_match(paste(readLines(arq2, encoding = "UTF-8"), collapse = "\n"), "Dechow")
  expect_error(gr_tabela(res, modelos = "Inexistente"), "dispon")
  expect_error(gr_tabela(res, modelos = 99), "dispon")
})

test_that("os gráficos e as descritivas aceitam as novas medidas", {
  skip_if_not_installed("ggplot2")
  res <- suppressMessages(gr_estimar_todos(dados_fx))
  g <- gr_grafico(res, c("da_kasznik", "da_pae", "da_pareado"))
  expect_s3_class(g, "ggplot")
  g2 <- gr_grafico(res, "rem_padronizado")
  expect_match(g2$labels$caption, "desvios-padr")
  g3 <- gr_grafico(res, "da_pareado", absoluto = FALSE)
  expect_match(g3$labels$caption, "pareada")
  ds <- gr_descritiva(res)
  expect_true(all(c("da_kasznik", "da_pae", "da_dhks", "da_pareado", "rem_padronizado") %in%
                    ds$descritivas$variavel))
})

test_that("dados preparados sem as variáveis novas deixam os modelos com fluxo de caixa de fora", {
  antigo <- dplyr::select(prep_fx, -dplyr::any_of(c("drec_dcr_esc", "dcfo_esc", "cfo_tm1_esc",
                                                    "ta_tm1_esc", "dta_esc", "d_cfo_neg",
                                                    "cfo_x_dneg")))
  expect_message(res <- gr_estimar_todos(antigo, preparar = FALSE), "fluxo de caixa")
  for (v in c("da_kasznik", "da_pae", "da_ball_shivakumar", "da_dhks")) {
    expect_true(all(is.na(res$da[[v]])))
  }
  expect_gt(sum(!is.na(res$da$da_pareado)), 0)
  expect_null(res$suavizacao)
  expect_named(res$modelos, c("Jones (1991)", "Kothari et al. (2005)",
                              "Kang-Sivaramakrishnan (IV)", "McNichols (2002)", "Paulo (2007)"))
  expect_length(res$vcov, 5)
  expect_output(print(res), "da_pareado")
})
