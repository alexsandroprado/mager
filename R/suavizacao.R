#' Medidas de suavização e de discricionariedade de Leuz, Nanda e Wysocki (2003)
#'
#' Calcula as medidas de gerenciamento de resultados de Leuz, Nanda e
#' Wysocki (2003), por firma ou por grupo de firmas:
#' * `em1`: desvio-padrão do lucro dividido pelo desvio-padrão do fluxo de
#'   caixa operacional, ambos sobre o ativo de t-1. Valores menores indicam
#'   lucros mais suaves que o caixa;
#' * `em2`: correlação de Spearman entre a variação dos accruals totais e a
#'   do fluxo de caixa operacional, ambas sobre o ativo de t-1. Valores mais
#'   negativos indicam que os accruals compensam as oscilações do caixa;
#' * `em3`: mediana da razão entre o valor absoluto dos accruals totais e o
#'   do fluxo de caixa operacional. Valores maiores indicam maior
#'   discricionariedade;
#' * `em4` (só por grupo): número de pequenos lucros dividido pelo de
#'   pequenos prejuízos, com o lucro líquido sobre o ativo de t-1 entre 0 e
#'   `limite` e entre `-limite` e 0, respectivamente.
#'
#' @details
#' Leuz, Nanda e Wysocki (2003) calculam as medidas por país: `em1` é a
#' mediana das razões de cada firma, `em2` é a correlação no conjunto das
#' firmas-ano e `em3`, a mediana das razões de cada firma-ano. Com
#' `nivel = "grupo"`, a função reproduz esse cálculo para cada grupo (por
#' exemplo, setor ou ano) e acrescenta `em_agregado`, a média das posições
#' do grupo nas quatro medidas, com `em1` e `em2` multiplicadas por -1, de
#' modo que valores maiores indicam mais gerenciamento. Como `em1` usa a
#' série temporal de cada firma dentro do grupo, ela (e, com ela,
#' `em_agregado`) fica sem valor em grupos que incluem o ano. Com
#' `nivel = "firma"`,
#' a função calcula `em1`, `em2` e `em3` com os anos de cada firma, para uso
#' como variável em pesquisas no nível da firma; com `janela`, uma medida por
#' firma e ano, com os anos t-janela+1 a t.
#'
#' Diferenças em relação ao artigo: o lucro é o lucro líquido (e não o lucro
#' operacional), e os accruals e o fluxo de caixa vêm da demonstração dos
#' fluxos de caixa, e não do balanço. Os accruals totais incluem, portanto,
#' a depreciação e os itens não operacionais.
#'
#' @param dados Painel preparado por [gr_preparar()] ou resultado de
#'   [gr_estimar_todos()].
#' @param nivel `"firma"` (padrão) ou `"grupo"`.
#' @param grupos Com `nivel = "grupo"`, colunas que definem os grupos.
#' @param n_min_anos Mínimo de anos por firma (ou por janela) para `em1`,
#'   `em2` e `em3` no nível da firma e para entrar na mediana de `em1` no
#'   nível do grupo.
#' @param janela `NULL` (padrão) ou o número de anos da janela móvel, no
#'   nível da firma.
#' @param n_min Mínimo de firmas-ano por grupo, no nível do grupo.
#' @param limite Limite dos pequenos lucros e prejuízos, em proporção do
#'   ativo de t-1.
#' @return No nível da firma, tibble com `firma` (e `ano`, com `janela`),
#'   `n_obs`, `em1`, `em2` e `em3`. No nível do grupo, tibble com as colunas
#'   de `grupos`, `n_firmas`, `n_obs`, `em1` a `em4` e `em_agregado`.
#' @references
#' Leuz, C., Nanda, D., & Wysocki, P. D. (2003). Earnings management and
#' investor protection: An international comparison. *Journal of Financial
#' Economics*, 69(3), 505-527.
#' @seealso [gr_descontinuidade()], para o teste formal de descontinuidade
#'   em torno do lucro zero.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' head(gr_suavizacao(prep))
#' gr_suavizacao(prep, nivel = "grupo", grupos = "setor")
gr_suavizacao <- function(dados, nivel = c("firma", "grupo"), grupos = "setor", n_min_anos = 5,
                          janela = NULL, n_min = 10, limite = 0.01) {
  nivel <- match.arg(nivel)
  if (inherits(dados, "gr_resultado")) dados <- dados$dados
  vars <- c("roa", "cfo_esc", "ta_esc", "dta_esc", "dcfo_esc")
  checar_preparado(dados, c("firma", "ano", vars), "gr_suavizacao()")
  if (!is.numeric(n_min_anos) || length(n_min_anos) != 1 || is.na(n_min_anos) || n_min_anos < 3) {
    stop("`n_min_anos` deve ser um n\u00FAmero maior ou igual a 3.", call. = FALSE)
  }
  if (!is.null(janela) &&
      (!is.numeric(janela) || length(janela) != 1 || is.na(janela) || janela < n_min_anos)) {
    stop("`janela` deve ser um n\u00FAmero de anos maior ou igual a `n_min_anos`.", call. = FALSE)
  }
  d <- tibble::as_tibble(dplyr::ungroup(dados))
  if (nivel == "grupo") {
    if (!is.null(janela)) stop("`janela` s\u00F3 vale com nivel = \"firma\".", call. = FALSE)
    checar_preparado(d, grupos, "gr_suavizacao()")
    return(suavizacao_grupo(d, grupos, n_min_anos, n_min, limite))
  }
  if (is.null(janela)) {
    return(d %>%
      group_by(firma) %>%
      summarise(medidas_suavizacao(.data$roa, .data$cfo_esc, .data$ta_esc, .data$dta_esc,
                                   .data$dcfo_esc, n_min_anos), .groups = "drop") %>%
      filter(.data$n_obs >= n_min_anos))
  }
  base <- d %>% select(firma, ano, dplyr::all_of(vars))
  base %>%
    inner_join(base %>% distinct(firma, ano_ref = ano), by = "firma",
               relationship = "many-to-many") %>%
    filter(ano <= ano_ref, ano > ano_ref - janela) %>%
    group_by(firma, ano_ref) %>%
    summarise(medidas_suavizacao(.data$roa, .data$cfo_esc, .data$ta_esc, .data$dta_esc,
                                 .data$dcfo_esc, n_min_anos), .groups = "drop") %>%
    filter(.data$n_obs >= n_min_anos) %>%
    rename(ano = ano_ref) %>%
    arrange(firma, ano)
}

# em1, em2 e em3 de um conjunto de firmas-ano de uma firma. `n_obs` conta os
# anos com lucro, caixa e accruals; em2 exige `n_min` pares de variações.
medidas_suavizacao <- function(lucro, cfo, ta, dta, dcfo, n_min) {
  ok <- is.finite(lucro) & is.finite(cfo) & is.finite(ta)
  okv <- is.finite(dta) & is.finite(dcfo)
  sd_cfo <- if (sum(ok) >= 2) stats::sd(cfo[ok]) else NA_real_
  em1 <- if (is.finite(sd_cfo) && sd_cfo > 0) stats::sd(lucro[ok]) / sd_cfo else NA_real_
  em2 <- if (sum(okv) >= n_min) correlacao_spearman(dta[okv], dcfo[okv]) else NA_real_
  em3 <- mediana_razao(ta[ok], cfo[ok])
  tibble::tibble(n_obs = sum(ok), em1 = em1, em2 = em2, em3 = em3)
}

correlacao_spearman <- function(x, y) {
  if (length(x) < 3 || stats::sd(x) == 0 || stats::sd(y) == 0) return(NA_real_)
  stats::cor(x, y, method = "spearman")
}

mediana_razao <- function(ta, cfo) {
  r <- abs(ta) / abs(cfo)
  r <- r[is.finite(r)]
  if (length(r) == 0) NA_real_ else stats::median(r)
}

# Medidas por grupo, como em Leuz, Nanda e Wysocki (2003), que as calculam
# por país.
suavizacao_grupo <- function(d, grupos, n_min_anos, n_min, limite) {
  firmas <- d %>%
    group_by(dplyr::across(dplyr::all_of(c(grupos, "firma")))) %>%
    summarise(medidas_suavizacao(.data$roa, .data$cfo_esc, .data$ta_esc, .data$dta_esc,
                                 .data$dcfo_esc, n_min_anos), .groups = "drop") %>%
    filter(.data$n_obs >= n_min_anos) %>%
    group_by(dplyr::across(dplyr::all_of(grupos))) %>%
    summarise(em1 = stats::median(.data$em1, na.rm = TRUE), .groups = "drop")
  out <- d %>%
    filter(is.finite(.data$roa), is.finite(.data$cfo_esc), is.finite(.data$ta_esc)) %>%
    group_by(dplyr::across(dplyr::all_of(grupos))) %>%
    summarise(
      n_firmas = dplyr::n_distinct(firma),
      n_obs = dplyr::n(),
      em2 = {
        okv <- is.finite(.data$dta_esc) & is.finite(.data$dcfo_esc)
        if (sum(okv) >= n_min) correlacao_spearman(.data$dta_esc[okv], .data$dcfo_esc[okv]) else NA_real_
      },
      em3 = mediana_razao(.data$ta_esc, .data$cfo_esc),
      em4 = {
        lucros <- sum(.data$roa >= 0 & .data$roa <= limite)
        prejuizos <- sum(.data$roa >= -limite & .data$roa < 0)
        if (prejuizos > 0) lucros / prejuizos else NA_real_
      },
      .groups = "drop") %>%
    filter(.data$n_obs >= n_min) %>%
    left_join(firmas, by = grupos) %>%
    select(dplyr::all_of(grupos), n_firmas, n_obs, em1, em2, em3, em4)
  if (nrow(out) == 0) {
    out$em_agregado <- double()
    return(out)
  }
  posicoes <- cbind(rank(-out$em1, na.last = "keep"), rank(-out$em2, na.last = "keep"),
                    rank(out$em3, na.last = "keep"), rank(out$em4, na.last = "keep"))
  out$em_agregado <- rowMeans(posicoes)
  out %>% arrange(dplyr::desc(.data$em_agregado))
}
