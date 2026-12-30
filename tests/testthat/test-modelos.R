dados <- gr_dados_exemplo()

test_that("gr_estimar_todos estima todos os modelos", {
  res <- suppressMessages(gr_estimar_todos(dados))
  expect_s3_class(res, "gr_resultado")
  expect_equal(nrow(res$da), nrow(res$dados))
  for (v in c("da_jones", "da_jones_mod", "da_pareado", "da_kothari", "da_ks_iv", "da_kasznik",
              "da_pae", "da_ball_shivakumar", "da_dhks", "da_mcnichols", "da_paulo",
              "residuo_dd", "ab_prod", "ab_desp", "ab_cfo", "rem", "rem_cfo_desp",
              "rem_padronizado")) {
    expect_true(v %in% names(res$da))
    expect_gt(sum(!is.na(res$da[[v]])), 0)
  }
  expect_named(res$modelos, c("Jones (1991)", "Kothari et al. (2005)",
                              "Kang-Sivaramakrishnan (IV)", "Kasznik (1999)", "Pae (2005)",
                              "Ball e Shivakumar (2006)", "Dechow et al. (2012)",
                              "McNichols (2002)", "Paulo (2007)"))
  expect_length(res$vcov, length(res$modelos))
  expect_gt(nrow(res$aq), 0)
  expect_gt(nrow(res$suavizacao), 0)
})

test_that("os resíduos ficam na linha certa quando há valores ausentes", {
  d <- dados
  d$imobilizado[d$firma %in% 1:3] <- NA
  prep <- gr_preparar(d)
  j <- gr_jones(prep)
  expect_true(all(is.na(j$da_jones[j$firma %in% 1:3])))
  grupo <- prep[prep$setor == "Setor B" & prep$ano == 2020L, ]
  m <- stats::lm(ta_esc ~ inv_at1 + drec_esc + ppe_esc, data = grupo)
  esperado <- stats::setNames(stats::residuals(m), grupo$firma[as.integer(names(stats::residuals(m)))])
  obtido <- j[j$setor == "Setor B" & j$ano == 2020L & !is.na(j$da_jones), ]
  expect_equal(unname(obtido$da_jones[match(names(esperado), obtido$firma)]), unname(esperado))
})

test_that("grupos pequenos e instrumentos fracos recebem NA", {
  prep <- gr_preparar(dados)
  expect_true(all(is.na(gr_jones(prep, n_min = 1000)$da_jones)))
  ks <- suppressMessages(gr_kang_siva(prep, f_min = 1e12))
  expect_true(all(is.na(ks$da_ks_iv)))
})

test_that("gr_preparar exige colunas e firma-ano únicos", {
  expect_error(gr_preparar(dados[, setdiff(names(dados), "cfo")]), "cfo")
  expect_error(gr_preparar(rbind(dados, dados[1, ])), "repetidos")
})

test_that("gr_preparar exclui financeiras e firmas sem receita", {
  d <- dados
  d$eh_financeira <- d$firma == 1
  d$receita[d$firma == 2] <- 0
  prep <- gr_preparar(d)
  expect_false(any(prep$firma %in% c(1, 2)))
})

test_that("sem colunas de capital de giro, só DD e McNichols ficam de fora", {
  d <- dados[, setdiff(names(dados), c("ativo_circulante", "caixa", "aplicacoes_cp",
                                       "passivo_circulante", "emprestimos_cp"))]
  res <- suppressMessages(gr_estimar_todos(d))
  expect_true(all(is.na(res$da$da_mcnichols)))
  expect_gt(sum(!is.na(res$da$da_jones)), 0)
})

test_that("gr_dllp recupera a suavização simulada", {
  res <- gr_dllp(gr_dados_exemplo("bancos"))
  expect_s3_class(res, "gr_dllp")
  expect_gt(stats::coef(res$modelo)[["lucropre_esc"]], 0)
  expect_equal(sum(!is.na(res$dados$dllp)), stats::nobs(res$modelo))
})

test_that("gr_preparar_dllp aceita PCLD positiva", {
  b <- gr_dados_exemplo("bancos")
  b2 <- b
  b2$pcld <- -b2$pcld
  expect_equal(gr_preparar_dllp(b)$pcld_esc, gr_preparar_dllp(b2, pcld_positiva = TRUE)$pcld_esc)
})

test_that("gr_tabela gera a tabela com modelsummary", {
  skip_if_not_installed("modelsummary")
  res <- suppressMessages(gr_estimar_todos(dados))
  arq <- tempfile(fileext = ".md")
  gr_tabela(res, arq)
  expect_true(file.exists(arq))
})

test_that("gr_tabela gera .docx sem o pacote R pandoc", {
  skip_if_not_installed("modelsummary")
  skip_if_not(rmarkdown::pandoc_available())
  res <- suppressMessages(gr_estimar_todos(dados))
  arq <- tempfile(fileext = ".docx")
  gr_tabela(res, arq)
  expect_true(file.exists(arq))
  pasta_docx <- tempfile("docx_")
  utils::unzip(arq, files = "word/document.xml", exdir = pasta_docx)
  xml <- paste(readLines(file.path(pasta_docx, "word", "document.xml"), warn = FALSE,
                         encoding = "UTF-8"), collapse = "")
  expect_match(xml, "Jones")
  expect_match(xml, "Kothari")
  # caminho relativo: o arquivo deve ficar na pasta de trabalho do usuário
  pasta <- tempfile("relativo_")
  dir.create(pasta)
  withr::with_dir(pasta, gr_tabela(gr_dllp(gr_dados_exemplo("bancos")), "dllp.docx"))
  expect_true(file.exists(file.path(pasta, "dllp.docx")))
  expect_error(gr_tabela(res, file.path(tempfile(), "x.docx")), "pasta de destino")
})

test_that("qualidade dos accruals em janela móvel usa só os anos da janela", {
  r <- tibble::tibble(firma = 1L, ano = 2010:2016,
                      residuo_dd = c(1, -1, 2, -2, 3, NA, 5))
  aq <- gr_qualidade_accruals(r, n_min_anos = 3, janela = 3)
  # 2012: 2010-2012; 2013: 2011-2013; 2014: 2012-2014; 2016: 2014 e 2016 (n = 2, sai)
  expect_equal(aq$ano, 2012:2014)
  expect_equal(aq$aq_dd[aq$ano == 2013], stats::sd(c(-1, 2, -2)))
  expect_equal(aq$n_obs, c(3L, 3L, 3L))
  total <- gr_qualidade_accruals(r)
  expect_equal(total$aq_dd, stats::sd(c(1, -1, 2, -2, 3, 5)))
  expect_error(gr_qualidade_accruals(r, janela = 1), "janela")
  expect_error(gr_qualidade_accruals(r, n_min_anos = 4, janela = 3), "n_min_anos")
})

test_that("qualidade dos accruals aceita os resíduos de McNichols", {
  prep <- gr_preparar(dados)
  mc <- gr_mcnichols(prep, grupos = c("setor", "ano"))
  aq <- gr_qualidade_accruals(mc, janela = 5, coluna = "da_mcnichols")
  expect_named(aq, c("firma", "ano", "aq_dd", "n_obs"))
  expect_true(all(aq$n_obs >= 3 & aq$n_obs <= 5))
  expect_error(gr_qualidade_accruals(mc), "residuo_dd")
})

test_that("gr_tabela aceita substituir os argumentos padrão", {
  skip_if_not_installed("modelsummary")
  res <- suppressMessages(gr_estimar_todos(dados))
  expect_no_error(gr_tabela(res, tempfile(fileext = ".md"), stars = FALSE, title = "T"))
})

test_that("estrelas seguem 10%, 5% e 1% e a legenda vai como nota no Word", {
  skip_if_not_installed("modelsummary")
  df <- data.frame(part = c("estimates", "estimates", "gof"), term = c("x", "x", "Num.Obs."),
                   statistic = c("estimate", "std.error", ""), "M (1)" = c("0.5***", "(0.1)", "10"),
                   check.names = FALSE)
  md <- MAGER:::markdown_tabela(df, "T\u00EDtulo", MAGER:::estrelas_padrao)
  # asteriscos escapados: no Word saem literais, e não como lista ou itálico
  expect_true(any(startsWith(md, "Nota: \\*\\*\\* p < 0.01; \\*\\* p < 0.05; \\* p < 0.1")))
  expect_true(any(grepl("0\\.5\\*\\*\\*", md, fixed = TRUE)))
  expect_true(any(startsWith(md, "Table: T")))
  expect_equal(unname(MAGER:::estrelas_padrao), c(0.10, 0.05, 0.01))
})

test_that("Jones Modificado não perde o grupo com regressor colinear", {
  prep <- gr_preparar(dados)
  sel <- prep$setor == "Setor A" & prep$ano == 2016
  prep$ppe_esc[sel] <- 0.3
  j <- gr_jones(prep)
  jm <- gr_jones_modificado(prep)
  expect_equal(sum(!is.na(jm$da_jones_mod[jm$setor == "Setor A" & jm$ano == 2016])),
               sum(!is.na(j$da_jones[j$setor == "Setor A" & j$ano == 2016])))
})

test_that("gr_tabela recusa `output` e pede `arquivo`", {
  skip_if_not_installed("modelsummary")
  res <- suppressMessages(gr_estimar_todos(dados))
  expect_error(gr_tabela(res, output = "x.docx"), "arquivo")
})

test_that("PCLD ausente em t-1 não descarta o ano t no modelo de bancos", {
  b <- gr_dados_exemplo("bancos")
  alvo <- b$firma == b$firma[1] & b$ano == 2016
  b$pcld[alvo] <- NA
  prep <- gr_preparar_dllp(b, winsorizar = 0)
  expect_true(any(prep$firma == b$firma[1] & prep$ano == 2017))
  expect_false(any(prep$firma == b$firma[1] & prep$ano == 2016))
})

test_that("erros-padrão agrupados não dependem da ordem das linhas", {
  prep <- gr_preparar(dados)
  r1 <- suppressMessages(gr_estimar_todos(prep, preparar = FALSE, verbose = FALSE))
  prep2 <- as.data.frame(prep)[order(prep$ano, decreasing = TRUE), ]
  r2 <- suppressMessages(gr_estimar_todos(prep2, preparar = FALSE, verbose = FALSE))
  expect_equal(sqrt(diag(r1$vcov[[1]])), sqrt(diag(r2$vcov[[1]])), tolerance = 1e-10)
  expect_equal(sqrt(diag(r1$vcov[[4]])), sqrt(diag(r2$vcov[[4]])), tolerance = 1e-10)
  # data.frame com nomes de linha que não são 1..n
  m <- stats::lm(ta_esc ~ drec_esc, data = prep2)
  esperado <- sandwich::vcovCL(m, cluster = prep2$firma[!is.na(prep2$ta_esc) & !is.na(prep2$drec_esc)])
  expect_equal(MAGER:::vcov_cluster_firma(m, prep2), esperado)
})

test_that("diagnóstico de instrumentos fracos confere com o AER e com a teoria", {
  prep <- gr_preparar(dados)
  pk <- MAGER:::painel_kang_siva(prep)
  h <- pk[pk$setor == pk$setor[1] & pk$ano == 2020, ]
  h <- h[stats::complete.cases(h[, c("ta_esc", "inv_at1", "rec_prevista_esc", "ppe_esc",
                                     "rec_prevista_esc_t1", "ppe_esc_t1")]), ]
  dg <- MAGER:::diagnostico_iv(h)
  m <- AER::ivreg(ta_esc ~ inv_at1 + rec_prevista_esc + ppe_esc |
                    inv_at1 + rec_prevista_esc_t1 + ppe_esc_t1, data = h)
  f_aer <- summary(m, diagnostics = TRUE)$diagnostics[1:2, "statistic"]
  expect_equal(c(dg$f_rec, dg$f_ppe), unname(f_aer), tolerance = 1e-8)
  # Cragg-Donald nunca supera o menor F individual
  expect_lte(dg$cragg_donald, min(dg$f_rec, dg$f_ppe) + 1e-8)
})

test_that("F individual alto com previsões colineares é rejeitado por Cragg-Donald", {
  set.seed(7)
  n <- 40
  z1 <- rnorm(n); z2 <- rnorm(n)
  h <- tibble::tibble(inv_at1 = runif(n),
                      rec_prevista_esc_t1 = z1, ppe_esc_t1 = z2,
                      rec_prevista_esc = z1 + z2 + rnorm(n, sd = 0.5),
                      ppe_esc = z1 + z2 + rnorm(n, sd = 0.5))
  dg <- MAGER:::diagnostico_iv(h)
  expect_gt(min(dg$f_rec, dg$f_ppe), 10)
  expect_lt(dg$cragg_donald, 7.03)
})

test_that("gr_kang_siva aplica o critério escolhido e guarda o diagnóstico", {
  prep <- gr_preparar(dados)
  a <- gr_kang_siva(prep, verbose = FALSE)
  b <- gr_kang_siva(prep, criterio_iv = "f_individual", verbose = FALSE)
  dg <- attr(a, "diagnostico")
  expect_true(all(c("setor", "ano", "n_iv", "f_rec", "f_ppe", "cragg_donald", "sw_rec",
                    "sw_ppe", "aceito") %in% names(dg)))
  expect_equal(dg$aceito, dg$f_rec >= 10 & dg$f_ppe >= 10 & dg$cragg_donald >= 7.03)
  expect_lte(sum(!is.na(a$da_ks_iv)), sum(!is.na(b$da_ks_iv)))
  res <- suppressMessages(gr_estimar_todos(dados, verbose = FALSE))
  expect_s3_class(res$diagnostico_ks, "tbl_df")
  expect_output(print(res), "grupos aceitos")
})

test_that("variação da carteira não é calculada quando a base muda entre líquida e bruta", {
  b <- tibble::tibble(firma = 1L, ano = 2018:2021, fonte = "con",
                      ativo_total = 1000, carteira_credito = c(500, 520, 600, 640),
                      carteira_liquida = c(TRUE, TRUE, FALSE, FALSE),
                      pcld = -10, lucro_liquido = 20)
  p <- gr_preparar_dllp(b, winsorizar = 0)
  expect_equal(p$ano, c(2019L, 2021L))
  expect_equal(p$dcarteira_esc, c(20 / 500, 40 / 600))
  # base desconhecida (NA) não quebra a série; sem a coluna, nada muda
  b$carteira_liquida <- c(TRUE, NA, NA, TRUE)
  expect_equal(gr_preparar_dllp(b, winsorizar = 0)$ano, 2019:2021)
  b$carteira_liquida <- NULL
  expect_equal(gr_preparar_dllp(b, winsorizar = 0)$ano, 2019:2021)
  expect_false("carteira_liquida" %in% names(gr_preparar_dllp(b, winsorizar = 0)))
})

test_that("Kothari aceita o ROA do ano anterior", {
  prep <- gr_preparar(gr_dados_exemplo())
  expect_true("roa_t1" %in% names(prep))
  k0 <- gr_kothari(prep)
  k1 <- gr_kothari(prep, roa = "t-1")
  expect_equal(nrow(k0), nrow(k1))
  expect_false(isTRUE(all.equal(k0$da_kothari, k1$da_kothari)))
  # ROA de t-1 = lucro de t-1 / ativo de t-2, conferido numa firma
  d <- gr_dados_exemplo(); f <- d$firma[1]
  x <- d[d$firma == f, ]; x <- x[order(x$ano), ]
  esperado <- x$lucro_liquido[2] / x$ativo_total[1]
  prep0 <- gr_preparar(d, winsorizar = 0)
  obtido <- prep0$roa_t1[prep0$firma == f & prep0$ano == x$ano[3]]
  expect_equal(obtido, esperado, tolerance = 1e-12)
})

test_that("gr_preparar calcula as variáveis de Roychowdhury e de Paulo", {
  base <- tibble::tibble(
    ano = 2018:2021, setor = "S", fonte = "con",
    ativo_total = c(100, 120, 150, 160), contas_receber = 10, imobilizado = 30,
    receita = c(80, 90, 100, 120), lucro_liquido = c(5, 8, 6, 9), cfo = c(7, 6, 9, 8),
    estoques = c(10, 12, 14, 15), intangivel = c(1, 2, 3, 4),
    custo_vendas = c(-50, -55, -60, -70), despesas_vendas = c(-5, -6, -7, -8),
    despesas_administrativas = c(-6, -6, -7, -7)
  )
  # Firma 2: estoque vazio em um ano (ausente), intangível e despesa
  # administrativa vazios em todos os anos (zero), despesa com vendas vazia
  # em um ano (ausente).
  f2 <- base
  f2$estoques[2] <- NA
  f2$intangivel <- NA
  f2$despesas_administrativas <- NA
  f2$despesas_vendas[2] <- NA
  d <- dplyr::bind_rows(dplyr::mutate(base, firma = 1), dplyr::mutate(f2, firma = 2))
  p <- suppressMessages(gr_preparar(d, winsorizar = 0))
  p1 <- p[p$firma == 1, ]
  expect_equal(p1$ano, 2019:2021)
  r <- p1[p1$ano == 2021, ]
  a1 <- 150; a2 <- 120
  expect_equal(r$rec_esc, 120 / a1)
  expect_equal(r$rec_t1_esc, 100 / a1)
  expect_equal(r$drec_t1_esc, (100 - 90) / a1)
  expect_equal(r$int_esc, 4 / a1)
  expect_equal(r$prod_esc, (70 + 15 - 14) / a1)
  expect_equal(r$desp_esc, (8 + 7) / a1)
  expect_equal(r$roa2, (9 / a1)^2)
  expect_equal(r$dlucro_t1, (6 - 8) / a2)
  expect_equal(r$d_dlucro_t1, 1)
  expect_equal(r$dlucro_x_d, (6 - 8) / a2)
  expect_equal(r$cfo_t1_esc, 9 / a2)
  expect_equal(r$ta_t1_esc, (6 - 9) / a2)
  r20 <- p1[p1$ano == 2020, ]
  expect_equal(r20$int_esc, 3 / 120)
  expect_equal(r20$dlucro_t1, (8 - 5) / 100)
  expect_equal(r20$d_dlucro_t1, 0)
  expect_equal(r20$dlucro_x_d, 0)
  expect_equal(r20$desp_esc, (7 + 7) / 120)
  # Em 2019 não há t-2
  r19 <- p1[p1$ano == 2019, ]
  expect_true(is.na(r19$dlucro_t1) && is.na(r19$drec_t1_esc) && is.na(r19$ta_t1_esc))
  expect_equal(r19$desp_esc, (6 + 6) / 100)
  # Firma 2: vazio em parte dos anos é ausente; vazio em todos, zero
  p2 <- p[p$firma == 2, ]
  expect_equal(is.na(p2$prod_esc), c(TRUE, TRUE, FALSE))
  expect_equal(p2$prod_esc[3], (70 + 1) / a1)
  expect_equal(p2$int_esc, c(0, 0, 0))
  expect_equal(p2$desp_esc, c(NA, 7 / 120, 8 / a1))
  # Mudança de origem entre t-1 e t-2 interrompe as defasagens de t-1
  d2 <- dplyr::mutate(base, firma = 1)
  d2$fonte[1] <- "ind"
  p3 <- suppressMessages(gr_preparar(d2, winsorizar = 0))
  expect_true(is.na(p3$dlucro_t1[p3$ano == 2020]))
  expect_equal(p3$dlucro_t1[p3$ano == 2021], (6 - 8) / a2)
})

test_that("colunas ausentes desativam só o que depende delas", {
  d <- dados
  # Sem intangível: Roychowdhury segue, Paulo não
  expect_message(p <- gr_preparar(d[, setdiff(names(d), "intangivel")]), "modelo de Paulo")
  expect_gt(sum(!is.na(gr_roychowdhury(p)$ab_prod)), 0)
  expect_true(all(is.na(p$int_esc)))
  # Sem despesas com vendas: a coluna vale zero e as despesas ficam na outra
  expect_message(p <- gr_preparar(d[, setdiff(names(d), "despesas_vendas")]), "tratada como zero")
  expect_gt(sum(!is.na(gr_roychowdhury(p)$ab_desp)), 0)
  # Sem estoques: produção anormal e Paulo ficam de fora, despesas seguem
  expect_message(p <- gr_preparar(d[, setdiff(names(d), "estoques")]), "produ")
  ry <- gr_roychowdhury(p)
  expect_true(all(is.na(ry$ab_prod)))
  expect_gt(sum(!is.na(ry$ab_desp)), 0)
})

test_that("grupos sem graus de liberdade recebem NA, e não resíduo zero", {
  prep <- gr_preparar(dados)
  pl <- gr_paulo(prep, n_min = 5)
  expect_false(any(pl$da_paulo == 0, na.rm = TRUE))
  um <- prep[prep$setor == "Setor A" & prep$ano == 2020L, ][1:4, ]
  # Jones com intercepto: 4 parâmetros e 4 observações, ajuste exato
  expect_true(all(is.na(gr_jones(um, n_min = 1)$da_jones)))
  # Sem intercepto, sobra um grau de liberdade
  expect_false(anyNA(gr_jones(um, n_min = 1, intercepto = FALSE)$da_jones))
})

test_that("gr_paulo recusa resíduos de Roychowdhury repetidos", {
  prep <- gr_preparar(dados)
  ry <- gr_roychowdhury(prep)
  expect_error(gr_paulo(prep, roychowdhury = rbind(ry, ry[1, ])), "repetidos")
})

test_that("gr_estimar_todos aceita dados preparados com ab_prod ou sem as novas variáveis", {
  prep <- gr_preparar(dados)
  prep$ab_prod <- 1
  prep$ab_desp <- 1
  res <- suppressMessages(gr_estimar_todos(prep, preparar = FALSE))
  expect_true("Paulo (2007)" %in% names(res$modelos))
  antigo <- dplyr::select(gr_preparar(dados), -c(prod_esc, desp_esc, roa2))
  expect_message(res2 <- gr_estimar_todos(antigo, preparar = FALSE, verbose = FALSE),
                 "Roychowdhury e Paulo")
  expect_true(all(is.na(res2$da$da_paulo)) && all(is.na(res2$da$rem)))
  expect_gt(sum(!is.na(res2$da$da_jones)), 0)
})

test_that("os estoques somam o circulante e o longo prazo, nos dois planos de contas", {
  bpa <- tibble::tibble(
    cd_cvm = c(rep(1, 5), rep(2, 4)),
    dt_fim_exerc = as.Date("2018-12-31"),
    ordem_exerc = "\u00DALTIMO",
    cd_conta = c("1.01.04", "1.02.01", "1.02.01.04", "1.02.01.05", "1.02.01.05.01",
                 "1.01.04", "1.02.01.04", "1.02.01.05", "1.02.01.06"),
    ds_conta = c("Estoques", "Ativo Realiz\u00E1vel a Longo Prazo", "Contas a Receber", "Estoques",
                 "Estoques", "Estoques", "Estoques", "Ativos Biol\u00F3gicos", "Estoques em tr\u00E2nsito"),
    vl_conta = c(100, 999, 50, 30, 30, 200, 40, 7, 5)
  )
  e <- MAGER:::extrair_estoques(bpa)
  expect_equal(e$valor[e$cd_cvm == 1], 130)
  expect_equal(e$valor[e$cd_cvm == 2], 240)
  # Sem a linha do circulante, o total fica ausente
  e3 <- MAGER:::extrair_estoques(bpa[!(bpa$cd_cvm == 2 & bpa$cd_conta == "1.01.04"), ])
  expect_true(is.na(e3$valor[e3$cd_cvm == 2]))
  expect_true(all(c("estoques", "intangivel", "custo_vendas", "despesas_vendas",
                    "despesas_administrativas") %in% MAGER:::colunas_empresas))
  expect_true(all(c("custo_vendas", "despesas_vendas", "despesas_administrativas") %in%
                    MAGER:::colunas_fluxo_empresas))
})

test_that("gr_roychowdhury e gr_paulo reproduzem as regressões por grupo", {
  prep <- gr_preparar(dados)
  ry <- gr_roychowdhury(prep)
  g <- prep[prep$setor == "Setor C" & prep$ano == 2021L, ]
  m_prod <- stats::lm(prod_esc ~ inv_at1 + rec_esc + drec_esc + drec_t1_esc, data = g)
  m_desp <- stats::lm(desp_esc ~ inv_at1 + rec_t1_esc, data = g)
  m_cfo  <- stats::lm(cfo_esc ~ inv_at1 + rec_esc + drec_esc, data = g)
  o <- ry[ry$setor == "Setor C" & ry$ano == 2021L, ]
  o <- o[match(g$firma, o$firma), ]
  expect_equal(o$ab_prod, unname(stats::residuals(m_prod)))
  expect_equal(o$ab_desp, unname(stats::residuals(m_desp)))
  expect_equal(o$ab_cfo, unname(stats::residuals(m_cfo)))
  expect_equal(o$rem, o$ab_prod - o$ab_desp)

  pl <- gr_paulo(prep, roychowdhury = ry)
  h <- dplyr::left_join(prep, ry[, c("firma", "ano", "ab_prod", "ab_desp")], by = c("firma", "ano"))
  h <- h[h$setor == "Setor A", ]
  m <- stats::lm(ta_esc ~ rec_esc + ppe_esc + int_esc + roa + roa2 + dlucro_t1 + d_dlucro_t1 +
                   dlucro_x_d + cfo_t1_esc + ta_t1_esc + ab_prod + ab_desp, data = h)
  esperado <- stats::residuals(m)
  ok <- as.integer(names(esperado))
  obtido <- pl[pl$setor == "Setor A", ]
  obtido <- obtido$da_paulo[match(paste(h$firma[ok], h$ano[ok]), paste(obtido$firma, obtido$ano))]
  expect_equal(obtido, unname(esperado))
  expect_equal(sum(!is.na(pl$da_paulo[pl$setor == "Setor A"])), length(esperado))
  # O padrão (roychowdhury = NULL) estima os resíduos internamente, por setor
  expect_equal(gr_paulo(prep)$da_paulo,
               gr_paulo(prep, roychowdhury = gr_roychowdhury(prep, grupos = "setor"))$da_paulo)
  res <- suppressMessages(gr_estimar_todos(dados))
  expect_equal(res$da$da_paulo[match(paste(pl$firma, pl$ano), paste(res$da$firma, res$da$ano))],
               gr_paulo(prep)$da_paulo)
  # Grupo com menos observações que n_min recebe NA
  expect_true(all(is.na(gr_paulo(prep, roychowdhury = ry, n_min = 1e4)$da_paulo)))
})

test_that("sem as colunas de custos e despesas, Paulo e Roychowdhury ficam de fora", {
  d <- dados[, setdiff(names(dados), c("custo_vendas", "despesas_vendas"))]
  expect_message(expect_message(prep <- gr_preparar(d), "tratada como zero"), "Roychowdhury")
  res <- suppressMessages(gr_estimar_todos(d))
  expect_true(all(is.na(res$da$da_paulo)))
  expect_true(all(is.na(res$da$ab_prod)))
  expect_gt(sum(!is.na(res$da$da_jones)), 0)
  expect_false("Paulo (2007)" %in% names(res$modelos))
})
