rotulos_testes <- c(jones = "Jones", jones_modificado = "Jones Modificado",
                    jones_mod_pareado = "Jones Mod. pareado",
                    kothari = "Kothari (ROA t)", kothari_t1 = "Kothari (ROA t-1)",
                    kasznik = "Kasznik", pae = "Pae", ball_shivakumar = "Ball-Shivakumar",
                    dechow_2012 = "Dechow et al. (2012)", paulo = "Paulo")

#' Testes de especificação e de poder dos modelos de accruals
#'
#' Avalia os modelos de accruals discricionários com o desenho de Dechow,
#' Sloan e Sweeney (1995), na versão de Kothari, Leone e Wasley (2005) para
#' modelos estimados em cross-section: em `n_rep` amostras de `n_amostra`
#' firmas-ano, testa se a média dos accruals discricionários é zero (teste t
#' unicaudal ao nível `alfa`).
#'
#' * **Especificação** (erro tipo I): amostras aleatórias e, se
#'   `estratos = TRUE`, amostras dos quartis inferior e superior de ROA,
#'   crescimento da receita, CFO e tamanho (ativo de t-1), formados em cada
#'   ano. Sem manipulação, um modelo bem especificado rejeita a hipótese nula
#'   em cerca de `alfa` das amostras; taxas maiores indicam que o modelo
#'   confunde a característica da amostra com gerenciamento.
#' * **Poder** (erro tipo II): soma-se manipulação artificial (`niveis`, em
#'   proporção do ativo de t-1) aos accruals totais das firmas-ano sorteadas,
#'   antes de estimar os modelos, e mede-se a frequência com que ela é
#'   detectada. A parcela `vendas_prazo` da manipulação é tratada como venda a
#'   prazo e somada à variação da receita e das contas a receber (e à receita,
#'   no modelo de Paulo), como em Kothari, Leone e Wasley (2005). Como a
#'   manipulação também aumenta o lucro, o ROA de t (e o seu quadrado) recebe
#'   o mesmo acréscimo; o fluxo de caixa operacional não muda, pois a
#'   manipulação é feita por accruals. No Jones Modificado pareado, o par é
#'   escolhido depois da manipulação, pelo ROA já alterado.
#'
#' @details
#' Todos os modelos são comparados na mesma base: as firmas-ano com accrual
#' discricionário em todos os modelos escolhidos. Ficam de fora o modelo de
#' Kang e Sivaramakrishnan, que cobre parte pequena da amostra, e o de
#' McNichols, cuja variável dependente são os accruals de capital de giro.
#'
#' Cada repetição do teste de poder reestima os modelos: com os dados da CVM
#' de 2014 a 2025 e todos os modelos, cerca de 4 segundos por repetição, ou
#' pouco mais de uma hora com 250 repetições e quatro níveis. Para uma avaliação rápida, use `n_rep` menor.
#' Com `semente`, os resultados são reprodutíveis, e cada nível de
#' manipulação usa uma semente própria, derivada de `semente` e do nível:
#' acrescentar ou retirar níveis não altera os resultados dos demais, e os
#' níveis podem ser rodados em sessões separadas.
#'
#' Limitações: a manipulação não é revertida no ano seguinte. Como os
#' accruals totais são o lucro menos o CFO, as amostras de CFO extremo tendem
#' a rejeitar a hipótese nula nos modelos que não controlam o CFO, e as de
#' ROA extremo, nos que não controlam o desempenho (ver a seção de
#' resultados de referência da vinheta).
#'
#' @param dados Painel firma-ano (formato de [cvm_painel()] ou do layout) ou,
#'   se `preparar = FALSE`, o resultado de [gr_preparar()].
#' @param modelos Modelos a comparar: `"jones"`, `"jones_modificado"`,
#'   `"jones_mod_pareado"` (Jones Modificado pareado pelo ROA de t, ver
#'   [gr_pareamento_desempenho()]), `"kothari"` (ROA de t), `"kothari_t1"`
#'   (ROA de t-1), `"kasznik"`, `"pae"`, `"ball_shivakumar"`,
#'   `"dechow_2012"` (ver [gr_dechow_reversao()]) e `"paulo"`.
#' @param n_amostra Firmas-ano por amostra.
#' @param n_rep Número de amostras em cada teste.
#' @param niveis Manipulação induzida no teste de poder, em proporção do
#'   ativo de t-1 (negativos testam gerenciamento que reduz o lucro). `NULL`
#'   omite o teste de poder.
#' @param alfa Nível de significância dos testes t.
#' @param estratos Se `TRUE`, inclui as amostras dos quartis extremos no teste
#'   de especificação.
#' @param vendas_prazo Parcela da manipulação tratada como venda a prazo.
#' @param semente Semente aleatória, para reprodutibilidade, ou `NULL`.
#' @param verbose Se `TRUE`, informa o andamento do teste de poder.
#' @inheritParams gr_estimar_todos
#' @return Objeto da classe `gr_testes`: lista com `especificacao` (taxa de
#'   rejeição da hipótese nula por amostra e modelo, contra as alternativas
#'   de accruals positivos e negativos), `poder` (taxa de detecção por nível
#'   de manipulação e modelo), `n_base` (firmas-ano da base comum) e
#'   `parametros`.
#' @references
#' Dechow, P. M., Sloan, R. G., & Sweeney, A. P. (1995). Detecting earnings
#' management. *The Accounting Review*, 70(2), 193-225.
#'
#' Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance matched
#' discretionary accrual measures. *Journal of Accounting and Economics*,
#' 39(1), 163-197.
#' @seealso [gr_grafico()] para a curva de poder e, com
#'   `tipo = "especificacao"`, o quadro das taxas de rejeição.
#' @export
#' @examples
#' \donttest{
#' # Poucas repetições, só para ilustrar; numa pesquisa, use o padrão
#' # (n_rep = 250) ou mais
#' tst <- gr_testar_modelos(gr_dados_exemplo(n_firmas = 80),
#'                          modelos = c("jones_modificado", "kothari"),
#'                          n_rep = 10, niveis = c(0.02, 0.10), semente = 1)
#' tst
#' }
gr_testar_modelos <- function(dados, modelos = names(rotulos_testes), n_amostra = 100,
                              n_rep = 250, niveis = c(0.01, 0.02, 0.04, 0.10), alfa = 0.05,
                              estratos = TRUE, vendas_prazo = 0.5, semente = NULL,
                              preparar = TRUE, exigir_receita_positiva = TRUE,
                              winsorizar = 0.01, n_min = 10, n_min_paulo = 30,
                              verbose = TRUE) {
  modelos <- match.arg(modelos, names(rotulos_testes), several.ok = TRUE)
  if (n_amostra < 2 || n_rep < 1) stop("Use n_amostra >= 2 e n_rep >= 1.", call. = FALSE)
  prep <- if (preparar) {
    gr_preparar(dados, exigir_receita_positiva = exigir_receita_positiva, winsorizar = winsorizar)
  } else {
    tibble::as_tibble(dplyr::ungroup(dados))
  }
  exigir_colunas(prep, c("firma", "ano", "roa", "drec_esc", "cfo_esc", "ativo_total_t1"),
                 "gr_testar_modelos()")
  estimar <- function(p) estimar_para_testes(p, modelos, n_min, n_min_paulo)

  base <- estimar(prep) %>%
    filter(dplyr::if_all(dplyr::all_of(modelos), ~ !is.na(.x))) %>%
    left_join(select(prep, firma, ano, roa, drec_esc, cfo_esc, ativo_total_t1),
              by = c("firma", "ano"))
  if (nrow(base) < n_amostra) {
    stop("A base comum dos modelos tem ", nrow(base), " firmas-ano, menos que n_amostra (",
         n_amostra, "). Reduza n_amostra ou retire modelos (o de Paulo exige as colunas ",
         "de custos, despesas, estoques e intang\u00EDvel).", call. = FALSE)
  }
  base <- base %>%
    group_by(ano) %>%
    mutate(q_roa = dplyr::ntile(roa, 4), q_cresc = dplyr::ntile(drec_esc, 4),
           q_cfo = dplyr::ntile(cfo_esc, 4), q_tam = dplyr::ntile(ativo_total_t1, 4)) %>%
    ungroup()

  # Nomes com acento entram por setNames(): como nome de argumento, seriam
  # convertidos para a codificação da sessão que instala o pacote.
  amostras <- stats::setNames(list(base), "Aleat\u00F3ria")
  if (estratos) {
    amostras <- c(amostras, list(
      "ROA: quartil inferior"         = filter(base, q_roa == 1),
      "ROA: quartil superior"         = filter(base, q_roa == 4),
      "Crescimento: quartil inferior" = filter(base, q_cresc == 1),
      "Crescimento: quartil superior" = filter(base, q_cresc == 4),
      "CFO: quartil inferior"         = filter(base, q_cfo == 1),
      "CFO: quartil superior"         = filter(base, q_cfo == 4),
      "Tamanho: quartil inferior"     = filter(base, q_tam == 1),
      "Tamanho: quartil superior"     = filter(base, q_tam == 4)))
  }

  com_semente <- function(s, expr) if (is.null(semente)) expr else withr::with_seed(s, expr)

  especificacao <- com_semente(semente, dplyr::bind_rows(purrr::imap(amostras, function(d, nm) {
    k <- length(modelos)
    if (nrow(d) < n_amostra) {
      if (verbose) message("Amostra '", nm, "' com menos de ", n_amostra, " firmas-ano: omitida.")
      r <- matrix(NA_real_, 2 * k, 1)
    } else {
      r <- replicate(n_rep, {
        s <- d[sample.int(nrow(d), n_amostra), , drop = FALSE]
        c(vapply(modelos, function(v) rejeita_t(s[[v]], "greater", alfa), numeric(1)),
          vapply(modelos, function(v) rejeita_t(s[[v]], "less", alfa), numeric(1)))
      })
      r <- matrix(r, nrow = 2 * k)
    }
    tibble::tibble(amostra = nm, modelo = unname(rotulos_testes[modelos]),
                   n_disponivel = nrow(d),
                   rejeicao_positivo = rowMeans(r[seq_len(k), , drop = FALSE], na.rm = TRUE),
                   rejeicao_negativo = rowMeans(r[k + seq_len(k), , drop = FALSE], na.rm = TRUE))
  })))

  chave_prep <- paste(prep$firma, prep$ano)
  poder <- dplyr::bind_rows(purrr::map(niveis, function(nivel) {
    if (verbose) {
      message("Poder: manipula\u00E7\u00E3o de ", format(nivel * 100), "% do ativo (",
              n_rep, " amostras)...")
    }
    h1 <- if (nivel >= 0) "greater" else "less"
    r <- com_semente(semente + as.integer(round(nivel * 1e4)), replicate(n_rep, {
      alvo <- base[sample.int(nrow(base), n_amostra), c("firma", "ano")]
      chave <- paste(alvo$firma, alvo$ano)
      p <- induzir_manipulacao(prep, match(chave, chave_prep), nivel, vendas_prazo)
      est <- estimar(p)
      s <- est[match(chave, paste(est$firma, est$ano)), , drop = FALSE]
      vapply(modelos, function(v) rejeita_t(s[[v]], h1, alfa), numeric(1))
    }))
    r <- matrix(r, nrow = length(modelos))
    tibble::tibble(nivel = nivel, modelo = unname(rotulos_testes[modelos]),
                   deteccao = rowMeans(r, na.rm = TRUE))
  }))
  if (length(niveis) == 0) {
    poder <- tibble::tibble(nivel = double(), modelo = character(), deteccao = double())
  }

  structure(list(especificacao = especificacao, poder = poder, n_base = nrow(base),
                 fontes_cvm = cvm_fontes(dados),
                 parametros = list(modelos = modelos, n_amostra = n_amostra, n_rep = n_rep,
                                   alfa = alfa, vendas_prazo = vendas_prazo, semente = semente)),
            class = "gr_testes")
}

# Accruals discricionários dos modelos escolhidos, uma coluna por modelo.
estimar_para_testes <- function(p, modelos, n_min, n_min_paulo) {
  chave <- c("firma", "ano")
  out <- dplyr::distinct(p, firma, ano)
  juntar <- function(out, d, coluna, nome) {
    left_join(out, tibble::tibble(firma = d$firma, ano = d$ano, !!nome := d[[coluna]]), by = chave)
  }
  if ("jones" %in% modelos) out <- juntar(out, gr_jones(p, n_min = n_min), "da_jones", "jones")
  if ("jones_modificado" %in% modelos) {
    out <- juntar(out, gr_jones_modificado(p, n_min = n_min), "da_jones_mod", "jones_modificado")
  }
  if ("jones_mod_pareado" %in% modelos) {
    pd <- gr_pareamento_desempenho(gr_jones_modificado(p, n_min = n_min), p)
    out <- juntar(out, pd, "da_pareado", "jones_mod_pareado")
  }
  if ("kothari" %in% modelos) out <- juntar(out, gr_kothari(p, n_min = n_min), "da_kothari", "kothari")
  if ("kothari_t1" %in% modelos) {
    out <- juntar(out, gr_kothari(p, n_min = n_min, roa = "t-1"), "da_kothari", "kothari_t1")
  }
  if ("kasznik" %in% modelos) out <- juntar(out, gr_kasznik(p, n_min = n_min), "da_kasznik", "kasznik")
  if ("pae" %in% modelos) out <- juntar(out, gr_pae(p, n_min = n_min), "da_pae", "pae")
  if ("ball_shivakumar" %in% modelos) {
    out <- juntar(out, gr_ball_shivakumar(p, n_min = n_min), "da_ball_shivakumar", "ball_shivakumar")
  }
  if ("dechow_2012" %in% modelos) {
    out <- juntar(out, gr_dechow_reversao(p, n_min = n_min), "da_dhks", "dechow_2012")
  }
  if ("paulo" %in% modelos) {
    out <- juntar(out, gr_paulo(p, n_min = n_min_paulo, n_min_roychowdhury = n_min),
                  "da_paulo", "paulo")
  }
  out
}

# Soma a manipulação aos accruals totais (e ao ROA de t) das linhas `i`; a
# parcela de vendas a prazo vai também para a variação da receita, das contas
# a receber e para a receita.
induzir_manipulacao <- function(p, i, nivel, vendas_prazo) {
  acrescimo <- c(ta_esc = nivel, roa = nivel, drec_esc = nivel * vendas_prazo,
                 dcr_esc = nivel * vendas_prazo, rec_esc = nivel * vendas_prazo)
  for (v in intersect(names(acrescimo), names(p))) p[[v]][i] <- p[[v]][i] + acrescimo[[v]]
  if ("roa2" %in% names(p)) p$roa2[i] <- p$roa[i]^2
  p
}

# 1 se o teste t unicaudal rejeita média zero, 0 se não, NA se não há
# variação.
rejeita_t <- function(x, h1, alfa) {
  x <- x[is.finite(x)]
  if (length(x) < 2 || stats::sd(x) == 0) return(NA_real_)
  as.numeric(stats::t.test(x, alternative = h1)$p.value < alfa)
}

#' @export
print.gr_testes <- function(x, ...) {
  pr <- x$parametros
  cat("Testes de especifica\u00E7\u00E3o e de poder dos modelos de accruals\n")
  cat(pr$n_rep, "amostras de", pr$n_amostra, "firmas-ano; base comum:", x$n_base,
      "firmas-ano; teste t unicaudal a", format(pr$alfa * 100), "%\n\n")
  pct <- function(v) ifelse(is.na(v), "-", sprintf("%.0f%%", 100 * v))
  largura <- function(d, linhas, valor) {
    mods <- unique(d$modelo)
    m <- sapply(mods, function(mo) valor(d[d$modelo == mo, ]))
    m <- matrix(m, ncol = length(mods), dimnames = list(linhas, mods))
    print(noquote(m))
  }
  cat("Especifica\u00E7\u00E3o: % de amostras sem manipula\u00E7\u00E3o que rejeitam DA = 0",
      "(DA > 0 / DA < 0); o esperado \u00E9 cerca de", format(pr$alfa * 100), "%.\n")
  e <- x$especificacao
  largura(e, unique(e$amostra),
          function(d) paste(pct(d$rejeicao_positivo), "/", pct(d$rejeicao_negativo)))
  if (nrow(x$poder) > 0) {
    cat("\nPoder: % de amostras em que a manipula\u00E7\u00E3o induzida \u00E9 detectada.\n")
    po <- x$poder
    largura(po, paste0(trimws(format(unique(po$nivel) * 100)), "% do ativo"),
            function(d) pct(d$deteccao))
  }
  invisible(x)
}
