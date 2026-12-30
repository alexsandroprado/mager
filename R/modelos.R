# Erro informativo se faltarem variáveis calculadas por gr_preparar().
checar_preparado <- function(dados, vars, fun) {
  faltam <- setdiff(vars, names(dados))
  if (length(faltam) > 0) {
    stop(fun, ": faltam as vari\u00E1veis ", paste(faltam, collapse = ", "),
         ". Use gr_preparar() antes.", call. = FALSE)
  }
}

# Resultado vazio com as colunas-chave e a coluna do accrual.
resultado_vazio <- function(dados, coluna) {
  out <- dados[0, intersect(c("firma", "ano", "setor"), names(dados))]
  out[[coluna]] <- double()
  out
}

#' Modelo de Jones (1991)
#'
#' Estima, por grupo (por padrão, setor-ano), a regressão
#' \deqn{TA_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + a_2 \Delta REV_{it}/A_{i,t-1} + a_3 PPE_{it}/A_{i,t-1} + e_{it}}
#' e devolve o resíduo como accrual discricionário (`da_jones`).
#'
#' @details
#' Jones (1991) modela os accruals "normais" como função do nível de
#' atividade (variação da receita) e do imobilizado, que gera a despesa de
#' depreciação (accrual negativo). A estimação cross-sectional por setor-ano
#' supõe que firmas do mesmo setor e ano compartilham a mesma "tecnologia" de
#' geração de accruals (DeFond e Jiambalvo, 1994). Limitação conhecida: o
#' modelo trata toda a receita como não discricionária, o que motivou o
#' Jones Modificado ([gr_jones_modificado()]).
#'
#' A especificação original de Jones (1991) não tem intercepto; aqui ele é
#' incluído por padrão, como em Kothari, Leone e Wasley (2005). Use
#' `intercepto = FALSE` para a forma original.
#'
#' @param dados Painel preparado por [gr_preparar()].
#' @param grupos Colunas que definem os grupos de estimação.
#' @param n_min Número mínimo de observações completas por grupo.
#' @param intercepto Se `TRUE`, inclui intercepto.
#' @return Tibble com `firma`, `ano`, `setor` e `da_jones`. Grupos com menos
#'   de `n_min` observações completas recebem `NA`.
#' @references
#' Jones, J. J. (1991). Earnings management during import relief
#' investigations. *Journal of Accounting Research*, 29(2), 193-228.
#'
#' DeFond, M. L., & Jiambalvo, J. (1994). Debt covenant violation and
#' manipulation of accruals. *Journal of Accounting and Economics*, 17(1-2),
#' 145-176.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_jones(prep))
gr_jones <- function(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE) {
  vars <- c("ta_esc", "inv_at1", "drec_esc", "ppe_esc")
  checar_preparado(dados, c(vars, grupos), "gr_jones()")
  form <- if (intercepto) ta_esc ~ inv_at1 + drec_esc + ppe_esc else ta_esc ~ inv_at1 + drec_esc + ppe_esc - 1
  if (nrow(dados) == 0) return(resultado_vazio(dados, "da_jones"))
  por_grupo(colunas_modelo(dados, vars, grupos), grupos, function(d) {
    d$da_jones <- residuos_alinhados(d, vars, function(x) stats::lm(form, data = x), n_min)
    d
  }) %>% select(firma, ano, setor, da_jones)
}

#' Modelo de Jones Modificado (Dechow, Sloan e Sweeney, 1995)
#'
#' Estima os coeficientes com a especificação de Jones (1991) e recalcula o
#' valor ajustado substituindo \eqn{\Delta REV} por \eqn{\Delta REV - \Delta REC}
#' (variação da receita menos variação das contas a receber). O accrual
#' discricionário é `da_jones_mod`.
#'
#' @details
#' A ideia é que vendas a prazo são mais fáceis de manipular do que vendas à
#' vista; o componente "normal" dos accruals deve refletir só o crescimento
#' das vendas recebidas em caixa. Em simulações, Dechow, Sloan e Sweeney
#' (1995) mostram que essa versão tem mais poder para detectar manipulação
#' de receitas.
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_jones_mod`.
#' @references
#' Dechow, P. M., Sloan, R. G., & Sweeney, A. P. (1995). Detecting earnings
#' management. *The Accounting Review*, 70(2), 193-225.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_jones_modificado(prep))
gr_jones_modificado <- function(dados, grupos = c("setor", "ano"), n_min = 10,
                                intercepto = TRUE) {
  vars <- c("ta_esc", "inv_at1", "drec_esc", "ppe_esc")
  checar_preparado(dados, c(vars, "dcr_esc", grupos), "gr_jones_modificado()")
  form <- if (intercepto) ta_esc ~ inv_at1 + drec_esc + ppe_esc else ta_esc ~ inv_at1 + drec_esc + ppe_esc - 1
  if (nrow(dados) == 0) return(resultado_vazio(dados, "da_jones_mod"))
  por_grupo(colunas_modelo(dados, c(vars, "dcr_esc"), grupos), grupos, function(d) {
    d$da_jones_mod <- NA_real_
    ok <- rowSums(!is.finite(as.matrix(d[, vars]))) == 0
    if (sum(ok) < n_min) return(d)
    cf <- stats::coef(stats::lm(form, data = d[ok, , drop = FALSE]))
    # Coeficiente ausente ou NA (regressor colinear no grupo, que o lm()
    # descarta) contribui com zero, como na previsão do próprio lm().
    b <- function(nome) if (nome %in% names(cf) && !is.na(cf[[nome]])) cf[[nome]] else 0
    ajustado <- b("(Intercept)") + b("inv_at1") * d$inv_at1 +
      b("drec_esc") * (d$drec_esc - d$dcr_esc) + b("ppe_esc") * d$ppe_esc
    d$da_jones_mod <- d$ta_esc - ajustado
    d
  }) %>% select(firma, ano, setor, da_jones_mod)
}

#' Modelo de Kothari, Leone e Wasley (2005)
#'
#' Acrescenta o retorno sobre o ativo (ROA) ao modelo de Jones e devolve o
#' resíduo como accrual discricionário (`da_kothari`).
#'
#' @details
#' O desempenho operacional está correlacionado com os accruals por razões
#' econômicas, não discricionárias. Se a amostra de interesse tem desempenho
#' diferente da de controle, os modelos de Jones e Jones Modificado tendem a
#' rejeitar a hipótese nula de ausência de gerenciamento com frequência
#' excessiva. A solução linear de Kothari, Leone e Wasley (2005) inclui o ROA
#' como regressor; a alternativa é parear cada firma com outra de ROA
#' semelhante.
#'
#' Como os accruals totais são o lucro menos o CFO, o ROA do próprio ano
#' contém o lucro que compõe a variável dependente, inclusive a parcela
#' discricionária: parte do ganho de R² é mecânica, e o modelo pode absorver
#' parte do gerenciamento. O ROA do ano anterior (`roa = "t-1"`, lucro de t-1
#' sobre o ativo de t-2) evita esse componente, ao custo de controlar pior o
#' desempenho corrente.
#'
#' @inheritParams gr_jones
#' @param roa `"t"` (padrão) para o ROA do ano ou `"t-1"` para o do ano
#'   anterior.
#' @return Tibble com `firma`, `ano`, `setor` e `da_kothari`.
#' @references
#' Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance matched
#' discretionary accrual measures. *Journal of Accounting and Economics*,
#' 39(1), 163-197.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_kothari(prep))
gr_kothari <- function(dados, grupos = c("setor", "ano"), n_min = 10, roa = c("t", "t-1")) {
  roa <- match.arg(roa)
  v_roa <- if (roa == "t") "roa" else "roa_t1"
  vars <- c("ta_esc", "inv_at1", "drec_esc", "ppe_esc", v_roa)
  checar_preparado(dados, c(vars, grupos), "gr_kothari()")
  if (nrow(dados) == 0) return(resultado_vazio(dados, "da_kothari"))
  form <- stats::reformulate(c("inv_at1", "drec_esc", "ppe_esc", v_roa), response = "ta_esc")
  por_grupo(colunas_modelo(dados, vars, grupos), grupos, function(d) {
    d$da_kothari <- residuos_alinhados(d, vars, function(x) stats::lm(form, data = x), n_min)
    d
  }) %>% select(firma, ano, setor, da_kothari)
}

# Variáveis do KS, calculadas no painel inteiro (por firma, ao longo do
# tempo) antes de qualquer divisão em grupos setor-ano: dentro de um grupo
# setor-ano há um único ano, e uma defasagem calculada ali seria sempre NA.
painel_kang_siva <- function(dados, winsorizar = 0.01) {
  tem_fonte <- "fonte" %in% names(dados)
  dados %>%
    mutate(razao_cr_receita = contas_receber_t1 / receita_t1,
           rec_prevista_esc = (receita * razao_cr_receita) / ativo_total_t1) %>%
    group_by(firma) %>%
    arrange(ano, .by_group = TRUE) %>%
    mutate(rec_prevista_esc_t1 = lag_consec(rec_prevista_esc, ano, if (tem_fonte) fonte else NULL),
           ppe_esc_t1          = lag_consec(ppe_esc, ano, if (tem_fonte) fonte else NULL)) %>%
    ungroup() %>%
    filter(is.finite(rec_prevista_esc), is.finite(rec_prevista_esc_t1), is.finite(ppe_esc_t1)) %>%
    # Com receita de t-1 próxima de zero, a razão contas a receber/receita
    # explode; esses regressores são calculados depois da winsorização
    # geral e são winsorizados aqui.
    mutate(across(c(rec_prevista_esc, rec_prevista_esc_t1), ~ winsorizar(.x, winsorizar)))
}

# Diagnóstico de instrumentos fracos para o modelo de Kang e Sivaramakrishnan
# (2 regressores endógenos, 2 instrumentos excluídos, 2 exógenos), num grupo
# já restrito às observações completas. Calcula o F de primeiro estágio de
# cada regressor (o mesmo do AER), a estatística de Cragg-Donald (menor
# autovalor da versão em matriz do F de primeiro estágio) e os F
# condicionais de Sanderson-Windmeijer, todos sob homocedasticidade.
diagnostico_iv <- function(h) {
  n <- nrow(h)
  k1 <- 2L
  l2 <- 2L
  k2 <- 2L
  gl <- n - k1 - l2
  x1 <- cbind(1, h$inv_at1)
  q1 <- qr(x1)
  x2 <- qr.resid(q1, cbind(h$rec_prevista_esc, h$ppe_esc))
  z2 <- qr.resid(q1, cbind(h$rec_prevista_esc_t1, h$ppe_esc_t1))
  qz <- qr(z2)
  if (gl <= 0 || qz$rank < l2) {
    return(tibble::tibble(n_iv = n, f_rec = NA_real_, f_ppe = NA_real_, cragg_donald = NA_real_,
                          sw_rec = NA_real_, sw_ppe = NA_real_))
  }
  previsto <- qr.fitted(qz, x2)
  residuo <- x2 - previsto
  f_ind <- vapply(1:2, function(j) {
    ssr_u <- sum(residuo[, j]^2)
    ((sum(x2[, j]^2) - ssr_u) / l2) / (ssr_u / gl)
  }, numeric(1))
  s_vv <- crossprod(residuo) / gl
  e <- eigen(s_vv, symmetric = TRUE)
  s_inv_meia <- e$vectors %*% diag(1 / sqrt(e$values), 2) %*% t(e$vectors)
  g <- s_inv_meia %*% crossprod(previsto) %*% s_inv_meia / l2
  cd <- min(eigen(g, symmetric = TRUE, only.values = TRUE)$values)
  sw <- vapply(1:2, function(j) {
    outro <- x2[, -j, drop = FALSE]
    outro_prev <- qr.fitted(qz, outro)
    delta <- solve(crossprod(outro_prev, outro), crossprod(outro_prev, x2[, j]))
    eps <- x2[, j] - outro %*% delta
    (sum(qr.fitted(qz, eps)^2) / (l2 - k2 + 1)) / (sum(qr.resid(qz, eps)^2) / gl)
  }, numeric(1))
  tibble::tibble(n_iv = n, f_rec = f_ind[1], f_ppe = f_ind[2], cragg_donald = cd,
                 sw_rec = sw[1], sw_ppe = sw[2])
}

#' Modelo de Kang e Sivaramakrishnan (1995) por variáveis instrumentais
#'
#' Estima por mínimos quadrados em dois estágios (2SLS), por grupo,
#' \deqn{TA_{it}/A_{i,t-1} = b_0 + b_1 (1/A_{i,t-1}) + b_2 \widehat{REC}_{it}/A_{i,t-1} + b_3 PPE_{it}/A_{i,t-1} + e_{it}}
#' em que \eqn{\widehat{REC}_{it} = REV_{it} \times (REC_{i,t-1}/REV_{i,t-1})} são as
#' contas a receber previstas. Os regressores são instrumentalizados por seus
#' próprios valores de t-1. O resíduo é `da_ks_iv`.
#'
#' @details
#' Nos modelos da família Jones, receita e imobilizado entram como
#' regressores contemporâneos, mas podem ser afetados pelo próprio
#' gerenciamento (por exemplo, a antecipação de receitas infla \eqn{\Delta REV}
#' no mesmo período em que se medem os accruals). Há endogeneidade, e o MQO
#' é viesado. Kang e Sivaramakrishnan (1995) propõem instrumentalizar os
#' regressores com valores defasados, não afetados pela manipulação corrente.
#'
#' Esta é uma versão simplificada: o artigo original também modela despesas
#' e depreciação previstas separadamente, e usa saldos de accruals como
#' variável dependente.
#'
#' @section Instrumentos fracos:
#' O modelo tem dois regressores endógenos e dois instrumentos, de modo que
#' cada regressor precisa de variação exógena própria. O F de primeiro
#' estágio de cada regressor (regra de Staiger e Stock, 1997) mostra se os
#' instrumentos explicam cada um, mas não se os explicam separadamente: se os
#' valores previstos dos dois regressores andam juntos, os dois F podem ser
#' altos e a identificação continuar fraca. A estatística de Cragg e Donald
#' (1993), menor autovalor da versão em matriz do F de primeiro estágio,
#' mede a direção mais fraca e é comparada aos valores críticos de Stock e
#' Yogo (2005): com 2 regressores endógenos e 2 instrumentos, 7,03
#' corresponde a uma distorção máxima de 10% no tamanho de um teste de Wald
#' a 5% (4,58, 3,95 e 3,63 correspondem a 15%, 20% e 25%).
#'
#' Pelo critério padrão (`criterio_iv = "ambos"`), o grupo só é estimado se
#' o F de cada regressor for de pelo menos `f_min` e a estatística de
#' Cragg-Donald for de pelo menos `cd_min`; os demais recebem `NA`. Com
#' `"cragg_donald"`, vale só a segunda condição (que pode aceitar grupos com
#' F individual entre `cd_min` e `f_min`, pois a estatística de Cragg-Donald
#' nunca supera o menor F individual); com `"f_individual"`, só a primeira,
#' que era a regra das versões anteriores. Os F condicionais de Sanderson e
#' Windmeijer (2016), que indicam qual regressor está fracamente
#' identificado, são calculados para diagnóstico. Todas as estatísticas
#' supõem erros homocedásticos.
#'
#' O diagnóstico de cada grupo fica no atributo `"diagnostico"` do
#' resultado (e em `$diagnostico_ks` de [gr_estimar_todos()]). Além disso, o
#' instrumento das contas a receber previstas depende de dados de t-2, de
#' modo que o modelo começa um ano depois dos demais. Por isso, costuma
#' cobrir uma parte menor da amostra e é mais adequado como teste de
#' robustez.
#'
#' @inheritParams gr_jones
#' @param f_min F mínimo de primeiro estágio de cada regressor endógeno.
#' @param cd_min Valor mínimo da estatística de Cragg-Donald. O padrão, 7,03,
#'   é o valor crítico de Stock e Yogo (2005) para distorção máxima de 10%.
#' @param criterio_iv `"ambos"` (padrão), `"cragg_donald"` ou
#'   `"f_individual"`.
#' @param winsorizar Proporção de winsorização dos regressores do modelo.
#' @param verbose Se `TRUE`, informa quantos grupos foram descartados.
#' @return Tibble com `firma`, `ano`, `setor` e `da_ks_iv`, com o atributo
#'   `"diagnostico"`: uma linha por grupo com observações suficientes, com
#'   `n_iv`, `f_rec`, `f_ppe`, `cragg_donald`, `sw_rec`, `sw_ppe` e `aceito`.
#' @references
#' Cragg, J. G., & Donald, S. G. (1993). Testing identifiability and
#' specification in instrumental variable models. *Econometric Theory*, 9(2),
#' 222-240.
#'
#' Kang, S.-H., & Sivaramakrishnan, K. (1995). Issues in testing earnings
#' management and an instrumental variable approach. *Journal of Accounting
#' Research*, 33(2), 353-367.
#'
#' Sanderson, E., & Windmeijer, F. (2016). A weak instrument F-test in linear
#' IV models with multiple endogenous variables. *Journal of Econometrics*,
#' 190(2), 212-221.
#'
#' Staiger, D., & Stock, J. H. (1997). Instrumental variables regression with
#' weak instruments. *Econometrica*, 65(3), 557-586.
#'
#' Stock, J. H., & Yogo, M. (2005). Testing for weak instruments in linear IV
#' regression. In D. W. K. Andrews & J. H. Stock (Eds.), *Identification and
#' Inference for Econometric Models* (pp. 80-108). Cambridge University Press.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' ks <- gr_kang_siva(prep)
#' head(ks)
#' attr(ks, "diagnostico")
gr_kang_siva <- function(dados, grupos = c("setor", "ano"), n_min = 10, f_min = 10,
                         cd_min = 7.03, criterio_iv = c("ambos", "cragg_donald", "f_individual"),
                         winsorizar = 0.01, verbose = TRUE) {
  criterio_iv <- match.arg(criterio_iv)
  checar_preparado(dados, c("ta_esc", "inv_at1", "ppe_esc", "receita", "receita_t1",
                            "contas_receber_t1", "ativo_total_t1", grupos), "gr_kang_siva()")
  ks <- painel_kang_siva(dados, winsorizar)
  if (nrow(ks) == 0) return(resultado_vazio(dados, "da_ks_iv"))
  vars <- c("ta_esc", "inv_at1", "rec_prevista_esc", "ppe_esc",
            "rec_prevista_esc_t1", "ppe_esc_t1")
  aceitar <- function(dg) {
    f_ok <- is.finite(dg$f_rec) && is.finite(dg$f_ppe) && min(dg$f_rec, dg$f_ppe) >= f_min
    cd_ok <- is.finite(dg$cragg_donald) && dg$cragg_donald >= cd_min
    switch(criterio_iv, ambos = f_ok && cd_ok, cragg_donald = cd_ok, f_individual = f_ok)
  }
  diagnosticos <- list()
  res <- ks %>%
    group_by(dplyr::across(dplyr::all_of(grupos))) %>%
    group_modify(function(d, chave) {
      d$da_ks_iv <- NA_real_
      ok <- rowSums(!is.finite(as.matrix(d[, vars]))) == 0
      if (sum(ok) < n_min) return(d)
      h <- d[ok, , drop = FALSE]
      dg <- tryCatch(diagnostico_iv(h), error = function(e) {
        tibble::tibble(n_iv = nrow(h), f_rec = NA_real_, f_ppe = NA_real_, cragg_donald = NA_real_,
                       sw_rec = NA_real_, sw_ppe = NA_real_)
      })
      dg$aceito <- aceitar(dg)
      diagnosticos[[length(diagnosticos) + 1L]] <<- dplyr::bind_cols(chave, dg)
      if (!dg$aceito) return(d)
      m <- tryCatch(AER::ivreg(ta_esc ~ inv_at1 + rec_prevista_esc + ppe_esc |
                                 inv_at1 + rec_prevista_esc_t1 + ppe_esc_t1, data = h),
                    error = function(e) NULL)
      if (!is.null(m)) d$da_ks_iv[ok] <- stats::residuals(m)
      d
    }) %>%
    ungroup()
  diagnostico <- dplyr::bind_rows(diagnosticos)
  if (verbose && nrow(diagnostico) > 0) {
    message("Kang-Sivaramakrishnan: ", sum(!diagnostico$aceito), " de ", nrow(diagnostico),
            " grupos descartados por instrumento fraco (crit\u00E9rio: ",
            switch(criterio_iv,
                   ambos = paste0("F de cada regressor >= ", f_min, " e Cragg-Donald >= ", cd_min),
                   cragg_donald = paste0("Cragg-Donald >= ", cd_min),
                   f_individual = paste0("F de cada regressor >= ", f_min)), ").")
  }
  out <- res %>% select(firma, ano, setor, da_ks_iv)
  attr(out, "diagnostico") <- diagnostico
  out
}

vars_dd <- c("wca_dd", "cfo_tm1_dd", "cfo_t_dd", "cfo_tp1_dd")

#' Modelo de Dechow e Dichev (2002)
#'
#' Estima, por grupo (por padrão, setor, empilhando os anos),
#' \deqn{\Delta WC_{it} = b_0 + b_1 CFO_{i,t-1} + b_2 CFO_{it} + b_3 CFO_{i,t+1} + e_{it}}
#' com todas as variáveis divididas pelo ativo médio de t, e devolve o
#' resíduo (`residuo_dd`). A qualidade dos accruals de cada firma é o
#' desvio-padrão desses resíduos ao longo do tempo
#' ([gr_qualidade_accruals()]).
#'
#' @details
#' Accruals de capital de giro antecipam ou diferem fluxos de caixa que se
#' realizam em até um ano. Quanto maior a parcela dos accruals não explicada
#' pelos fluxos de caixa passados, presentes e futuros, maior o erro de
#' estimação (intencional ou não) e pior a qualidade dos accruals. A teoria
#' prevê coeficientes positivos para CFO(t-1) e CFO(t+1) e negativo para
#' CFO(t). O modelo é definido para accruals de capital de giro, e não para
#' accruals totais. O CFO de t+1 exige o ano seguinte ao último ano de
#' interesse.
#'
#' @section Agrupamento:
#' Dechow e Dichev (2002) estimam o modelo por firma, em séries temporais
#' de pelo menos oito anos. Francis et al. (2005) estimam a versão com os
#' regressores de McNichols (2002) por setor e ano e medem a qualidade dos
#' accruals pelo desvio-padrão dos resíduos em janelas móveis de cinco anos.
#' O padrão do pacote (`grupos = "setor"`, anos empilhados) é uma adaptação
#' às amostras brasileiras, com séries curtas e muitos setores-ano com menos
#' de dez firmas: com os dados da DFP de 2014 a 2025, o empilhamento estima
#' o resíduo para 3.269 das 3.272 firmas-ano elegíveis (AQ para 419 firmas),
#' contra 2.715 (AQ para 361 firmas) com `grupos = c("setor", "ano")`. Para
#' reproduzir Francis et al. (2005), use [gr_mcnichols()] com
#' `grupos = c("setor", "ano")` e [gr_qualidade_accruals()] com
#' `janela = 5` e `coluna = "da_mcnichols"`.
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `residuo_dd`.
#' @references
#' Dechow, P. M., & Dichev, I. D. (2002). The quality of accruals and
#' earnings: The role of accrual estimation errors. *The Accounting Review*,
#' 77(s-1), 35-59.
#'
#' Francis, J., LaFond, R., Olsson, P., & Schipper, K. (2005). The market
#' pricing of accruals quality. *Journal of Accounting and Economics*, 39(2),
#' 295-327.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' dd <- gr_dechow_dichev(prep)
#' head(gr_qualidade_accruals(dd))
gr_dechow_dichev <- function(dados, grupos = "setor", n_min = 10) {
  checar_preparado(dados, c(vars_dd, grupos), "gr_dechow_dichev()")
  dd <- dados %>% filter(dplyr::if_all(dplyr::all_of(vars_dd), is.finite))
  if (nrow(dd) == 0) return(resultado_vazio(dados, "residuo_dd"))
  por_grupo(colunas_modelo(dd, vars_dd, grupos), grupos, function(d) {
    d$residuo_dd <- residuos_alinhados(
      d, vars_dd, function(x) stats::lm(wca_dd ~ cfo_tm1_dd + cfo_t_dd + cfo_tp1_dd, data = x), n_min)
    d
  }) %>% select(firma, ano, setor, residuo_dd)
}

#' Qualidade dos accruals (Dechow e Dichev, 2002)
#'
#' Desvio-padrão dos resíduos de [gr_dechow_dichev()] (ou de
#' [gr_mcnichols()], com `coluna = "da_mcnichols"`). Valores maiores indicam
#' pior qualidade dos accruals.
#'
#' Sem `janela`, calcula uma medida por firma com todos os anos disponíveis
#' (como em Dechow e Dichev, 2002). Com `janela`, calcula uma medida por
#' firma e ano, com os resíduos dos anos t-janela+1 a t (Francis et al.,
#' 2005, usam `janela = 5`), o que permite usar a qualidade dos accruals
#' como variável em painel. Anos sem resíduo dentro da janela apenas reduzem
#' `n_obs`.
#'
#' @param residuos Resultado de [gr_dechow_dichev()] ou [gr_mcnichols()], ou
#'   qualquer tabela com `firma`, `ano` e a coluna de resíduos.
#' @param n_min_anos Número mínimo de resíduos por firma (ou por janela).
#' @param janela `NULL` (padrão) ou o número de anos da janela móvel.
#' @param coluna Nome da coluna de resíduos. Padrão: `"residuo_dd"`.
#' @return Sem `janela`, tibble com `firma`, `aq_dd` e `n_obs`, ordenado do
#'   pior para o melhor. Com `janela`, tibble com `firma`, `ano`, `aq_dd` e
#'   `n_obs`.
#' @references
#' Francis, J., LaFond, R., Olsson, P., & Schipper, K. (2005). The market
#' pricing of accruals quality. *Journal of Accounting and Economics*, 39(2),
#' 295-327.
#' @seealso [gr_grafico()] com `"aq_dd"`, para comparar firmas e setores a
#'   partir do resultado de [gr_estimar_todos()].
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' dd <- gr_dechow_dichev(prep)
#' head(gr_qualidade_accruals(dd))
#'
#' # Especificação de Francis et al. (2005): McNichols por setor e ano e
#' # desvio-padrão em janelas móveis de cinco anos
#' mc <- gr_mcnichols(prep, grupos = c("setor", "ano"))
#' head(gr_qualidade_accruals(mc, janela = 5, coluna = "da_mcnichols"))
gr_qualidade_accruals <- function(residuos, n_min_anos = 3, janela = NULL,
                                  coluna = "residuo_dd") {
  exigir_colunas(residuos, c("firma", "ano", coluna), "gr_qualidade_accruals()")
  if (!is.null(janela) &&
      (!is.numeric(janela) || length(janela) != 1 || is.na(janela) || janela < 2)) {
    stop("`janela` deve ser um n\u00FAmero de anos maior ou igual a 2.", call. = FALSE)
  }
  if (!is.null(janela) && n_min_anos > janela) {
    stop("`n_min_anos` n\u00E3o pode ser maior que `janela`.", call. = FALSE)
  }
  r <- residuos %>%
    select(firma, ano, residuo = dplyr::all_of(coluna)) %>%
    filter(is.finite(residuo))
  if (is.null(janela)) {
    return(r %>%
      group_by(firma) %>%
      summarise(aq_dd = stats::sd(residuo), n_obs = dplyr::n(), .groups = "drop") %>%
      filter(n_obs >= n_min_anos) %>%
      arrange(dplyr::desc(.data$aq_dd)))
  }
  # Cada ano de referência recebe os resíduos da própria firma nos anos
  # (ano_ref - janela, ano_ref].
  r %>%
    inner_join(r %>% distinct(firma, ano_ref = ano), by = "firma",
               relationship = "many-to-many") %>%
    filter(ano <= ano_ref, ano > ano_ref - janela) %>%
    group_by(firma, ano_ref) %>%
    summarise(aq_dd = stats::sd(residuo), n_obs = dplyr::n(), .groups = "drop") %>%
    filter(n_obs >= n_min_anos) %>%
    rename(ano = ano_ref) %>%
    arrange(firma, ano)
}

#' Modelo de McNichols (2002)
#'
#' Combina Dechow e Dichev (2002) com os regressores de Jones (1991):
#' \deqn{\Delta WC_{it} = b_0 + b_1 CFO_{i,t-1} + b_2 CFO_{it} + b_3 CFO_{i,t+1} + b_4 \Delta REV_{it} + b_5 PPE_{it} + e_{it}}
#' com todas as variáveis divididas pelo ativo médio de t. O resíduo é
#' `da_mcnichols`.
#'
#' @details
#' McNichols (2002) argumenta que os dois enfoques são complementares: a
#' variação da receita e o imobilizado ajudam a separar a parcela
#' discricionária dos erros de estimação, e a combinação melhora o poder
#' explicativo do modelo. Como mede accruals de capital de giro, seus
#' resultados não são diretamente comparáveis aos dos modelos de accruals
#' totais.
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_mcnichols`.
#' @references
#' McNichols, M. F. (2002). Discussion of the quality of accruals and
#' earnings: The role of accrual estimation errors. *The Accounting Review*,
#' 77(s-1), 61-69.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_mcnichols(prep))
gr_mcnichols <- function(dados, grupos = "setor", n_min = 10) {
  vars <- c(vars_dd, "drec_dd", "ppe_dd")
  checar_preparado(dados, c(vars, grupos), "gr_mcnichols()")
  dd <- dados %>% filter(dplyr::if_all(dplyr::all_of(vars_dd), is.finite))
  if (nrow(dd) == 0) return(resultado_vazio(dados, "da_mcnichols"))
  por_grupo(colunas_modelo(dd, vars, grupos), grupos, function(d) {
    d$da_mcnichols <- residuos_alinhados(
      d, vars, function(x) stats::lm(wca_dd ~ cfo_tm1_dd + cfo_t_dd + cfo_tp1_dd + drec_dd + ppe_dd,
                                     data = x), n_min)
    d
  }) %>% select(firma, ano, setor, da_mcnichols)
}

#' Atividades reais anormais (Roychowdhury, 2006)
#'
#' Estima, por grupo (por padrão, setor-ano), os níveis normais dos custos de
#' produção, das despesas com vendas, gerais e administrativas e do fluxo de
#' caixa operacional, e devolve os resíduos como medidas de gerenciamento por
#' atividades reais:
#' \deqn{PROD_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + b_1 S_{it}/A_{i,t-1} + b_2 \Delta S_{it}/A_{i,t-1} + b_3 \Delta S_{i,t-1}/A_{i,t-1} + e_{it}}
#' \deqn{DESP_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + b_1 S_{i,t-1}/A_{i,t-1} + e_{it}}
#' \deqn{CFO_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + b_1 S_{it}/A_{i,t-1} + b_2 \Delta S_{it}/A_{i,t-1} + e_{it}}
#' em que \eqn{S} é a receita líquida, \eqn{PROD} é o custo dos produtos
#' vendidos mais a variação dos estoques (circulantes e de longo prazo) e
#' \eqn{DESP} são as despesas com vendas, gerais e administrativas.
#'
#' @details
#' Roychowdhury (2006) identifica três formas de manipular o resultado pelas
#' decisões operacionais: descontos e condições de crédito que antecipam
#' vendas (fluxo de caixa operacional anormalmente baixo), produção acima do
#' necessário para diluir os custos fixos (custos de produção anormalmente
#' altos) e corte de despesas discricionárias (despesas anormalmente baixas).
#' Os resíduos são `ab_prod`, `ab_desp` e `ab_cfo`. Há três medidas
#' agregadas, todas com valores maiores para decisões operacionais que
#' aumentam o resultado:
#' * `rem`: `ab_prod` menos `ab_desp`, como em Zang (2012) e Paulo e Mota
#'   (2019). O fluxo de caixa anormal fica de fora porque os efeitos sobre
#'   ele têm sinais opostos (descontos e superprodução reduzem o caixa, o
#'   corte de despesas o aumenta);
#' * `rem_cfo_desp`: menos a soma de `ab_cfo` e `ab_desp`, combinação usada
#'   em estudos que seguem Cohen e Zarowin (2010). Por não somar produção e
#'   caixa, evita contar duas vezes a superprodução, que eleva os custos e
#'   reduz o caixa;
#' * `rem_padronizado`: soma dos três componentes padronizados (média zero e
#'   desvio-padrão um nas firmas-ano com os três), com `ab_cfo` e `ab_desp`
#'   multiplicados por -1, como em Cohen, Dey e Lys (2008) e Cohen e Zarowin
#'   (2010). Está em desvios-padrão, e não em proporção do ativo, e depende da
#'   amostra usada na padronização.
#'
#' Roychowdhury (2006) estima as regressões por setor e ano, com pelo menos
#' 15 observações; as despesas discricionárias incluem, além das despesas de
#' vendas, gerais e administrativas, pesquisa e desenvolvimento e
#' propaganda, que a DFP não separa.
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor`, `ab_prod`, `ab_desp`, `ab_cfo`,
#'   `rem`, `rem_cfo_desp` e `rem_padronizado`.
#' @references
#' Cohen, D. A., Dey, A., & Lys, T. Z. (2008). Real and accrual-based
#' earnings management in the pre- and post-Sarbanes-Oxley periods. *The
#' Accounting Review*, 83(3), 757-787.
#'
#' Cohen, D. A., & Zarowin, P. (2010). Accrual-based and real earnings
#' management activities around seasoned equity offerings. *Journal of
#' Accounting and Economics*, 50(1), 2-19.
#'
#' Paulo, E., & Mota, R. H. G. (2019). Ciclos econômicos e estratégias de
#' gerenciamento de resultados contábeis: um estudo nas companhias abertas
#' brasileiras. *Revista Contabilidade & Finanças*, 30(80), 216-233.
#'
#' Roychowdhury, S. (2006). Earnings management through real activities
#' manipulation. *Journal of Accounting and Economics*, 42(3), 335-370.
#'
#' Zang, A. Y. (2012). Evidence on the trade-off between real activities
#' manipulation and accrual-based earnings management. *The Accounting
#' Review*, 87(2), 675-703.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_roychowdhury(prep))
gr_roychowdhury <- function(dados, grupos = c("setor", "ano"), n_min = 10) {
  v_prod <- c("prod_esc", "inv_at1", "rec_esc", "drec_esc", "drec_t1_esc")
  v_desp <- c("desp_esc", "inv_at1", "rec_t1_esc")
  v_cfo  <- c("cfo_esc", "inv_at1", "rec_esc", "drec_esc")
  checar_preparado(dados, unique(c(v_prod, v_desp, v_cfo, grupos)), "gr_roychowdhury()")
  colunas <- c("ab_prod", "ab_desp", "ab_cfo", "rem", "rem_cfo_desp", "rem_padronizado")
  if (nrow(dados) == 0) {
    out <- resultado_vazio(dados, "ab_prod")
    for (v in colunas[-1]) out[[v]] <- double()
    return(out)
  }
  ajuste <- function(vars) {
    f <- stats::reformulate(vars[-1], response = vars[1])
    function(x) stats::lm(f, data = x)
  }
  por_grupo(colunas_modelo(dados, c(v_prod, v_desp, v_cfo), grupos), grupos, function(d) {
    d$ab_prod <- residuos_alinhados(d, v_prod, ajuste(v_prod), n_min)
    d$ab_desp <- residuos_alinhados(d, v_desp, ajuste(v_desp), n_min)
    d$ab_cfo  <- residuos_alinhados(d, v_cfo, ajuste(v_cfo), n_min)
    d
  }) %>%
    rem_agregados() %>%
    select(firma, ano, setor, dplyr::all_of(colunas))
}

# Medidas agregadas de atividades reais a partir de ab_prod, ab_desp e
# ab_cfo (ver gr_roychowdhury()).
rem_agregados <- function(d) {
  ok <- is.finite(d$ab_prod) & is.finite(d$ab_desp) & is.finite(d$ab_cfo)
  padronizar <- function(x) {
    out <- rep(NA_real_, length(x))
    if (sum(ok) >= 2 && stats::sd(x[ok]) > 0) out[ok] <- (x[ok] - mean(x[ok])) / stats::sd(x[ok])
    out
  }
  d$rem <- d$ab_prod - d$ab_desp
  d$rem_cfo_desp <- -d$ab_cfo - d$ab_desp
  d$rem_padronizado <- padronizar(-d$ab_cfo) + padronizar(d$ab_prod) + padronizar(-d$ab_desp)
  d
}

vars_paulo <- c("rec_esc", "ppe_esc", "int_esc", "roa", "roa2", "dlucro_t1", "d_dlucro_t1",
                "dlucro_x_d", "cfo_t1_esc", "ta_t1_esc", "ab_prod", "ab_desp")

#' Modelo de Paulo (2007)
#'
#' Estima, por grupo (por padrão, setor, empilhando os anos),
#' \deqn{TA_{it} = a + b_1 R_{it} + b_2 PPE_{it} + b_3 Int_{it} + b_4 E_{it} + b_5 E_{it}^2 + b_6 \Delta E_{i,t-1} + b_7 D\Delta E_{i,t-1} + b_8 \Delta E_{i,t-1} D\Delta E_{i,t-1} + b_9 CFO_{i,t-1} + b_{10} TA_{i,t-1} + g_1 Ab\_Prod_{it} + g_2 Ab\_Desp_{it} + e_{it}}
#' e devolve o resíduo como accrual discricionário (`da_paulo`). As
#' variáveis de t são divididas pelo ativo total de t-1 e as de t-1
#' (\eqn{\Delta E}, CFO e TA), pelo ativo total de t-2.
#'
#' @details
#' O modelo, proposto na tese de Paulo (2007) e aplicado em Paulo e Mota
#' (2019), acrescenta aos regressores da família Jones variáveis que
#' controlam a relação entre accruals, fluxo de caixa e lucro, o
#' conservadorismo (a variação do lucro de t-1, a indicadora de variação
#' negativa \eqn{D\Delta E} e a interação das duas), a reversão dos accruals (accruals de
#' t-1) e o gerenciamento por atividades reais (`ab_prod` e `ab_desp` de
#' [gr_roychowdhury()]), que também afeta os accruals. \eqn{R} é a receita
#' líquida em nível, \eqn{Int} o intangível e \eqn{E} o lucro líquido, de
#' modo que \eqn{E_{it}} é o ROA e \eqn{E_{it}^2}, o seu quadrado. O original
#' de Paulo (2007) usa o ativo diferido, extinto com a adoção das IFRS; Mota
#' (2018) o substitui pelo intangível, e Paulo e Mota (2019), pela soma do
#' intangível com o diferido. Nos dados da CVM, as duas formas coincidem,
#' pois o plano de contas padronizado da DFP não tem grupo de ativo
#' diferido.
#'
#' Diferenças em relação ao original: (i) os accruals totais vêm da
#' abordagem do fluxo de caixa (lucro menos CFO), como nos demais modelos do
#' pacote, e não da abordagem do balanço usada por Paulo (2007); por isso o
#' lucro de t, que entra como regressor, compõe a variável dependente, e
#' parte do ajuste é mecânica, como no Kothari com o ROA de t; (ii) a
#' variação do lucro de t-1 é dividida pelo ativo do fim de t-2, como o CFO e
#' os accruals de t-1 (Paulo e Mota, 2019, indicam o ativo "no início do ano
#' t-2").
#'
#' Com 12 regressores, o modelo precisa de mais observações por grupo que os
#' da família Jones. Mota (2018) estima por país e setor, empilhando os
#' anos (*pooling of independent cross sections*), inclusive nas equações de
#' Roychowdhury (2006), e mantém só os setores com pelo menos dez
#' observações e teste F significativo a 5%. O padrão do pacote segue esse
#' agrupamento: o modelo é estimado por setor, empilhando os anos, com pelo
#' menos 30 observações (com 13 parâmetros, grupos menores teriam poucos
#' graus de liberdade, e grupos sem nenhum recebem `NA`), e os resíduos de
#' Roychowdhury, se não forem informados em `roychowdhury`, são estimados por
#' [gr_roychowdhury()] também por setor, com pelo menos dez observações
#' (`grupos_roychowdhury` e `n_min_roychowdhury`). Assim, eles diferem das
#' medidas de [gr_roychowdhury()] com o padrão por setor-ano, que segue
#' Roychowdhury (2006). O pacote não aplica o filtro do teste F.
#'
#' @inheritParams gr_jones
#' @param roychowdhury Resultado de [gr_roychowdhury()] (com `firma`, `ano`,
#'   `ab_prod` e `ab_desp`) ou `NULL` para estimá-lo.
#' @param grupos_roychowdhury,n_min_roychowdhury Grupos e mínimo de
#'   observações de [gr_roychowdhury()], quando `roychowdhury = NULL`
#'   (padrão: por setor, com pelo menos dez observações).
#' @return Tibble com `firma`, `ano`, `setor` e `da_paulo`.
#' @references
#' Mota, R. H. G. (2018). *A influência dos ciclos econômicos no
#' gerenciamento de resultados contábeis* (Tese de doutorado). Programa
#' Multi-Institucional e Inter-Regional de Pós-Graduação em Ciências
#' Contábeis (UnB/UFPB/UFRN), Natal.
#'
#' Paulo, E. (2007). *Manipulação das informações contábeis: uma análise
#' teórica e empírica sobre os modelos operacionais de detecção de
#' gerenciamento de resultados* (Tese de doutorado). Universidade de São
#' Paulo, São Paulo.
#'
#' Paulo, E., & Mota, R. H. G. (2019). Ciclos econômicos e estratégias de
#' gerenciamento de resultados contábeis: um estudo nas companhias abertas
#' brasileiras. *Revista Contabilidade & Finanças*, 30(80), 216-233.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_paulo(prep))
gr_paulo <- function(dados, grupos = "setor", n_min = 30, roychowdhury = NULL,
                     grupos_roychowdhury = "setor", n_min_roychowdhury = 10) {
  checar_preparado(dados, c(setdiff(vars_paulo, c("ab_prod", "ab_desp")), "ta_esc", grupos),
                   "gr_paulo()")
  if (nrow(dados) == 0) return(resultado_vazio(dados, "da_paulo"))
  if (is.null(roychowdhury)) {
    roychowdhury <- gr_roychowdhury(dados, grupos = grupos_roychowdhury, n_min = n_min_roychowdhury)
  }
  exigir_colunas(roychowdhury, c("firma", "ano", "ab_prod", "ab_desp"), "gr_paulo()")
  exigir_firma_ano_unico(roychowdhury, "gr_paulo() (argumento roychowdhury)")
  d <- dados %>%
    select(-dplyr::any_of(c("ab_prod", "ab_desp"))) %>%
    left_join(roychowdhury %>% select(firma, ano, ab_prod, ab_desp), by = c("firma", "ano"))
  vars <- c("ta_esc", vars_paulo)
  form <- stats::reformulate(vars_paulo, response = "ta_esc")
  por_grupo(colunas_modelo(d, vars, grupos), grupos, function(x) {
    x$da_paulo <- residuos_alinhados(x, vars, function(h) stats::lm(form, data = h), n_min)
    x
  }) %>% select(firma, ano, setor, da_paulo)
}
