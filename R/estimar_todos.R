# Fórmula com efeitos fixos só para fatores com mais de um nível.
formula_ef <- function(base, dados, efeitos = c("setor", "ano")) {
  ef <- efeitos[vapply(efeitos, function(v) dplyr::n_distinct(dados[[v]]) > 1, logical(1))]
  if (length(ef) == 0) return(stats::as.formula(base))
  stats::as.formula(paste(base, "+", paste0("factor(", ef, ")", collapse = " + ")))
}

#' Estima todos os modelos de accruals discricionários
#'
#' Prepara os dados (opcional) e estima Jones, Jones Modificado (também
#' pareado pelo desempenho), Kothari, Kang e Sivaramakrishnan (IV), Kasznik,
#' Pae, Ball e Shivakumar, Dechow et al. (2012), Dechow e Dichev, McNichols,
#' as atividades reais anormais de Roychowdhury, o modelo de Paulo e as
#' medidas de suavização de Leuz, Nanda e Wysocki (2003). Também estima
#' versões agrupadas (pooled) de nove modelos, com efeitos fixos de setor e
#' ano, para reportar os coeficientes com [gr_tabela()].
#'
#' Os accruals discricionários usados na análise vêm das regressões por grupo
#' (setor-ano nos modelos da família Jones, nos que controlam o fluxo de caixa
#' e nos de Roychowdhury; setor nos de Dechow-Dichev, McNichols e Paulo, cujos
#' regressores de Roychowdhury também são estimados por setor, como em Mota,
#' 2018). O Jones Modificado pareado subtrai o accrual da firma do mesmo
#' setor-ano com o ROA de t mais próximo ([gr_pareamento_desempenho()]). As
#' versões agrupadas servem só para relatório e diagnóstico.
#'
#' @param dados Painel firma-ano (formato de [cvm_painel()] ou do layout) ou,
#'   com `preparar = FALSE`, o resultado de [gr_preparar()].
#' @param preparar Se `TRUE`, aplica [gr_preparar()] antes.
#' @inheritParams gr_preparar
#' @inheritParams gr_kang_siva
#' @param n_min_anos_aq Mínimo de anos por firma para a qualidade dos
#'   accruals.
#' @param n_min Número mínimo de observações completas por grupo em todos os
#'   modelos, exceto o de Paulo; vale também para as regressões de
#'   Roychowdhury por setor que fornecem os regressores do modelo de Paulo.
#' @param n_min_paulo Mínimo de observações por setor no modelo de Paulo.
#' @param n_min_anos_suavizacao Mínimo de anos por firma para as medidas de
#'   suavização.
#' @return Objeto da classe `gr_resultado`, uma lista com:
#'   * `dados`: painel preparado;
#'   * `da`: accruals discricionários por firma-ano (`da_jones`,
#'     `da_jones_mod`, `da_pareado`, `da_kothari`, `da_ks_iv`, `da_kasznik`,
#'     `da_pae`, `da_ball_shivakumar`, `da_dhks`, `da_mcnichols`,
#'     `da_paulo`), resíduo de Dechow-Dichev (`residuo_dd`) e atividades
#'     reais anormais (`ab_prod`, `ab_desp`, `ab_cfo`, `rem`,
#'     `rem_cfo_desp` e `rem_padronizado`; ver [gr_roychowdhury()]);
#'   * `aq`: qualidade dos accruals por firma (para a medida por firma-ano em
#'     janela móvel, use `gr_qualidade_accruals(res$da, janela = 5)`);
#'   * `suavizacao`: medidas de Leuz, Nanda e Wysocki (2003) por firma (ver
#'     [gr_suavizacao()]);
#'   * `modelos` e `vcov`: modelos agrupados e matrizes de covariância
#'     agrupadas por firma, usados por [gr_tabela()];
#'   * `diagnostico_ks`: diagnóstico de instrumentos fracos de cada grupo do
#'     modelo de Kang e Sivaramakrishnan (F de cada regressor, Cragg-Donald,
#'     Sanderson-Windmeijer e se o grupo foi aceito).
#' @seealso [gr_descritiva()], [gr_descontinuidade()] e [gr_grafico()] para a
#'   análise dos resultados; [gr_tabela()] para a tabela dos coeficientes.
#' @export
#' @examples
#' res <- gr_estimar_todos(gr_dados_exemplo())
#' res
#' head(res$da)
gr_estimar_todos <- function(dados, preparar = TRUE, exigir_receita_positiva = TRUE,
                             winsorizar = 0.01, n_min = 10, f_min = 10, cd_min = 7.03,
                             criterio_iv = c("ambos", "cragg_donald", "f_individual"),
                             n_min_anos_aq = 3, n_min_paulo = 30, n_min_anos_suavizacao = 5,
                             verbose = TRUE) {
  criterio_iv <- match.arg(criterio_iv)
  fontes <- cvm_fontes(dados)
  prep <- if (preparar) {
    gr_preparar(dados, exigir_receita_positiva = exigir_receita_positiva, winsorizar = winsorizar)
  } else {
    tibble::as_tibble(dplyr::ungroup(dados))
  }
  if (nrow(prep) == 0) stop("Nenhuma observa\u00E7\u00E3o restou ap\u00F3s a prepara\u00E7\u00E3o dos dados.", call. = FALSE)

  j  <- gr_jones(prep, n_min = n_min)
  jm <- gr_jones_modificado(prep, n_min = n_min)
  k  <- gr_kothari(prep, n_min = n_min)
  ks <- gr_kang_siva(prep, n_min = n_min, f_min = f_min, cd_min = cd_min, criterio_iv = criterio_iv,
                     winsorizar = winsorizar, verbose = verbose)
  dd <- gr_dechow_dichev(prep, n_min = n_min)
  mc <- gr_mcnichols(prep, n_min = n_min)
  pd <- gr_pareamento_desempenho(jm, prep)
  # Dados preparados por uma versão anterior do pacote podem não ter as
  # variáveis dos modelos com fluxo de caixa: esses modelos ficam de fora.
  vars_fluxo <- c("cfo_esc", "drec_dcr_esc", "dcfo_esc", "cfo_tm1_esc", "ta_tm1_esc",
                  "d_cfo_neg", "cfo_x_dneg", "ta_t1_esc", "dta_esc")
  tem_fluxo <- all(vars_fluxo %in% names(prep))
  if (tem_fluxo) {
    kz <- gr_kasznik(prep, n_min = n_min)
    pa <- gr_pae(prep, n_min = n_min)
    bs <- gr_ball_shivakumar(prep, n_min = n_min)
    dh <- gr_dechow_reversao(prep, n_min = n_min)
    sv <- gr_suavizacao(prep, n_min_anos = n_min_anos_suavizacao)
  } else {
    message("Os dados n\u00E3o t\u00EAm as vari\u00E1veis dos modelos com fluxo de caixa (prepare-os ",
            "com a vers\u00E3o atual de gr_preparar()); Kasznik, Pae, Ball e Shivakumar, ",
            "Dechow et al. (2012) e a suaviza\u00E7\u00E3o ficam sem estimativa.")
    vazio <- prep %>% select(firma, ano)
    kz <- mutate(vazio, da_kasznik = NA_real_)
    pa <- mutate(vazio, da_pae = NA_real_)
    bs <- mutate(vazio, da_ball_shivakumar = NA_real_)
    dh <- mutate(vazio, da_dhks = NA_real_)
    sv <- NULL
  }
  # Dados preparados por uma versão anterior do pacote podem não ter as
  # variáveis de Roychowdhury e Paulo: esses modelos ficam de fora.
  vars_ry <- c("prod_esc", "desp_esc", "cfo_esc", "inv_at1", "rec_esc", "drec_esc",
               "drec_t1_esc", "rec_t1_esc")
  vars_pl <- c("ta_esc", setdiff(vars_paulo, c("ab_prod", "ab_desp")))
  tem_paulo <- all(c(vars_ry, vars_pl) %in% names(prep))
  if (tem_paulo) {
    ry <- gr_roychowdhury(prep, n_min = n_min)
    # No modelo de Paulo, os resíduos de Roychowdhury vêm de regressões por
    # setor (Mota, 2018), e não por setor-ano como as medidas reportadas.
    ry_paulo <- gr_roychowdhury(prep, grupos = "setor", n_min = n_min)
    pl <- gr_paulo(prep, n_min = n_min_paulo, roychowdhury = ry_paulo)
  } else {
    message("Os dados n\u00E3o t\u00EAm as vari\u00E1veis de Roychowdhury e Paulo ",
            "(prepare-os com a vers\u00E3o atual de gr_preparar()); esses modelos ficam sem estimativa.")
    ry <- prep %>% select(firma, ano) %>%
      mutate(ab_prod = NA_real_, ab_desp = NA_real_, ab_cfo = NA_real_, rem = NA_real_,
             rem_cfo_desp = NA_real_, rem_padronizado = NA_real_)
    ry_paulo <- ry
    pl <- prep %>% select(firma, ano) %>% mutate(da_paulo = NA_real_)
  }

  chave <- c("firma", "ano")
  da <- j %>%
    left_join(select(jm, firma, ano, da_jones_mod), by = chave) %>%
    left_join(select(pd, firma, ano, da_pareado), by = chave) %>%
    left_join(select(k, firma, ano, da_kothari), by = chave) %>%
    left_join(select(ks, firma, ano, da_ks_iv), by = chave) %>%
    left_join(select(kz, firma, ano, da_kasznik), by = chave) %>%
    left_join(select(pa, firma, ano, da_pae), by = chave) %>%
    left_join(select(bs, firma, ano, da_ball_shivakumar), by = chave) %>%
    left_join(select(dh, firma, ano, da_dhks), by = chave) %>%
    left_join(select(mc, firma, ano, da_mcnichols), by = chave) %>%
    left_join(select(pl, firma, ano, da_paulo), by = chave) %>%
    left_join(select(dd, firma, ano, residuo_dd), by = chave) %>%
    left_join(select(ry, firma, ano, ab_prod, ab_desp, ab_cfo, rem, rem_cfo_desp, rem_padronizado),
              by = chave) %>%
    arrange(firma, ano)

  # Modelos agrupados (pooled) para a tabela
  painel_ks <- painel_kang_siva(prep, winsorizar)
  painel_dd <- prep %>% filter(dplyr::if_all(dplyr::all_of(vars_dd), is.finite))
  painel_paulo <- if (tem_paulo) {
    prep %>%
      select(-dplyr::any_of(c("ab_prod", "ab_desp"))) %>%
      left_join(select(ry_paulo, firma, ano, ab_prod, ab_desp), by = chave) %>%
      filter(is.finite(ta_esc), dplyr::if_all(dplyr::all_of(vars_paulo), is.finite))
  } else {
    prep[0, ]
  }
  ajustar <- function(f) tryCatch(f(), error = function(e) NULL)
  modelos <- list(
    "Jones (1991)" = ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_esc + ppe_esc", prep), data = prep)),
    "Kothari et al. (2005)" = ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_esc + ppe_esc + roa", prep), data = prep)),
    "Kang-Sivaramakrishnan (IV)" = if (nrow(painel_ks) > 0) ajustar(function() {
      f <- formula_ef("ta_esc ~ inv_at1 + rec_prevista_esc + ppe_esc", painel_ks)
      ins <- formula_ef("~ inv_at1 + rec_prevista_esc_t1 + ppe_esc_t1", painel_ks)
      AER::ivreg(stats::as.formula(paste(deparse(f, width.cutoff = 500L),
                                         "|", deparse(ins[[2]], width.cutoff = 500L))),
                 data = painel_ks)
    }),
    "Kasznik (1999)" = if (tem_fluxo) ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_dcr_esc + ppe_esc + dcfo_esc", prep), data = prep)),
    "Pae (2005)" = if (tem_fluxo) ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_esc + ppe_esc + cfo_esc + cfo_tm1_esc + ta_tm1_esc", prep),
      data = prep)),
    "Ball e Shivakumar (2006)" = if (tem_fluxo) ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_esc + ppe_esc + cfo_esc + d_cfo_neg + cfo_x_dneg", prep),
      data = prep)),
    "Dechow et al. (2012)" = if (tem_fluxo) ajustar(function() stats::lm(
      formula_ef("ta_esc ~ inv_at1 + drec_dcr_esc + ppe_esc + ta_t1_esc", prep), data = prep)),
    "McNichols (2002)" = if (nrow(painel_dd) > 0) ajustar(function() stats::lm(
      formula_ef("wca_dd ~ cfo_tm1_dd + cfo_t_dd + cfo_tp1_dd + drec_dd + ppe_dd", painel_dd),
      data = painel_dd)),
    "Paulo (2007)" = if (nrow(painel_paulo) > 0) ajustar(function() stats::lm(
      formula_ef(paste("ta_esc ~", paste(vars_paulo, collapse = " + ")), painel_paulo),
      data = painel_paulo))
  )
  dados_mod <- list(prep, prep, painel_ks, prep, prep, prep, prep, painel_dd, painel_paulo)
  manter <- !vapply(modelos, is.null, logical(1))
  vc <- Map(vcov_cluster_firma, modelos[manter], dados_mod[manter])

  structure(list(dados = prep, da = da, aq = gr_qualidade_accruals(dd, n_min_anos_aq),
                 suavizacao = sv, modelos = modelos[manter], vcov = vc,
                 diagnostico_ks = attr(ks, "diagnostico"), fontes_cvm = fontes),
            class = "gr_resultado")
}

#' @export
print.gr_resultado <- function(x, ...) {
  cat("Resultado de gr_estimar_todos()\n")
  cat("Observa\u00E7\u00F5es preparadas:", nrow(x$dados), "| firmas:", dplyr::n_distinct(x$dados$firma),
      "| anos:", paste(range(x$dados$ano), collapse = "-"), "\n\n")
  cols <- intersect(c("da_jones", "da_jones_mod", "da_pareado", "da_kothari", "da_ks_iv",
                      "da_kasznik", "da_pae", "da_ball_shivakumar", "da_dhks", "da_mcnichols",
                      "da_paulo", "residuo_dd"), names(x$da))
  cob <- vapply(cols, function(v) sum(!is.na(x$da[[v]])), numeric(1))
  cat("Observa\u00E7\u00F5es com accrual discricion\u00E1rio estimado:\n")
  print(cob)
  dg <- x$diagnostico_ks
  if (!is.null(dg) && nrow(dg) > 0) {
    cat("\nKang-Sivaramakrishnan: ", sum(dg$aceito), " de ", nrow(dg),
        " grupos aceitos no teste de instrumentos fracos (ver $diagnostico_ks).\n", sep = "")
  }
  if ("rem" %in% names(x$da)) {
    cat("\nAtividades reais anormais (Roychowdhury):", sum(!is.na(x$da$rem)),
        "firmas-ano com ab_prod e ab_desp\n")
  }
  cat("\nFirmas com qualidade dos accruals (Dechow-Dichev):", nrow(x$aq), "\n")
  if (!is.null(x$suavizacao)) {
    cat("Firmas com medidas de suaviza\u00E7\u00E3o (Leuz et al., 2003):", nrow(x$suavizacao), "\n")
  }
  cat("Use gr_tabela() para a tabela dos modelos e $da para os accruals.\n")
  resumo_fontes(x$fontes_cvm)
  invisible(x)
}

# Uma linha sobre os arquivos da CVM usados (data dos arquivos e onde ver os
# identificadores).
resumo_fontes <- function(f) {
  if (is.null(f) || nrow(f) == 0) return(invisible())
  datas <- dplyr::coalesce(f$baixado_em, f$conferido_em)
  anos <- f$ano[grepl("^dfp", f$arquivo) & !is.na(f$ano)]
  dfp <- if (length(anos) == 0) "arquivos" else if (min(anos) == max(anos)) paste("DFP", anos[1]) else
    paste0("DFP ", min(anos), " a ", max(anos))
  periodo <- if (all(is.na(datas))) NA_character_ else format(range(as.Date(datas), na.rm = TRUE), "%d/%m/%Y")
  cat("Dados da CVM: ", dfp, " (", nrow(f), if (nrow(f) == 1) " arquivo" else " arquivos",
      if (!anyNA(periodo)) paste0(", de ", if (periodo[1] == periodo[2]) periodo[1] else
        paste(periodo, collapse = " a ")), "); identificadores em cvm_fontes().\n", sep = "")
  invisible()
}

#' Modelo de provisão discricionária para créditos de liquidação duvidosa
#'
#' Estima, para instituições financeiras,
#' \deqn{PCLD_{it}/C_{i,t-1} = b_0 + b_1 \Delta C_{it}/C_{i,t-1} + b_2 LAP_{it}/C_{i,t-1} + \text{efeitos de ano} + e_{it}}
#' em que \eqn{C} é a carteira de crédito e \eqn{LAP} o lucro antes da PCLD.
#' O resíduo é a provisão discricionária (`dllp`).
#'
#' @details
#' Em instituições financeiras, a principal conta sujeita ao julgamento
#' gerencial é a provisão para créditos de liquidação duvidosa, e não os
#' accruals de capital de giro dos modelos da família Jones. Resíduos
#' positivos indicam provisionamento acima do esperado para a carteira e o
#' lucro do ano; negativos, abaixo do esperado. Como o lucro antes da PCLD é
#' regressor, o resíduo não capta a suavização (é ortogonal a esse lucro por
#' construção): a suavização aparece no coeficiente do lucro antes da PCLD,
#' cujo valor positivo é o indício esperado.
#'
#' A especificação original inclui créditos em atraso e baixas para
#' prejuízo, que não estão disponíveis de forma estruturada na DFP; podem
#' ser obtidos no IF.data do Banco Central. Os efeitos de ano controlam
#' choques macroeconômicos e mudanças de regime comuns a todas as
#' instituições. O modelo de perda esperada, porém, vale desde 2018 nas
#' demonstrações em IFRS (IFRS 9) e só desde 2025 nas elaboradas pelas
#' normas do Banco Central (Resolução CMN nº 4.966/2021); com os dois padrões
#' na amostra, os efeitos de ano não absorvem toda a mudança. Erros-padrão são agrupados por instituição; com poucas
#' instituições, leia a significância com cautela.
#'
#' @param dados Painel de instituições financeiras ou, com `preparar = FALSE`,
#'   o resultado de [gr_preparar_dllp()].
#' @param preparar Se `TRUE`, aplica [gr_preparar_dllp()] antes.
#' @inheritParams gr_preparar_dllp
#' @param efeitos_ano Se `TRUE`, inclui efeitos fixos de ano.
#' @param n_min Número mínimo de observações.
#' @return Objeto da classe `gr_dllp`: lista com `dados` (incluindo `dllp`),
#'   `modelo` e `vcov`.
#' @references
#' Beatty, A. L., Ke, B., & Petroni, K. R. (2002). Earnings management to
#' avoid earnings declines across publicly and privately held banks. *The
#' Accounting Review*, 77(3), 547-570.
#'
#' Kanagaretnam, K., Lobo, G. J., & Mathieu, R. (2003). Managerial incentives
#' for income smoothing through bank loan loss provisions. *Review of
#' Quantitative Finance and Accounting*, 20(1), 63-80.
#' @seealso [gr_descritiva()] e [gr_grafico()] para a análise da provisão
#'   discricionária.
#' @export
#' @examples
#' res <- gr_dllp(gr_dados_exemplo("bancos"))
#' res
gr_dllp <- function(dados, preparar = TRUE, pcld_positiva = FALSE, carteira_min = 0.05,
                    winsorizar = 0.01, efeitos_ano = TRUE, n_min = 10) {
  fontes <- cvm_fontes(dados)
  prep <- if (preparar) {
    gr_preparar_dllp(dados, pcld_positiva = pcld_positiva, carteira_min = carteira_min,
                     winsorizar = winsorizar)
  } else {
    tibble::as_tibble(dplyr::ungroup(dados))
  }
  checar_preparado(prep, c("pcld_esc", "dcarteira_esc", "lucropre_esc"), "gr_dllp()")
  ok <- with(prep, is.finite(pcld_esc) & is.finite(dcarteira_esc) & is.finite(lucropre_esc))
  if (sum(ok) < n_min) {
    stop("gr_dllp(): s\u00F3 ", sum(ok), " observa\u00E7\u00F5es completas (m\u00EDnimo ", n_min, ").", call. = FALSE)
  }
  base <- "pcld_esc ~ dcarteira_esc + lucropre_esc"
  f <- if (efeitos_ano) formula_ef(base, prep[ok, ], "ano") else stats::as.formula(base)
  mod <- stats::lm(f, data = prep[ok, ])
  prep$dllp <- NA_real_
  prep$dllp[ok] <- stats::residuals(mod)
  structure(list(dados = prep, modelo = mod,
                 vcov = sandwich::vcovCL(mod, cluster = prep$firma[ok], type = "HC1"),
                 fontes_cvm = fontes),
            class = "gr_dllp")
}

#' @export
print.gr_dllp <- function(x, ...) {
  cat("Resultado de gr_dllp()\n")
  cat("Observa\u00E7\u00F5es:", stats::nobs(x$modelo), "| institui\u00E7\u00F5es:",
      dplyr::n_distinct(x$dados$firma[!is.na(x$dados$dllp)]), "\n\n")
  ct <- coef_agrupado(x$modelo, x$vcov)
  print(ct[!startsWith(ct$termo, "factor("), ], row.names = FALSE)
  cat("\n(erros-padr\u00E3o agrupados por institui\u00E7\u00E3o; efeitos de ano omitidos)\n")
  resumo_fontes(x$fontes_cvm)
  invisible(x)
}

# Coeficientes com erros-padrão da matriz informada.
coef_agrupado <- function(modelo, vcov) {
  b <- stats::coef(modelo)
  ep <- sqrt(diag(vcov))[names(b)]
  t <- b / ep
  data.frame(termo = names(b), estimativa = unname(b), erro_padrao = unname(ep),
             t = unname(t), p_valor = unname(2 * stats::pt(-abs(t), df = stats::df.residual(modelo))),
             stringsAsFactors = FALSE)
}

mapa_coef <- c(
  "(Intercept)"         = "Intercepto",
  "inv_at1"             = "1 / Ativo(t-1) (ativo em milh\u00F5es)",
  "drec_esc"            = "\u0394Receita / Ativo(t-1)",
  "drec_dcr_esc"        = "(\u0394Receita - \u0394Contas a Receber) / Ativo(t-1)",
  "rec_esc"             = "Receita / Ativo(t-1)",
  "ppe_esc"             = "Imobilizado / Ativo(t-1)",
  "int_esc"             = "Intang\u00EDvel / Ativo(t-1)",
  "roa"                 = "ROA",
  "cfo_esc"             = "CFO / Ativo(t-1)",
  "dcfo_esc"            = "\u0394CFO / Ativo(t-1)",
  "d_cfo_neg"           = "D (CFO < 0)",
  "cfo_x_dneg"          = "CFO / Ativo(t-1) x D (CFO < 0)",
  "cfo_tm1_esc"         = "CFO(t-1) / Ativo(t-1)",
  "ta_tm1_esc"          = "Accruals totais(t-1) / Ativo(t-1)",
  "roa2"                = "ROA ao quadrado",
  "dlucro_t1"           = "\u0394Lucro(t-1) / Ativo(t-2)",
  "d_dlucro_t1"         = "D (\u0394Lucro(t-1) < 0)",
  "dlucro_x_d"          = "\u0394Lucro(t-1) x D",
  "cfo_t1_esc"          = "CFO(t-1) / Ativo(t-2)",
  "ta_t1_esc"           = "Accruals totais(t-1) / Ativo(t-2)",
  "ab_prod"             = "Produ\u00E7\u00E3o anormal",
  "ab_desp"             = "Despesas anormais",
  "rec_prevista_esc"    = "Contas a Receber previstas / Ativo(t-1)",
  "cfo_tm1_dd"          = "CFO(t-1) / Ativo m\u00E9dio(t)",
  "cfo_t_dd"            = "CFO(t) / Ativo m\u00E9dio(t)",
  "cfo_tp1_dd"          = "CFO(t+1) / Ativo m\u00E9dio(t)",
  "drec_dd"             = "\u0394Receita / Ativo m\u00E9dio(t)",
  "ppe_dd"              = "Imobilizado / Ativo m\u00E9dio(t)",
  "dcarteira_esc"       = "\u0394Carteira de Cr\u00E9dito / Carteira(t-1)",
  "lucropre_esc"        = "Lucro antes da PCLD / Carteira(t-1)"
)

#' Tabela dos modelos com erros-padrão agrupados por firma
#'
#' Gera, com o pacote modelsummary, a tabela dos modelos agrupados (pooled)
#' de [gr_estimar_todos()] ou do modelo de [gr_dllp()]. Os erros-padrão são
#' agrupados por firma, porque num painel a mesma companhia aparece em vários
#' anos e os erros comuns de MQO subestimam a incerteza. Efeitos fixos de
#' setor e ano são omitidos da exibição. As estrelas seguem os níveis usuais
#' de 10%, 5% e 1% (`*`, `**` e `***`), e não o padrão do modelsummary.
#'
#' Em Word (`.docx`), a tabela é montada pelo próprio pacote e convertida
#' pelo pandoc, que acompanha o RStudio e o Positron; não é preciso o pacote
#' R `pandoc`.
#'
#' @param resultado Objeto de [gr_estimar_todos()] ou [gr_dllp()].
#' @param arquivo Caminho de saída (`.html`, `.docx`, `.tex`, `.md`...) ou
#'   `NULL` para exibir na tela.
#' @param ... Argumentos adicionais para [modelsummary::modelsummary()]; os
#'   informados aqui (por exemplo, `stars`, `title` ou `coef_map`)
#'   substituem os padrões do pacote.
#' @param modelos Para o resultado de [gr_estimar_todos()], nomes ou
#'   posições dos modelos agrupados a incluir (por exemplo,
#'   `c("Jones (1991)", "Kasznik (1999)")`); `NULL` inclui todos. Os nomes
#'   estão em `names(res$modelos)`.
#' @return Objeto do modelsummary (ou o caminho do arquivo).
#' @export
#' @examples
#' res <- gr_estimar_todos(gr_dados_exemplo(n_firmas = 60))
#' if (requireNamespace("modelsummary", quietly = TRUE)) {
#'   # Só os modelos que controlam o fluxo de caixa; sem `modelos`, todos
#'   gr_tabela(res, modelos = c("Kasznik (1999)", "Pae (2005)", "Ball e Shivakumar (2006)"))
#' }
#' \donttest{
#' # Em Word (requer o pandoc)
#' if (requireNamespace("modelsummary", quietly = TRUE) &&
#'     requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available()) {
#'   gr_tabela(res, tempfile(fileext = ".docx"))
#' }
#' }
gr_tabela <- function(resultado, arquivo = NULL, ...) {
  if (!requireNamespace("modelsummary", quietly = TRUE)) {
    stop("Instale o pacote modelsummary para gerar a tabela.", call. = FALSE)
  }
  # Os métodos de ivreg (summary, tidy) ficam no AER. Num resultado salvo
  # com saveRDS() e lido em nova sessão, o AER ainda não foi carregado e o
  # modelsummary não reconheceria o modelo de Kang e Sivaramakrishnan.
  loadNamespace("AER")
  UseMethod("gr_tabela")
}

# Níveis de significância usuais na literatura contábil (10%, 5% e 1%). O
# padrão do modelsummary (+ 10%, * 5%, ** 1%, *** 0,1%) atribuiria menos
# estrelas que o convencional aos mesmos p-valores.
estrelas_padrao <- c("*" = 0.10, "**" = 0.05, "***" = 0.01)

# Gera a tabela com o modelsummary no formato indicado pela extensão de
# `arquivo` (ou no visualizador, se `arquivo = NULL`). Argumentos passados
# em `...` substituem os padrões do pacote.
tabela_modelsummary <- function(modelos, vcov, titulo, arquivo, ...) {
  if ("output" %in% names(list(...))) {
    stop("Use o argumento `arquivo` (e n\u00E3o `output`) para indicar a sa\u00EDda.", call. = FALSE)
  }
  args <- utils::modifyList(
    list(models = modelos, vcov = vcov, coef_map = mapa_coef, stars = estrelas_padrao,
         gof_omit = "AIC|BIC|Log.Lik|F|RMSE|Std.Errors", title = titulo),
    list(...))
  eh_docx <- !is.null(arquivo) && tolower(tools::file_ext(arquivo)) == "docx"
  if (!eh_docx) {
    return(do.call(modelsummary::modelsummary,
                   c(args, list(output = if (is.null(arquivo)) "default" else arquivo))))
  }
  # Word: o modelsummary (via tinytable) exige o pacote R 'pandoc' e, mesmo
  # com ele, comprime as colunas e transforma a legenda das estrelas em
  # lista. A tabela é montada aqui em Markdown e convertida pelo pandoc do
  # sistema (incluído no RStudio e no Positron).
  if (!requireNamespace("rmarkdown", quietly = TRUE) || !rmarkdown::pandoc_available()) {
    stop("Para gerar .docx, \u00E9 preciso o pandoc (https://pandoc.org), que j\u00E1 vem ",
         "com o RStudio e o Positron. Alternativa: gere .html ou .xlsx.", call. = FALSE)
  }
  destino <- caminho_absoluto(arquivo)
  titulo_final <- args$title
  args$title <- NULL
  df <- do.call(modelsummary::modelsummary, c(args, list(output = "data.frame")))
  md <- tempfile(fileext = ".md")
  on.exit(unlink(md), add = TRUE)
  writeLines(enc2utf8(markdown_tabela(df, titulo_final, args$stars)), md, useBytes = TRUE)
  rmarkdown::pandoc_convert(md, to = "docx", from = "markdown", output = destino,
                            options = "--columns=40")
  invisible(destino)
}

# Escapa a pontuação ASCII para que o pandoc trate o texto literalmente
# (asteriscos de significância, sinais, barras, colchetes etc.).
escapar_md <- function(x) gsub("([!-/:-@\\[-`{-~])", "\\\\\\1", enc2utf8(x), perl = TRUE)

# Monta a tabela em Markdown a partir do data.frame do modelsummary.
markdown_tabela <- function(df, titulo, estrelas) {
  modelos <- setdiff(names(df), c("part", "term", "statistic"))
  # Rótulo só na primeira linha de cada termo (estimativa); as linhas
  # seguintes (erro-padrão, p-valor etc.) ficam sem rótulo.
  rotulo <- ifelse(duplicated(paste(df$part, df$term, sep = "\r")), "", df$term)
  celulas <- cbind(rotulo, as.matrix(df[modelos]))
  celulas[is.na(celulas)] <- ""
  linha <- function(x) paste0("| ", paste(x, collapse = " | "), " |")
  corpo <- apply(matrix(escapar_md(celulas), nrow = nrow(celulas)), 1, linha)
  # Larguras relativas pelo número de hífens: a coluna de cada modelo cabe a
  # maior célula e a maior palavra do cabeçalho; a de rótulos, até 28.
  maior_palavra <- vapply(strsplit(modelos, "\\s+"), function(p) max(nchar(p)), numeric(1))
  maior_celula <- apply(celulas[, -1, drop = FALSE], 2, function(x) max(nchar(x), 0))
  largura <- c(min(max(nchar(rotulo), 10), 28), pmax(maior_palavra, maior_celula) + 3)
  separador <- paste0("|:", strrep("-", largura[1]), "|",
                      paste0(":", strrep("-", largura[-1]), ":", collapse = "|"), "|")
  nota <- character()
  if (is.numeric(estrelas) && length(estrelas) > 0) {
    ordem <- order(estrelas)
    nota <- paste0("Nota: ", paste(escapar_md(names(estrelas)[ordem]), "p <",
                                   format(estrelas[ordem], scientific = FALSE),
                                   collapse = "; "), ".")
  } else if (isTRUE(estrelas)) {
    nota <- "Nota: \\+ p < 0.1; \\* p < 0.05; \\*\\* p < 0.01; \\*\\*\\* p < 0.001."
  }
  c(linha(c(" ", escapar_md(modelos))), separador, corpo, "",
    if (!is.null(titulo)) c(paste("Table:", escapar_md(titulo)), ""),
    nota)
}

#' @rdname gr_tabela
#' @export
gr_tabela.gr_resultado <- function(resultado, arquivo = NULL, ..., modelos = NULL) {
  mods <- resultado$modelos
  vc <- resultado$vcov
  if (!is.null(modelos)) {
    idx <- if (is.numeric(modelos)) modelos else match(modelos, names(mods))
    if (anyNA(idx) || any(idx < 1 | idx > length(mods)) || length(idx) == 0) {
      stop("gr_tabela(): modelos dispon\u00EDveis: ", paste(names(mods), collapse = "; "), ".",
           call. = FALSE)
    }
    mods <- mods[idx]
    vc <- vc[idx]
  }
  tabela_modelsummary(
    mods, unname(vc),
    paste("Modelos de accruals discricion\u00E1rios (amostra agrupada; efeitos fixos de",
          "setor e ano omitidos; erros-padr\u00E3o agrupados por firma entre par\u00EAnteses)"),
    arquivo, ...)
}

#' @export
gr_tabela.gr_dllp <- function(resultado, arquivo = NULL, ...) {
  tabela_modelsummary(
    stats::setNames(list(resultado$modelo), "PCLD discricion\u00E1ria"), list(resultado$vcov),
    paste("Modelo de provis\u00E3o discricion\u00E1ria para cr\u00E9ditos de liquida\u00E7\u00E3o duvidosa",
          "(efeitos de ano omitidos; erros-padr\u00E3o agrupados por institui\u00E7\u00E3o)"),
    arquivo, ...)
}
