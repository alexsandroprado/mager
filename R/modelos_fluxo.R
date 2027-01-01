# Resíduos de uma regressão linear estimada por grupo. `vars` tem a variável
# dependente na primeira posição e os regressores em seguida.
residuos_por_grupo <- function(dados, vars, grupos, n_min, coluna, fun, intercepto = TRUE) {
  checar_preparado(dados, c(vars, grupos), fun)
  if (nrow(dados) == 0) return(resultado_vazio(dados, coluna))
  form <- stats::reformulate(vars[-1], response = vars[1], intercept = intercepto)
  por_grupo(colunas_modelo(dados, vars, grupos), grupos, function(d) {
    d[[coluna]] <- residuos_alinhados(d, vars, function(x) stats::lm(form, data = x), n_min)
    d
  }) %>% select(firma, ano, setor, dplyr::all_of(coluna))
}

#' Modelo de Kasznik (1999)
#'
#' Acrescenta a variação do fluxo de caixa operacional ao modelo de Jones
#' Modificado e estima, por grupo (por padrão, setor-ano),
#' \deqn{TA_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + a_2 (\Delta REV_{it} - \Delta REC_{it})/A_{i,t-1} + a_3 PPE_{it}/A_{i,t-1} + a_4 \Delta CFO_{it}/A_{i,t-1} + e_{it}}
#' O resíduo é o accrual discricionário (`da_kasznik`).
#'
#' @details
#' Accruals e fluxo de caixa operacional são negativamente correlacionados
#' (Dechow, 1994): parte dos accruals existe justamente para suavizar as
#' oscilações do caixa entre os períodos. Sem controlar essa relação, os
#' modelos da família Jones atribuem ao gerenciamento os accruals que só
#' compensam a variação do caixa. Kasznik (1999) inclui a variação do CFO
#' como regressor, e espera-se para ela coeficiente negativo.
#'
#' Diferentemente de [gr_jones_modificado()], em que a variação das contas a
#' receber só ajusta o valor previsto, aqui a variação da receita menos a
#' das contas a receber entra na própria regressão, como em Kasznik (1999).
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_kasznik`.
#' @references
#' Dechow, P. M. (1994). Accounting earnings and cash flows as measures of
#' firm performance: The role of accounting accruals. *Journal of Accounting
#' and Economics*, 18(1), 3-42.
#'
#' Kasznik, R. (1999). On the association between voluntary disclosure and
#' earnings management. *Journal of Accounting Research*, 37(1), 57-81.
#' @seealso [gr_pae()] e [gr_ball_shivakumar()], que também controlam o
#'   fluxo de caixa operacional.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_kasznik(prep))
gr_kasznik <- function(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE) {
  residuos_por_grupo(dados, c("ta_esc", "inv_at1", "drec_dcr_esc", "ppe_esc", "dcfo_esc"),
                     grupos, n_min, "da_kasznik", "gr_kasznik()", intercepto)
}

#' Modelo de Pae (2005)
#'
#' Acrescenta ao modelo de Jones o fluxo de caixa operacional de t e de t-1 e
#' os accruals totais de t-1 e estima, por grupo (por padrão, setor-ano),
#' \deqn{TA_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + a_2 \Delta REV_{it}/A_{i,t-1} + a_3 PPE_{it}/A_{i,t-1} + a_4 CFO_{it}/A_{i,t-1} + a_5 CFO_{i,t-1}/A_{i,t-1} + a_6 TA_{i,t-1}/A_{i,t-1} + e_{it}}
#' O resíduo é o accrual discricionário (`da_pae`).
#'
#' @details
#' Pae (2005) incorpora três propriedades dos accruals: (i) a relação
#' negativa com o fluxo de caixa do próprio ano, que os accruals suavizam;
#' (ii) a relação positiva com o fluxo de caixa de t-1, pois accruals
#' negativos de t-1 se convertem em caixa em t; e (iii) a reversão dos
#' accruals de t-1. Pae (2005) mostra que os fluxos de caixa aumentam o poder
#' explicativo e preditivo do modelo de Jones, ao passo que os accruals de
#' t-1 pouco acrescentam.
#'
#' Como os accruals totais são o lucro menos o CFO, controlar o CFO de t
#' reduz o viés das amostras com fluxo de caixa extremo, que os modelos da
#' família Jones tendem a classificar como gerenciadoras. Em contrapartida,
#' como a variação do lucro permanece nos resíduos, as amostras de ROA
#' extremo passam a ser classificadas como gerenciadoras, o que também
#' ocorre nos modelos de Kasznik (1999) e de Ball e Shivakumar (2006); ver os
#' testes de especificação da vinheta e [gr_testar_modelos()]. Os valores de
#' t-1 também são divididos pelo ativo de t-1, como em Pae (2005).
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_pae`.
#' @references
#' Pae, J. (2005). Expected accrual models: The impact of operating cash
#' flows and reversals of accruals. *Review of Quantitative Finance and
#' Accounting*, 24(1), 5-22.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_pae(prep))
gr_pae <- function(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE) {
  residuos_por_grupo(dados, c("ta_esc", "inv_at1", "drec_esc", "ppe_esc", "cfo_esc",
                              "cfo_tm1_esc", "ta_tm1_esc"),
                     grupos, n_min, "da_pae", "gr_pae()", intercepto)
}

#' Modelo de Ball e Shivakumar (2006)
#'
#' Acrescenta ao modelo de Jones o fluxo de caixa operacional, uma indicadora
#' de fluxo de caixa negativo e a interação entre os dois, e estima, por
#' grupo (por padrão, setor-ano),
#' \deqn{TA_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + a_2 \Delta REV_{it}/A_{i,t-1} + a_3 PPE_{it}/A_{i,t-1} + a_4 CFO_{it}/A_{i,t-1} + a_5 DCFO_{it} + a_6 DCFO_{it} \times CFO_{it}/A_{i,t-1} + e_{it}}
#' em que \eqn{DCFO = 1} quando o CFO de t é negativo. O resíduo é o accrual
#' discricionário (`da_ball_shivakumar`).
#'
#' @details
#' Pelo conservadorismo condicional, as perdas econômicas são reconhecidas
#' mais tempestivamente que os ganhos, em grande parte por meio de accruals
#' (*impairment*, provisões). A relação entre accruals e fluxo de caixa é,
#' portanto, assimétrica: negativa quando o caixa é positivo (suavização) e
#' menos negativa ou positiva quando ele indica perda, o que se traduz em
#' coeficiente positivo para a interação. Ball e Shivakumar (2006) mostram
#' que a forma linear dos modelos usuais omite essa assimetria e que a
#' versão por partes explica parcela substancialmente maior dos accruals.
#'
#' Os autores testam outras medidas de ganhos e perdas (variação do CFO,
#' CFO ajustado pelo setor e retornos); aqui se usa o sinal do CFO de t, a
#' forma mais comum nas aplicações.
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_ball_shivakumar`.
#' @references
#' Ball, R., & Shivakumar, L. (2006). The role of accruals in asymmetrically
#' timely gain and loss recognition. *Journal of Accounting Research*,
#' 44(2), 207-242.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_ball_shivakumar(prep))
gr_ball_shivakumar <- function(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE) {
  residuos_por_grupo(dados, c("ta_esc", "inv_at1", "drec_esc", "ppe_esc", "cfo_esc",
                              "d_cfo_neg", "cfo_x_dneg"),
                     grupos, n_min, "da_ball_shivakumar", "gr_ball_shivakumar()", intercepto)
}

#' Modelo de Dechow, Hutton, Kim e Sloan (2012)
#'
#' Acrescenta os accruals totais de t-1 ao modelo de Jones Modificado e
#' estima, por grupo (por padrão, setor-ano),
#' \deqn{TA_{it}/A_{i,t-1} = a_0 + a_1 (1/A_{i,t-1}) + a_2 (\Delta REV_{it} - \Delta REC_{it})/A_{i,t-1} + a_3 PPE_{it}/A_{i,t-1} + a_4 TA_{i,t-1}/A_{i,t-2} + e_{it}}
#' O resíduo é o accrual discricionário (`da_dhks`).
#'
#' @details
#' Dechow et al. (2012) partem da propriedade de que todo gerenciamento por
#' accruals num período se reverte em outro. Os accruals de t-1 captam a
#' reversão "normal" dos accruals do ano anterior, que, de outra forma,
#' seria tratada como discricionária. Na literatura brasileira, a proposta
#' é aplicada como o Jones Modificado acrescido dos accruals de t-1 (por
#' exemplo, Dias *et al.*, 2023), especificação implementada aqui, com a
#' variação da receita menos a das contas a receber na própria regressão.
#'
#' O teste de reversão que os autores propõem, com indicadoras do ano em que
#' se supõe o gerenciamento e dos anos seguintes, está em
#' [gr_teste_reversao()].
#'
#' @inheritParams gr_jones
#' @return Tibble com `firma`, `ano`, `setor` e `da_dhks`.
#' @references
#' Dechow, P. M., Hutton, A. P., Kim, J. H., & Sloan, R. G. (2012).
#' Detecting earnings management: A new approach. *Journal of Accounting
#' Research*, 50(2), 275-334.
#'
#' Dias, A. L., Anjos, L. G. S., Costa, T. A., & Marques, J. A. V. C.
#' (2023). Efeitos do CPC 47 no gerenciamento de resultados das empresas
#' listadas na B3. *Revista Ambiente Contábil*, 15(1), 154-179.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_dechow_reversao(prep))
gr_dechow_reversao <- function(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE) {
  residuos_por_grupo(dados, c("ta_esc", "inv_at1", "drec_dcr_esc", "ppe_esc", "ta_t1_esc"),
                     grupos, n_min, "da_dhks", "gr_dechow_reversao()", intercepto)
}

#' Teste de reversão dos accruals (Dechow, Hutton, Kim e Sloan, 2012)
#'
#' Testa se há gerenciamento nos anos indicados em `evento` explorando a
#' reversão dos accruals nos anos seguintes. Estima, na amostra agrupada,
#' \deqn{TA_{it}/A_{i,t-1} = a + b\,PART_{it} + c\,PART^{R1}_{it} + d\,PART^{R2}_{it} + \text{regressores de Jones} + e_{it}}
#' em que \eqn{PART = 1} no ano em que se supõe o gerenciamento e
#' \eqn{PART^{R1}} e \eqn{PART^{R2}} valem 1 no primeiro e no segundo ano
#' seguintes, e testa \eqn{b - (c + d) = 0}.
#'
#' @details
#' Se os accruals foram inflados no ano do evento, devem reverter nos anos
#' seguintes: espera-se \eqn{b > 0} e \eqn{c, d < 0}, de modo que
#' \eqn{b - (c + d) > 0}. Dechow et al. (2012) mostram que incorporar a
#' reversão aumenta o poder do teste e reduz o erro de especificação,
#' porque as variáveis omitidas correlacionadas com `evento` tendem a afetar
#' os accruals no mesmo sentido no ano do evento e nos seguintes, ao passo
#' que o gerenciamento os afeta em sentidos opostos. Os autores aplicam o
#' teste a dados anuais.
#'
#' Como em Dechow et al. (2012), a variável dependente são os accruals
#' totais (e não os discricionários), e os regressores do modelo escolhido
#' entram na mesma regressão, com efeitos fixos de setor e de ano. As
#' firmas-ano dos primeiros `reversao` anos da amostra ficam de fora, pois
#' não se sabe se houve evento nos anos anteriores a elas; os eventos desses
#' anos continuam definindo as reversões dos anos seguintes. Os erros-padrão
#' são agrupados por firma (HC1), e os p-valores usam a distribuição t com
#' G - 1 graus de liberdade, em que G é o número de firmas.
#'
#' @param dados Painel preparado por [gr_preparar()] (ou resultado de
#'   [gr_estimar_todos()], cujo painel é `res$dados`), com a coluna `evento`.
#' @param evento Nome da coluna (lógica ou 0/1) que indica as firmas-ano em
#'   que se supõe o gerenciamento. Valores ausentes contam como sem evento.
#' @param reversao Número de anos de reversão (1 ou 2).
#' @param controles Regressores: `"jones"` (padrão), `"jones_modificado"`
#'   (variação da receita menos a das contas a receber), `"kothari"` (Jones
#'   com o ROA de t) ou `"nenhum"`.
#' @param efeitos Colunas com efeitos fixos (padrão: setor e ano); use
#'   `character()` para nenhum.
#' @param alternativa `"maior"` para gerenciamento que aumenta o lucro
#'   (\eqn{b - (c + d) > 0}) ou `"menor"` para o que o reduz.
#' @return Objeto da classe `gr_reversao`: lista com `teste` (coeficientes do
#'   ano do evento e dos anos de reversão, com p-valores bicaudais, e a
#'   combinação \eqn{b - (c + d)}, com p-valor unicaudal na direção de
#'   `alternativa`), `modelo`, `vcov` e `n` (observações, firmas e
#'   firmas-ano com evento).
#' @references
#' Dechow, P. M., Hutton, A. P., Kim, J. H., & Sloan, R. G. (2012).
#' Detecting earnings management: A new approach. *Journal of Accounting
#' Research*, 50(2), 275-334.
#' @seealso [gr_dechow_reversao()] para os accruals discricionários com os
#'   accruals de t-1 como regressor.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' # Evento hipotético: anos de 2018 das firmas com ROA acima da mediana
#' prep$evento <- prep$ano == 2018 & prep$roa > stats::median(prep$roa)
#' gr_teste_reversao(prep, "evento")
gr_teste_reversao <- function(dados, evento, reversao = 2,
                              controles = c("jones", "jones_modificado", "kothari", "nenhum"),
                              efeitos = c("setor", "ano"), alternativa = c("maior", "menor")) {
  controles <- match.arg(controles)
  alternativa <- match.arg(alternativa)
  if (inherits(dados, "gr_resultado")) dados <- dados$dados
  if (!is.character(evento) || length(evento) != 1) {
    stop("gr_teste_reversao(): informe em `evento` o nome de uma coluna.", call. = FALSE)
  }
  if (!reversao %in% c(1, 2)) stop("gr_teste_reversao(): `reversao` deve ser 1 ou 2.", call. = FALSE)
  regressores <- switch(controles,
                        jones = c("inv_at1", "drec_esc", "ppe_esc"),
                        jones_modificado = c("inv_at1", "drec_dcr_esc", "ppe_esc"),
                        kothari = c("inv_at1", "drec_esc", "ppe_esc", "roa"),
                        nenhum = character())
  exigir_colunas(dados, c("firma", "ano", evento), "gr_teste_reversao()")
  checar_preparado(dados, c("ta_esc", regressores, efeitos), "gr_teste_reversao()")
  ev <- dados[[evento]]
  if (!(is.logical(ev) || (is.numeric(ev) && all(ev[!is.na(ev)] %in% c(0, 1))))) {
    stop("gr_teste_reversao(): `", evento, "` deve ser l\u00F3gica ou 0/1.", call. = FALSE)
  }
  d <- tibble::as_tibble(dplyr::ungroup(dados))
  d$part <- as.numeric(ev)
  d$part[is.na(d$part)] <- 0
  chaves_evento <- paste(d$firma, d$ano)[d$part == 1]
  if (length(chaves_evento) == 0) stop("gr_teste_reversao(): nenhuma firma-ano com evento.", call. = FALSE)
  d$part_r1 <- as.numeric(paste(d$firma, d$ano - 1) %in% chaves_evento)
  d$part_r2 <- as.numeric(paste(d$firma, d$ano - 2) %in% chaves_evento)
  # Nos primeiros anos da amostra não se sabe se houve evento nos anos
  # anteriores; essas firmas-ano ficam de fora (os eventos delas continuam
  # definindo a reversão dos anos seguintes).
  d <- d[d$ano >= min(d$ano) + reversao, , drop = FALSE]
  termos_part <- c("part", "part_r1", if (reversao == 2) "part_r2")
  vars <- c("ta_esc", termos_part, regressores)
  d <- d[rowSums(!is.finite(as.matrix(d[, vars]))) == 0, , drop = FALSE]
  if (length(efeitos) > 0) d <- d[stats::complete.cases(d[, efeitos, drop = FALSE]), , drop = FALSE]
  if (nrow(d) <= length(vars) + 1) {
    stop("gr_teste_reversao(): observa\u00E7\u00F5es insuficientes.", call. = FALSE)
  }
  semvar <- termos_part[vapply(termos_part, function(v) all(d[[v]] == 0), logical(1))]
  if (length(semvar) > 0) {
    stop("gr_teste_reversao(): nenhuma observa\u00E7\u00E3o com ", paste(semvar, collapse = ", "),
         " = 1 na amostra completa.", call. = FALSE)
  }
  d <- as.data.frame(d)
  base <- paste("ta_esc ~", paste(c(termos_part, regressores), collapse = " + "))
  mod <- stats::lm(formula_ef(base, d, efeitos), data = d)
  if (anyNA(stats::coef(mod)[termos_part])) {
    stop("gr_teste_reversao(): indicadoras colineares com os efeitos fixos.", call. = FALSE)
  }
  vc <- vcov_cluster_firma(mod, d)
  g <- dplyr::n_distinct(d$firma)
  gl <- g - 1
  b <- stats::coef(mod)[termos_part]
  ep <- sqrt(diag(vc)[termos_part])
  w <- c(1, rep(-1, length(termos_part) - 1))
  comb <- sum(w * b)
  ep_comb <- sqrt(drop(t(w) %*% vc[termos_part, termos_part] %*% w))
  t_comb <- comb / ep_comb
  p_comb <- if (alternativa == "maior") stats::pt(t_comb, gl, lower.tail = FALSE) else stats::pt(t_comb, gl)
  rotulos <- c(part = "b: ano do evento (PART)", part_r1 = "c: 1\u00BA ano de revers\u00E3o",
               part_r2 = "d: 2\u00BA ano de revers\u00E3o")
  teste <- tibble::tibble(
    termo = c(unname(rotulos[termos_part]), if (reversao == 2) "b - (c + d)" else "b - c"),
    estimativa = c(unname(b), comb),
    erro_padrao = c(unname(ep), ep_comb),
    t = c(unname(b / ep), t_comb),
    p_valor = c(2 * stats::pt(-abs(unname(b / ep)), gl), p_comb))
  structure(list(teste = teste, modelo = mod, vcov = vc,
                 n = c(observacoes = nrow(d), firmas = g, eventos = sum(d$part)),
                 parametros = list(evento = evento, reversao = reversao, controles = controles,
                                   efeitos = efeitos, alternativa = alternativa)),
            class = "gr_reversao")
}

#' @export
print.gr_reversao <- function(x, ...) {
  cat("Teste de revers\u00E3o dos accruals (Dechow et al., 2012)\n")
  cat("Observa\u00E7\u00F5es:", x$n[["observacoes"]], "| firmas:", x$n[["firmas"]],
      "| firmas-ano com evento:", x$n[["eventos"]], "\n\n")
  tb <- as.data.frame(x$teste)
  tb[-1] <- lapply(tb[-1], function(v) round(v, 4))
  print(tb, row.names = FALSE)
  sentido <- if (x$parametros$alternativa == "maior") "> 0" else "< 0"
  cat("\nIndicadoras: p-valor bicaudal. Combina\u00E7\u00E3o: p-valor unicaudal (H1: ", sentido,
      ").\nErros-padr\u00E3o agrupados por firma; regressores: ", x$parametros$controles,
      if (length(x$parametros$efeitos) > 0)
        paste0("; efeitos fixos de ", paste(x$parametros$efeitos, collapse = " e ")), ".\n", sep = "")
  invisible(x)
}
