#' Accruals discricionários pareados pelo desempenho (Kothari, Leone e Wasley, 2005)
#'
#' Subtrai do accrual discricionário de cada firma-ano o de outra firma do
#' mesmo grupo (por padrão, setor-ano) com o ROA mais próximo:
#' \deqn{DA^{pareado}_{it} = DA_{it} - DA_{jt}, \quad j = \arg\min_{k \ne i} |ROA_{it} - ROA_{kt}|}
#'
#' @details
#' Kothari, Leone e Wasley (2005) mostram que os modelos da família Jones
#' rejeitam com frequência excessiva a hipótese de ausência de gerenciamento
#' em amostras de desempenho extremo, e propõem duas soluções: incluir o ROA
#' na regressão ([gr_kothari()]) ou parear cada firma com outra de desempenho
#' semelhante. O pareamento não impõe forma linear à relação entre
#' desempenho e accruals e remove o componente comum às duas firmas.
#'
#' O par é escolhido entre as firmas do mesmo grupo com accrual
#' discricionário e ROA disponíveis, com reposição (uma firma pode servir de
#' par a várias). Em caso de empate, vale a de menor ROA. Como a diferença
#' de duas medidas acumula o erro de ambas, a medida pareada é mais ruidosa
#' e, em geral, tem menos poder; diferentemente dos resíduos, sua média por
#' grupo não é zero por construção.
#'
#' @param da Tabela com `firma`, `ano` e a coluna `coluna`, como o resultado
#'   de [gr_jones_modificado()] ou o elemento `da` de [gr_estimar_todos()].
#' @param dados Painel preparado por [gr_preparar()], com o ROA e as colunas
#'   de `grupos`, ou `NULL` se `da` já tiver essas colunas.
#' @param coluna Coluna de accruals discricionários a parear.
#' @param grupos Colunas que definem os grupos em que se busca o par.
#' @param roa `"t"` (padrão) para parear pelo ROA do ano ou `"t-1"` para o
#'   do ano anterior.
#' @return Tibble com `firma`, `ano`, as colunas de `grupos`, `da_pareado`,
#'   `firma_par` e `dif_roa` (ROA da firma menos o do par).
#' @references
#' Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance matched
#' discretionary accrual measures. *Journal of Accounting and Economics*,
#' 39(1), 163-197.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' jm <- gr_jones_modificado(prep)
#' head(gr_pareamento_desempenho(jm, prep))
gr_pareamento_desempenho <- function(da, dados = NULL, coluna = "da_jones_mod",
                                     grupos = c("setor", "ano"), roa = c("t", "t-1")) {
  roa <- match.arg(roa)
  v_roa <- if (roa == "t") "roa" else "roa_t1"
  exigir_colunas(da, c("firma", "ano", coluna), "gr_pareamento_desempenho()")
  exigir_firma_ano_unico(da, "gr_pareamento_desempenho()")
  d <- da %>% select(firma, ano, valor_da = dplyr::all_of(coluna))
  extras <- setdiff(c(grupos, v_roa), c("firma", "ano"))
  if (is.null(dados)) {
    exigir_colunas(da, extras, "gr_pareamento_desempenho()")
    d <- dplyr::bind_cols(d, da[, setdiff(extras, names(d)), drop = FALSE])
  } else {
    exigir_colunas(dados, c("firma", "ano", extras), "gr_pareamento_desempenho()")
    d <- left_join(d, dados %>% select(firma, ano, dplyr::all_of(extras)) %>%
                     distinct(firma, ano, .keep_all = TRUE),
                   by = c("firma", "ano"))
  }
  d$roa_par <- d[[v_roa]]
  vazio <- d[0, unique(c("firma", "ano", grupos))]
  vazio$da_pareado <- double(); vazio$firma_par <- d$firma[0]; vazio$dif_roa <- double()
  if (nrow(d) == 0) return(vazio)
  out <- por_grupo(d, grupos, function(g) {
    g$da_pareado <- NA_real_
    g$firma_par <- g$firma[NA_integer_]
    g$dif_roa <- NA_real_
    ok <- which(is.finite(g$valor_da) & is.finite(g$roa_par))
    if (length(ok) < 2) return(g)
    # Ordenado pelo ROA, o vizinho mais próximo é o anterior ou o seguinte.
    o <- ok[order(g$roa_par[ok], g$firma[ok])]
    r <- g$roa_par[o]
    n <- length(o)
    antes <- c(Inf, diff(r))
    depois <- c(diff(r), Inf)
    par <- ifelse(antes <= depois, c(NA, o[-n]), c(o[-1], NA))
    g$da_pareado[o] <- g$valor_da[o] - g$valor_da[par]
    g$firma_par[o] <- g$firma[par]
    g$dif_roa[o] <- g$roa_par[o] - g$roa_par[par]
    g
  })
  out %>%
    select(firma, ano, dplyr::all_of(grupos), da_pareado, firma_par, dif_roa) %>%
    arrange(firma, ano)
}
