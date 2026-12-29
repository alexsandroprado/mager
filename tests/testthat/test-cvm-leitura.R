# O arquivo de teste reproduz o formato real da DFP: Latin1, ";" como
# separador, ponto decimal, ESCALA_MOEDA, ÚLTIMO/PENÚLTIMO, contas
# hierárquicas e uma companhia com DFC consolidada pelo método direto e
# individual pelo indireto.
pasta <- test_path("fixtures")

test_that("leitura converte tipos, aplica a escala e escolhe consolidado ou individual", {
  bpa <- cvm_ler_demonstracao(2099, "BPA", "con_ind", pasta = pasta, baixar = FALSE)
  expect_type(bpa$cd_conta, "character")
  expect_type(bpa$vl_conta, "double")
  expect_type(bpa$cd_cvm, "integer")
  fontes <- dplyr::distinct(bpa, cd_cvm, fonte)
  expect_equal(fontes$fonte[fontes$cd_cvm == 1001L], "con")
  expect_equal(fontes$fonte[fontes$cd_cvm == 2002L], "ind")
  at <- cvm_extrair_codigo(bpa, "1")
  expect_equal(at$valor[at$cd_cvm == 1001L], 1000 * 1000)       # MIL -> reais
  expect_equal(at$valor[at$cd_cvm == 2002L], 1000 * 5000)       # UNIDADE
})

test_that("extração por código e por descrição não duplica contas filhas", {
  bpa <- cvm_ler_demonstracao(2099, "BPA", "con_ind", pasta = pasta, baixar = FALSE)
  cr <- cvm_extrair_codigo(bpa, "1.01.03")
  expect_equal(cr$valor[cr$cd_cvm == 1001L], 200000)
  cr2 <- cvm_extrair_conta(bpa, "^(Clientes|Contas a Receber)")
  expect_equal(cr2$valor[cr2$cd_cvm == 1001L], 200000)
  pen <- cvm_extrair_codigo(bpa, "1", exercicio = "penultimo")
  expect_equal(pen$valor[pen$cd_cvm == 1001L], 900000)
})

test_that("DFC não soma o CFO consolidado com o individual", {
  dfc <- cvm_ler_demonstracao(2099, "DFC", "con_ind", pasta = pasta, baixar = FALSE)
  cfo <- cvm_extrair_codigo(dfc, "6.01")
  expect_equal(cfo$valor[cfo$cd_cvm == 1001L], 70000)            # só o consolidado
  expect_equal(cfo$valor[cfo$cd_cvm == 2002L], 300000)
})

test_that("tipo 'con' lê só o consolidado", {
  bpa <- cvm_ler_demonstracao(2099, "BPA", "con", pasta = pasta, baixar = FALSE)
  expect_equal(unique(bpa$cd_cvm), 1001L)
})

test_that("arquivo ausente gera aviso e NULL quando não se pode baixar", {
  expect_warning(x <- cvm_ler_demonstracao(2098, "BPA", pasta = pasta, baixar = FALSE))
  expect_null(x)
})

test_that("arquivo atualizado na mesma sessão é lido de novo", {
  pasta_tmp <- tempfile("dfp_")
  dir.create(pasta_tmp)
  zip <- file.path(pasta_tmp, "dfp_cia_aberta_2099.zip")
  file.copy(file.path(pasta, "dfp_cia_aberta_2099.zip"), zip)
  f1 <- dplyr::distinct(cvm_ler_demonstracao(2099, "BPA", pasta = pasta_tmp, baixar = FALSE), cd_cvm, fonte)
  expect_equal(f1$fonte[f1$cd_cvm == 2002L], "ind")
  # a nova versão do arquivo traz balanço consolidado da companhia 2002
  file.copy(file.path(pasta, "variante", "dfp_cia_aberta_2099.zip"), zip, overwrite = TRUE)
  Sys.setFileTime(zip, Sys.time() + 60)
  f2 <- dplyr::distinct(cvm_ler_demonstracao(2099, "BPA", pasta = pasta_tmp, baixar = FALSE), cd_cvm, fonte)
  expect_equal(f2$fonte[f2$cd_cvm == 2002L], "con")
})

test_that("falha no download não apaga o arquivo já baixado", {
  destino <- tempfile(fileext = ".zip")
  writeLines("versao antiga", destino)
  ok <- suppressWarnings(MAGER:::baixar_arquivo(
    paste0("file://", tempfile("inexistente_")), destino, quiet = TRUE))
  expect_false(ok)
  expect_equal(readLines(destino), "versao antiga")
})

test_that("arquivo antigo é baixado de novo só se o servidor tiver versão nova", {
  arq <- tempfile()
  writeLines("x", arq)
  velho <- Sys.time() - 90 * 86400
  Sys.setFileTime(arq, velho)
  des <- MAGER:::desatualizado
  ano_atual <- as.integer(format(Sys.Date(), "%Y"))
  # sem consulta ao servidor: vale a regra dos anos recentes
  sem_rede <- function(url) as.POSIXct(NA)
  expect_true(des(arq, MAGER:::ano_recente(ano_atual - 3L), 30, "u", sem_rede))
  expect_false(des(arq, MAGER:::ano_recente(2015), 30, "u", sem_rede))
  # servidor com versão mais nova, mesmo de ano antigo: baixa
  expect_true(des(arq, FALSE, 30, "u", function(url) Sys.time() - 86400))
  # servidor sem novidade: não baixa e renova a data local
  expect_false(des(arq, TRUE, 30, "u", function(url) velho - 86400))
  expect_lt(as.numeric(difftime(Sys.time(), file.mtime(arq), units = "days")), 1)
  # arquivo recente, Inf ou ausente
  expect_false(des(arq, TRUE, 30, "u", function(url) stop("n\u00E3o deveria consultar")))
  expect_false(des(arq, TRUE, Inf))
  expect_true(des(tempfile(), FALSE, 30))
})

test_that("data do servidor é lida do cabeçalho em qualquer localidade", {
  skip_on_cran()
  # skip_if_offline() usa o pacote curl, que não é dependência do MAGER
  skip_if_not_installed("curl")
  skip_if_offline("dados.cvm.gov.br")
  d <- MAGER:::data_servidor(sprintf(MAGER:::url_dfp, 2023))
  expect_s3_class(d, "POSIXct")
  expect_false(is.na(d))
})

test_that("filtro de versão mantém a mais recente e linhas sem versão", {
  df <- tibble::tibble(cd_cvm = c(1L, 1L, 2L), dt_fim_exerc = as.Date("2023-12-31"),
                       versao = c(1L, 2L, NA), vl_conta = c(10, 20, 30))
  out <- MAGER:::manter_versao_recente(df)
  expect_equal(out$vl_conta, c(20, 30))
  expect_silent(vazio <- MAGER:::manter_versao_recente(df[0, ]))
  expect_equal(nrow(vazio), 0)
})

test_that("arquivo da CVM só com cabeçalho é lido sem avisos", {
  expect_silent(x <- cvm_ler_demonstracao(2099, "DFC_MI", "con", pasta = pasta, baixar = FALSE))
  expect_equal(nrow(x), 0)
})

test_that("linhas repetidas da CVM não são somadas", {
  base <- tibble::tibble(cd_cvm = 1L, dt_refer = "2023-12-31", versao = 1L,
                         ordem_exerc = "\u00DALTIMO", dt_ini_exerc = as.Date("2023-01-01"),
                         dt_fim_exerc = as.Date("2023-12-31"), cd_conta = c("3.01", "3.11"),
                         vl_conta = c(100, 10))
  # (i) demonstração repetida linha a linha
  expect_equal(nrow(MAGER:::remover_duplicatas(rbind(base, base))), 2)
  # (ii) mesmo exercício em dois documentos: fica o mais recente
  antigo <- dplyr::mutate(base, dt_refer = "2023-03-31", vl_conta = c(90, 9))
  out <- MAGER:::remover_duplicatas(rbind(antigo, base))
  expect_equal(out$vl_conta, c(100, 10))
  # (iii) duas datas de início: fica o período mais longo
  curto <- dplyr::mutate(base, dt_ini_exerc = as.Date("2023-01-21"), vl_conta = c(95, 9))
  out <- MAGER:::remover_duplicatas(rbind(curto, base))
  expect_equal(out$vl_conta, c(100, 10))
  # (iv) mesma conta com valores divergentes: conta descartada
  divergente <- dplyr::mutate(base, vl_conta = c(100, -5000))
  expect_message(out <- MAGER:::remover_duplicatas(rbind(base, divergente), "teste"),
                 "divergentes")
  expect_equal(out$cd_conta, "3.01")
  expect_equal(cvm_extrair_codigo(out, "3.01")$valor, 100)
})

test_that("PCLD: linha de crédito tem prioridade e plural é reconhecido", {
  linha <- function(cd, conta, ds, vl) tibble::tibble(cd_cvm = cd, dt_fim_exerc = as.Date("2023-12-31"),
    ordem_exerc = "\u00DALTIMO", cd_conta = conta, ds_conta = ds, vl_conta = vl)
  dre <- rbind(
    linha(1L, "3.02.03", "Provis\u00F5es para Opera\u00E7\u00F5es de Cr\u00E9dito", -50),
    linha(2L, "3.04.06.01", "Perdas com Ativos Financeiros", -7),
    linha(2L, "3.04.06.03", "Perda Esperada com Opera\u00E7\u00F5es de Cr\u00E9dito", -900),
    linha(3L, "3.04.06.01", "Perdas com Ativos Financeiros", -40),
    linha(4L, "3.04.06.01", "Perdas por Redu\u00E7\u00E3o ao Valor Recuper\u00E1vel de Empr\u00E9stimos e Adiantamentos", -80))
  p <- MAGER:::extrair_pcld(dre)
  p <- p[order(p$cd_cvm), ]
  expect_equal(p$valor, c(-50, -900, -40, -80))
})

test_that("carteira líquida de provisão entra; contas redutoras não", {
  linha <- function(conta, ds, vl) tibble::tibble(cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"),
    ordem_exerc = "\u00DALTIMO", cd_conta = conta, ds_conta = ds, vl_conta = vl)
  bpa <- rbind(
    linha("1.02.03.01", "Empr\u00E9stimos e Adiantamentos a Institui\u00E7\u00F5es Financeiras", 100),
    linha("1.02.03.02", "Empr\u00E9stimos e Adiantamentos a Clientes, L\u00EDquido de Provis\u00E3o para Perda", 380),
    linha("1.02.04.01", "Opera\u00E7\u00F5es de Cr\u00E9dito", 50),
    linha("1.02.04.02", "(-) Provis\u00E3o para Opera\u00E7\u00F5es de Cr\u00E9dito", -5),
    linha("1.02.04.03", "Provis\u00E3o para Perdas com Opera\u00E7\u00F5es de Cr\u00E9dito", -3))
  cart <- cvm_extrair_conta(bpa, MAGER:::padrao_carteira, MAGER:::excluir_carteira)
  expect_equal(cart$valor, 430)
})

test_that("DFC com os dois métodos no mesmo exercício não soma o CFO", {
  skip_if(!nzchar(Sys.which("zip")), "programa zip indispon\u00EDvel")
  pasta_tmp <- tempfile("dfc_")
  dir.create(pasta_tmp)
  # cópia do arquivo de teste em que a DFC pelo método direto da companhia
  # 1001 também aparece como indireto
  dir_x <- tempfile("x_")
  utils::unzip(file.path(pasta, "dfp_cia_aberta_2099.zip"), exdir = dir_x)
  md <- file.path(dir_x, "dfp_cia_aberta_DFC_MD_con_2099.csv")
  mi <- file.path(dir_x, "dfp_cia_aberta_DFC_MI_con_2099.csv")
  linhas_md <- readLines(md, encoding = "latin1")
  writeLines(c(readLines(mi, encoding = "latin1"), linhas_md[-1]), mi, useBytes = TRUE)
  zip_novo <- file.path(pasta_tmp, "dfp_cia_aberta_2099.zip")
  withr::with_dir(dir_x, utils::zip(zip_novo, list.files(dir_x), flags = "-q"))
  dfc <- cvm_ler_demonstracao(2099, "DFC", "con_ind", pasta = pasta_tmp, baixar = FALSE)
  cfo <- cvm_extrair_codigo(dfc, "6.01")
  expect_equal(cfo$valor[cfo$cd_cvm == 1001L], 70000)
})

test_that("BPA consolidado zerado não tira a prioridade do individual", {
  skip_if(!nzchar(Sys.which("zip")), "programa zip indisponível")
  dir_x <- tempfile("z_")
  utils::unzip(file.path(pasta, "dfp_cia_aberta_2099.zip"), exdir = dir_x)
  con <- file.path(dir_x, "dfp_cia_aberta_BPA_con_2099.csv")
  linhas <- readLines(con, encoding = "latin1")
  # zera todos os valores do consolidado da companhia 1001
  linhas[-1] <- sub(";[-0-9.]+;S$", ";0.0000000000;S", linhas[-1])
  writeLines(linhas, con, useBytes = TRUE)
  pasta_tmp <- tempfile("dfp_")
  dir.create(pasta_tmp)
  withr::with_dir(dir_x, utils::zip(file.path(pasta_tmp, "dfp_cia_aberta_2099.zip"),
                                    list.files(dir_x), flags = "-q"))
  bpa <- cvm_ler_demonstracao(2099, "BPA", "con_ind", pasta = pasta_tmp, baixar = FALSE)
  fontes <- dplyr::distinct(bpa, cd_cvm, fonte)
  expect_equal(fontes$fonte[fontes$cd_cvm == 1001L], "ind")
  at <- cvm_extrair_codigo(bpa, "1")
  expect_equal(at$valor[at$cd_cvm == 1001L], 900 * 1000)
})

test_that("exercício não anual exige confirmação pelo intervalo entre balanços", {
  f <- MAGER:::fluxo_nao_anual
  expect_false(f(30, 365))     # data de início da DRE preenchida errada
  expect_false(f(334, 365))
  expect_true(f(89, 90))       # exercício de janeiro a março
  expect_true(f(224, NA))      # companhia nova, sem balanço comparativo
  expect_true(f(454, 455))     # exercício de 15 meses
  expect_false(f(364, NA))
  expect_false(f(NA, 90))
  bpa <- tibble::tibble(cd_cvm = 1L, dt_refer = "2022-03-31",
                        ordem_exerc = c("ÚLTIMO", "PENÚLTIMO"),
                        dt_fim_exerc = as.Date(c("2022-03-31", "2021-12-31")))
  expect_equal(MAGER:::intervalo_balanco(bpa)$valor, 90)
})

test_that("Banco do Brasil: carteira e PCLD com a nomenclatura própria", {
  linha <- function(conta, ds, vl) tibble::tibble(cd_cvm = 1L, dt_fim_exerc = as.Date("2019-12-31"),
    ordem_exerc = "ÚLTIMO", cd_conta = conta, ds_conta = ds, vl_conta = vl)
  bpa <- rbind(linha("1.03.03", "Empréstimos a clientes líquidos", 580),
               linha("1.03.02", "Empréstimos a Instituições Financeiras", 90))
  expect_equal(cvm_extrair_conta(bpa, MAGER:::padrao_carteira, MAGER:::excluir_carteira)$valor, 580)
  dre <- rbind(linha("3.02.02", "Despesa com Perdas em Empréstimos a Clientes", -17),
               linha("3.02.03", "Despesa com Perdas em Empréstimos a instituições financeiras", -1.3),
               linha("3.04.06.03", "Provisões", -11.8))
  expect_equal(MAGER:::extrair_pcld(dre)$valor, -17)
})

test_that("cvm_auditar_conta aceita exclusões, como cvm_extrair_conta", {
  df <- tibble::tibble(cd_cvm = 1L, dt_fim_exerc = as.Date("2019-12-31"), ordem_exerc = "ÚLTIMO",
                       cd_conta = c("1.02.03.01", "1.02.03.02"),
                       ds_conta = c("Empréstimos a Clientes", "Empréstimos a Instituições Financeiras"),
                       vl_conta = c(500, 90))
  r <- cvm_auditar_conta(df, 1L, "Empr.stimos", excluir = "Institui")
  expect_equal(nrow(r), 1)
  expect_equal(attr(r, "valor"), 500)
  out <- utils::capture.output(print(r))
  expect_true(any(grepl("500", out)))
  expect_true(any(grepl("Contas mantidas", out)))
  # Sem impressão ao atribuir (nada de cat() fora do método print)
  expect_silent(r2 <- cvm_auditar_conta(df, 1L, "Empr.stimos"))
  expect_equal(attr(r2, "valor"), 590)
})

test_that("lucro do banco usa as operações continuadas quando a linha final vem zerada", {
  linha <- function(id, conta, ds, vl) tibble::tibble(cd_cvm = id, dt_fim_exerc = as.Date("2021-12-31"),
    ordem_exerc = "ÚLTIMO", cd_conta = conta, ds_conta = ds, vl_conta = vl)
  dre <- rbind(
    # Banco 1: linha final preenchida
    linha(1L, "3.07", "Lucro ou Prejuízo das Operações Continuadas", 90),
    linha(1L, "3.11", "Lucro ou Prejuízo Líquido Consolidado do Período", 100),
    linha(1L, "3.11.01", "Atribuído aos Sócios da Empresa Controladora", 95),
    # Banco 2: linha final zerada (caso do Banco Alfa em 2021)
    linha(2L, "3.07", "Lucro ou Prejuízo das Operações Continuadas", 73),
    linha(2L, "3.09", "Lucro ou Prejuízo antes das Participações e Contribuições Estatutárias", 73),
    linha(2L, "3.11", "Lucro ou Prejuízo Líquido Consolidado do Período", 0),
    # Banco 3: modelo de bancos, "Resultado Líquido das Operações Continuadas"
    linha(3L, "3.07", "Resultado Líquido das Operações Continuadas", 40),
    linha(3L, "3.09", "Lucro/Prejuízo Consolidado do Período", 0))
  l <- MAGER:::extrair_lucro_banco(dre)
  l <- l[order(l$cd_cvm), ]
  expect_equal(l$cd_cvm, 1:3)
  expect_equal(l$valor, c(100, 73, 40))
})

test_that("carteira volta ao bruto quando a provisão é conta-filha e fica marcada quando só há a líquida", {
  linha <- function(id, conta, ds, vl) tibble::tibble(cd_cvm = id, dt_fim_exerc = as.Date("2019-12-31"),
    ordem_exerc = "\u00DALTIMO", cd_conta = conta, ds_conta = ds, vl_conta = vl)
  bpa <- rbind(
    # Banco 1: só a carteira líquida, sem a provisão em conta-filha
    linha(1L, "1.02.03.02", "Empr\u00E9stimos e Adiantamentos a Clientes, L\u00EDquido de Provis\u00E3o para Perda", 380),
    # Banco 2: carteira bruta, com a provisão em conta irmã
    linha(2L, "1.02.04.04", "Opera\u00E7\u00F5es de Cr\u00E9dito", 600),
    linha(2L, "1.02.04.05", "(-) Provis\u00E3o para Perdas Esperadas Associadas ao Risco de Cr\u00E9dito", -30),
    # Banco 3: padrão do Banco Central, conta-mãe líquida com a provisão como filha,
    # no curto e no longo prazo
    linha(3L, "1.01.06", "Opera\u00E7\u00F5es de Cr\u00E9dito", 920),
    linha(3L, "1.01.06.01", "Setor Privado", 1006),
    linha(3L, "1.01.06.02", "(-) Provis\u00E3o para Oper. de Cr\u00E9dito de Liq. Duvidosa", -86),
    linha(3L, "1.02.01.03", "Opera\u00E7\u00F5es de Cr\u00E9dito", 500),
    linha(3L, "1.02.01.03.01", "Setor Privado", 540),
    linha(3L, "1.02.01.03.02", "(-) Provis\u00E3o para Oper. de Cr\u00E9dito de Liq. Duvidosa", -40))
  b <- MAGER:::extrair_carteira_banco(bpa)
  v <- b$valor[order(b$valor$cd_cvm), ]
  l <- b$liquida[order(b$liquida$cd_cvm), ]
  expect_equal(v$valor, c(380, 600, 1006 + 540))
  expect_equal(l$valor, c(1, 0, 0))
})

test_that("escala monetária trocada é corrigida pelo comparativo e pela sequência do ativo", {
  dt <- function(a) as.Date(paste0(a, "-12-31"))
  p <- tibble::tibble(
    cd_cvm = c(1L, 1L, 1L, 1L,  2L, 2L, 2L,  3L, 3L,  4L, 4L,  5L, 5L),
    ano    = c(2018:2021,        2017:2019,   2018:2019, 2018:2019, 2018:2019),
    fonte  = "ind",
    # 1: 2019 declarado em unidades com valores em milhares (Portuense)
    # 2: "UNIDADE" errado em 2017-2018 e "MIL" depois (NTS): prevalece "MIL"
    # 3: só o comparativo foi copiado sem conversão (Venture): nada muda
    # 4: dois documentos "UNIDADE" discordantes: ambíguo, anulado
    # 5: reapresentação (razão 0,9): nada muda
    ativo_total       = c(2261e3, 2137, 2300e3, 2400e3,  9988, 9845, 10.05e6,  155e6, 314e6,  500e3, 600,  1000, 1100),
    receita           = c(10e3, 9, 11e3, 12e3,  1, 1, 1e3,  1, 1,  5e3, 6,  50, 60),
    ativo_comparativo = c(NA, 2261, 2137e3, 2300e3,  NA, 9988, 9845e3,  NA, 155e9,  NA, 500,  NA, 900),
    dt_comparativo    = as.numeric(dt(c(2017, 2018, 2019, 2020,  2016, 2017, 2018,  2017, 2018,  2017, 2018,  2017, 2018))),
    fonte_comparativo = 0,
    escala_mil        = c(1, 0, 1, 1,  0, 0, 1,  0, 1,  0, 0,  1, 1),
    dt_fim_exerc      = dt(c(2018:2021, 2017:2019, 2018:2019, 2018:2019, 2018:2019)))
  expect_message(out <- MAGER:::corrigir_escala(p, c("ativo_total", "receita")),
                 "3 firmas-ano com escala.*2 com escala amb")
  out <- out[order(out$cd_cvm, out$ano), ]
  expect_equal(out$ativo_total[1:4], c(2261e3, 2137e3, 2300e3, 2400e3))
  expect_equal(out$receita[2], 9e3)
  expect_equal(out$ativo_total[5:7], c(9988e3, 9845e3, 10.05e6))
  expect_equal(out$ativo_total[8:9], c(155e6, 314e6))
  expect_true(all(is.na(out$ativo_total[10:11])))
  expect_equal(out$ativo_total[12:13], c(1000, 1100))
  expect_false(any(MAGER:::aux_escala %in% names(out)))
})

test_that("comparativo do documento é extraído com a origem e o ano do documento", {
  x <- MAGER:::painel_ano_empresas(2099, "con_ind", pasta, FALSE, comparativos = TRUE)
  expect_named(x, c("atual", "comparativo"))
  c1 <- x$comparativo[x$comparativo$cd_cvm == 1001, ]
  a1 <- x$atual[x$atual$cd_cvm == 1001, ]
  expect_equal(nrow(c1), 1)
  expect_equal(c1$dt_fim_exerc, as.Date("2098-12-31"))
  expect_equal(c1$ano_documento, 2099L)
  expect_equal(c1$fonte, a1$fonte)
  # O comparativo vem na mesma escala do exercício corrente (900 para 1.000)
  expect_equal(c1$ativo_total / a1$ativo_total, 0.9)
  expect_equal(c1$receita / a1$receita, 0.9)
  expect_equal(c1$cfo / a1$cfo, 0.9)
  # Sem comparativos, o formato de antes
  expect_s3_class(MAGER:::painel_ano_empresas(2099, "con_ind", pasta, FALSE), "data.frame")
})

test_that("valores reapresentados substituem os originais só no mesmo exercício e origem", {
  dt <- function(a) as.Date(paste0(a, "-12-31"))
  p <- tibble::tibble(
    cd_cvm = c(1L, 1L, 2L, 2L, 3L, 3L, 4L, 4L),
    ano = rep(2018:2019, 4),
    dt_fim_exerc = dt(rep(2018:2019, 4)),
    fonte = c("con", "con", "ind", "ind", "ind", "con", "ind", "ind"),
    ajuste_escala = c(0, 0, 0, 3, 0, 0, 0, NA),
    ativo_total = c(100, 120, 50e3, 60e3, 10, 11, 7, NA),
    receita = c(80, 90, 40e3, 45e3, 5, 6, 3, NA))
  comp <- tibble::tibble(
    cd_cvm = c(1L, 2L, 3L, 4L),
    dt_fim_exerc = dt(2018),
    fonte = c("con", "ind", "con", "ind"),
    ano_documento = 2019L,
    ativo_total = c(105, 55, 12, 8),
    receita = c(NA, 40, 6, 4))
  expect_message(out <- MAGER:::reapresentar(p, comp, c("ativo_total", "receita")),
                 "2 firmas-ano com valores reapresentados")
  out <- out[order(out$cd_cvm, out$ano), ]
  # 1: ativo reapresentado; receita sem comparativo fica a original
  expect_equal(out$ativo_total[1], 105)
  expect_equal(out$receita[1], 80)
  # 2: o documento de 2019 tinha a escala trocada (ajuste 3): o comparativo
  # também é corrigido
  expect_equal(out$ativo_total[3], 55e3)
  expect_equal(out$receita[3], 40e3)
  # 3: comparativo consolidado, original individual: nada muda
  expect_equal(out$ativo_total[5], 10)
  # 4: escala ambígua no documento seguinte: o comparativo não é usado
  expect_equal(out$ativo_total[7], 7)
  expect_equal(out$reapresentado, c(TRUE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE))
  # O último ano de cada firma não muda
  expect_equal(out$ativo_total[c(2, 4, 6)], c(120, 60e3, 11))
})

test_that("comparativo zerado não apaga os valores originais", {
  p <- tibble::tibble(cd_cvm = 1L, ano = 2018:2019, dt_fim_exerc = as.Date(c("2018-12-31", "2019-12-31")),
                      fonte = "con", ajuste_escala = 0, ativo_total = c(100, 110), receita = c(50, 60))
  comp <- tibble::tibble(cd_cvm = 1L, dt_fim_exerc = as.Date("2018-12-31"), fonte = "con",
                         ano_documento = 2019L, ativo_total = 0, receita = 0)
  expect_message(out <- MAGER:::reapresentar(p, comp, c("ativo_total", "receita")), "0 firmas-ano")
  expect_equal(out$ativo_total, c(100, 110))
  expect_equal(out$receita, c(50, 60))
})

test_that("firmas-ano com ativo simbólico saem do painel", {
  p <- tibble::tibble(firma = c(1L, 1L, 2L, 2L, 3L), ano = c(2010L, 2011L, 2010L, 2011L, 2011L),
                      ativo_total = c(1, 1, 2.1e6, 2.2e6, NA))
  expect_message(out <- MAGER:::excluir_ativo_simbolico(p, 1000), "2 firma")
  expect_equal(out$firma, c(2L, 2L, 3L))          # ativo ausente não é afetado
  expect_silent(out0 <- MAGER:::excluir_ativo_simbolico(p, 0))
  expect_equal(nrow(out0), 5)
  expect_equal(nrow(MAGER:::excluir_ativo_simbolico(p, 3e6)), 1)
  expect_error(cvm_painel(2099, ativo_minimo = -1), "ativo_minimo")
  expect_error(cvm_painel_financeiras(2099, ativo_minimo = NA), "ativo_minimo")
  expect_error(cvm_painel(2099, ativo_minimo = "mil"), "ativo_minimo")
})

test_that("cvm_exportar_layout() confere valores e ativo_minimo antes de baixar", {
  arq <- tempfile(fileext = ".xlsx")
  expect_error(cvm_exportar_layout(2099, arq, ativo_minimo = -1), "ativo_minimo")
  expect_error(cvm_exportar_layout(2099, arq, valores = "corrigidos"), "reapresentados")
  expect_false(file.exists(arq))
  expect_true(all(c("valores", "ativo_minimo") %in% names(formals(cvm_exportar_layout))))
})
