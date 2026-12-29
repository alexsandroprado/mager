#' Dados simulados no formato do layout
#'
#' Gera um painel simulado de empresas não financeiras ou de bancos, no
#' formato das abas do layout ([gr_layout_modelo()]). Útil para testar as
#' funções e entender o formato esperado. Os dados não representam
#' companhias reais.
#'
#' Nas empresas, os accruals totais são a variação do capital de giro
#' operacional menos a depreciação, mais um componente discricionário. Nos
#' bancos, a PCLD depende do crescimento da carteira e do lucro antes da
#' provisão (suavização).
#'
#' @param tipo `"empresas"` ou `"bancos"`.
#' @param n_firmas Número de firmas (ou de bancos).
#' @param anos Anos simulados.
#' @param n_setores Número de setores (só para empresas).
#' @param semente Semente aleatória, para reprodutibilidade.
#' @return Tibble no formato da aba correspondente do layout.
#' @export
#' @examples
#' head(gr_dados_exemplo())
#' head(gr_dados_exemplo("bancos"))
gr_dados_exemplo <- function(tipo = c("empresas", "bancos"), n_firmas = NULL,
                             anos = 2014:2024, n_setores = 4, semente = 2026) {
  tipo <- match.arg(tipo)
  if (is.null(n_firmas)) n_firmas <- if (tipo == "empresas") 120 else 25
  n_anos <- length(anos)
  # with_seed preserva o estado do gerador de números aleatórios do usuário
  withr::with_seed(semente, {
    if (tipo == "empresas") simular_empresas(n_firmas, anos, n_anos, n_setores)
    else simular_bancos(n_firmas, anos, n_anos)
  })
}

simular_empresas <- function(n_firmas, anos, n_anos, n_setores) {
  dplyr::bind_rows(purrr::map(seq_len(n_firmas), function(i) {
    cresc <- stats::rnorm(n_anos, 0.06, 0.10)
    ativo <- exp(stats::rnorm(1, log(2e9), 1)) * cumprod(1 + pmax(cresc, -0.5))
    giro <- stats::runif(1, 0.5, 1.2)
    receita <- ativo * giro * exp(stats::rnorm(n_anos, 0, 0.05))
    contas_receber <- receita * stats::runif(1, 0.10, 0.25) * exp(stats::rnorm(n_anos, 0, 0.08))
    estoques <- receita * stats::runif(1, 0.05, 0.15)
    fornecedores <- receita * stats::runif(1, 0.05, 0.12)
    outros_pc <- ativo * 0.03
    caixa <- ativo * stats::runif(1, 0.04, 0.12)
    aplicacoes <- ativo * stats::runif(1, 0, 0.08)
    emprestimos_cp <- ativo * stats::runif(1, 0.03, 0.10)
    imobilizado <- ativo * stats::runif(1, 0.15, 0.60)
    wc_operacional <- contas_receber + estoques - fornecedores - outros_pc
    delta_wc <- c(0, diff(wc_operacional))
    depreciacao <- 0.06 * c(imobilizado[1], utils::head(imobilizado, -1))
    cfo <- ativo * stats::rnorm(n_anos, 0.09, 0.04) - 0.5 * delta_wc
    discricionario <- c(ativo[1], utils::head(ativo, -1)) * stats::rnorm(n_anos, 0, 0.02)
    # Custos proporcionais à receita e despesas à receita do ano anterior,
    # como nos níveis normais de Roychowdhury (2006); sinal da DRE.
    custo <- receita * stats::runif(1, 0.55, 0.80) * exp(stats::rnorm(n_anos, 0, 0.03))
    despesas <- c(receita[1], utils::head(receita, -1)) * stats::runif(1, 0.08, 0.20) *
      exp(stats::rnorm(n_anos, 0, 0.05))
    part_vendas <- stats::runif(1, 0.3, 0.6)
    intangivel <- ativo * stats::runif(1, 0, 0.15)
    tibble::tibble(
      firma = i, nome = sprintf("Empresa %03d", i), ano = as.integer(anos),
      setor = paste("Setor", LETTERS[(i - 1) %% n_setores + 1]), fonte = "con",
      ativo_total = ativo, ativo_circulante = caixa + aplicacoes + contas_receber + estoques,
      caixa = caixa, aplicacoes_cp = aplicacoes, contas_receber = contas_receber,
      estoques = estoques, imobilizado = imobilizado, intangivel = intangivel,
      passivo_circulante = fornecedores + outros_pc + emprestimos_cp,
      emprestimos_cp = emprestimos_cp, receita = receita, custo_vendas = -custo,
      despesas_vendas = -despesas * part_vendas,
      despesas_administrativas = -despesas * (1 - part_vendas),
      lucro_liquido = cfo + delta_wc - depreciacao + discricionario, cfo = cfo
    )
  }))
}

simular_bancos <- function(n_bancos, anos, n_anos) {
  dplyr::bind_rows(purrr::map(seq_len(n_bancos), function(i) {
    cresc <- stats::rnorm(n_anos, 0.07, 0.08)
    ativo <- exp(stats::rnorm(1, log(5e10), 1.2)) * cumprod(1 + pmax(cresc, -0.3))
    carteira <- ativo * stats::runif(1, 0.3, 0.6) * exp(stats::rnorm(n_anos, 0, 0.03))
    carteira_t1 <- c(carteira[1] / 1.07, utils::head(carteira, -1))
    lucro_antes <- ativo * stats::rnorm(n_anos, 0.02, 0.006)
    pcld_liquida <- carteira_t1 * (0.015 + 0.10 * (carteira - carteira_t1) / carteira_t1 +
                                     0.15 * lucro_antes / carteira_t1 + stats::rnorm(n_anos, 0, 0.004))
    tibble::tibble(
      firma = 1000 + i, nome = sprintf("Banco %02d", i), ano = as.integer(anos), fonte = "con",
      ativo_total = ativo, carteira_credito = carteira, pcld = -pcld_liquida,
      lucro_liquido = lucro_antes - pcld_liquida
    )
  }))
}
