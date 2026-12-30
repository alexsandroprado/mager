#' Gráficos das medidas de gerenciamento de resultados
#'
#' Faz, com o pacote ggplot2, o histograma do teste de descontinuidade, a
#' evolução das medidas por ano ou a sua comparação entre grupos, o perfil
#' de uma firma em relação ao seu setor, a qualidade dos accruals e os
#' testes de especificação e de poder dos modelos.
#'
#' @details
#' O gráfico depende do objeto e dos argumentos:
#' * com [gr_descontinuidade()], o histograma da variável, com os intervalos
#'   vizinhos ao corte em destaque e a frequência esperada como ponto;
#' * com [gr_estimar_todos()], a média do valor absoluto de cada medida por
#'   ano;
#' * com `por`, a mesma média por ano em cada grupo ou, com mais de seis
#'   grupos (caso dos setores), a média de todo o período, em ordem;
#' * com `firma`, a medida da firma em cada ano, com sinal, sobre a
#'   barra que vai do primeiro ao terceiro quartil do seu setor no ano;
#' * com a medida `"aq_dd"`, a qualidade dos accruals (tabela `aq` do
#'   resultado), que tem um só valor por firma: o histograma das firmas, com
#'   a posição de `firma`, se informada, ou a mediana e os quartis de cada
#'   grupo de `por` (o do último ano da firma);
#' * com [gr_testar_modelos()], a curva de poder ou, com
#'   `tipo = "especificacao"`, as taxas de rejeição sem manipulação.
#'
#' O padrão é o valor absoluto porque a média com sinal dos resíduos é zero
#' em cada grupo de estimação, por construção (veja [gr_descritiva()], que
#' também dá os números de cada gráfico).
#'
#' @section Parâmetros de interpretação:
#' Com `interpretar = TRUE`, a nota abaixo do gráfico traz as referências
#' para a leitura, calculadas com os próprios resultados:
#' * **Descontinuidade**: os valores críticos do teste unicaudal (z de 1,64 a
#'   5% e de 2,33 a 1%, negativos abaixo do corte e positivos acima) e a
#'   conclusão. Só é indício completo o salto significativo dos dois lados.
#' * **Média do valor absoluto**: a conversão para porcentagem do deflator
#'   (0,05 equivale a 5% do ativo) e a média geral como linha tracejada.
#'   Quanto maior, maior a magnitude, sem indicar a direção.
#' * **Medidas com sinal**: a direção do efeito sobre o lucro, que depende da
#'   medida. Accruals, produção anormal e REM positivos aumentam o lucro;
#'   despesas anormais negativas o aumentam; PCLD discricionária positiva o
#'   reduz.
#' * **Perfil da firma**: o número de anos fora da barra, isto é, abaixo do
#'   primeiro ou acima do terceiro quartil do setor. Metade das firmas do
#'   setor está sempre fora: a posição é relativa, e não um teste.
#' * **Qualidade dos accruals**: é um desvio-padrão, e valores maiores
#'   indicam pior qualidade. A nota converte a mediana para porcentagem do
#'   ativo médio e, com `firma`, informa a parcela das firmas com qualidade
#'   melhor que a dela.
#' * **Poder**: a referência usual de 80% de detecção e o nível do teste
#'   (`alfa`), que é a taxa esperada sem manipulação. A comparação só vale
#'   entre modelos bem especificados: um modelo que rejeita demais sem
#'   manipulação também parece mais poderoso.
#' * **Especificação**: a faixa em que a taxa de rejeição de um modelo bem
#'   especificado fica em 95% dos casos, pela distribuição binomial com
#'   `n_rep` amostras (de 2,4% a 8% com 250 amostras a 5%). Acima dela, o
#'   modelo acusa gerenciamento onde não há; abaixo, rejeita de menos.
#'
#' Não há na literatura um valor dos accruals discricionários a partir do
#' qual se conclua que houve gerenciamento. Por isso, as notas comparam com
#' o setor, o período ou a média, e não classificam as firmas.
#'
#' @details
#' O resultado é um objeto do ggplot2: pode ser alterado com `+` e gravado
#' com `ggplot2::ggsave()`.
#'
#' @param x Resultado de [gr_descontinuidade()], [gr_estimar_todos()],
#'   [gr_dllp()] ou [gr_testar_modelos()].
#' @param variaveis Medidas do gráfico, até seis. O padrão é a primeira
#'   medida disponível entre Kothari, Jones e a PCLD discricionária. Com
#'   `por` ou `firma`, só uma. `"aq_dd"` é a qualidade dos accruals.
#' @param por Coluna que define os grupos, como `"setor"`.
#' @param firma Código da firma (coluna `firma`).
#' @param absoluto Se `TRUE` (padrão), usa a média do valor absoluto; se
#'   `FALSE`, a média com sinal. Não se aplica a `firma`.
#' @param interpretar Se `TRUE` (padrão), inclui a nota com os parâmetros de
#'   interpretação e a linha da média do período.
#' @param tipo Com [gr_testar_modelos()], `"poder"` (padrão) ou
#'   `"especificacao"`.
#' @param ... Não utilizado.
#' @return Objeto `ggplot`.
#' @seealso [gr_descontinuidade()], [gr_descritiva()], [gr_testar_modelos()] e
#'   [gr_qualidade_accruals()].
#' @export
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' res <- gr_estimar_todos(gr_dados_exemplo(n_firmas = 60))
#' gr_grafico(gr_descontinuidade(res))
#' gr_grafico(res, "da_kothari", por = "setor")
#' gr_grafico(res, "da_kothari", firma = 1)
#' gr_grafico(res, "aq_dd", firma = 1)
gr_grafico <- function(x, ...) UseMethod("gr_grafico")

#' @export
gr_grafico.default <- function(x, ...) {
  stop("gr_grafico(): use o resultado de gr_descontinuidade(), gr_estimar_todos(), gr_dllp() ou ",
       "gr_testar_modelos().", call. = FALSE)
}

exigir_ggplot2 <- function() {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Os gr\u00E1ficos usam o pacote ggplot2: install.packages(\"ggplot2\").", call. = FALSE)
  }
}

# Seis cores que se distinguem também com daltonismo, sempre na mesma ordem.
# A forma dos pontos repete a informação.
# Dez cores e formas: o gráfico de poder fixa uma por modelo testado.
cores_grafico <- c("#E06A12", "#2A78D6", "#1BAF7A", "#4A3AA7", "#D55181", "#C98500",
                   "#0E8A8C", "#8A5A3B", "#5E6E85", "#A3203A")
formas_grafico <- c(16, 17, 15, 18, 25, 4, 3, 8, 1, 2)
cinza_grafico <- "#4B4B4D"

rotulo_num <- function(d = NULL) {
  function(v) {
    casas <- if (is.null(d)) max(0, nchar(sub("^[^.]*\\.?", "", format(stats::na.omit(v), scientific = FALSE,
                                                                       trim = TRUE)))) else d
    ifelse(is.na(v), NA, num_br(v, casas))
  }
}

tema_grafico <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_blank(),
                   panel.grid.major.y = ggplot2::element_line(colour = "#E6E6E8", linewidth = 0.3),
                   axis.text = ggplot2::element_text(colour = "#59595C"),
                   axis.title = ggplot2::element_text(colour = cinza_grafico),
                   legend.position = "top", legend.justification = "left",
                   legend.title = ggplot2::element_blank(),
                   plot.title = ggplot2::element_text(face = "bold", colour = "#333335"),
                   plot.subtitle = ggplot2::element_text(colour = "#59595C"),
                   plot.title.position = "plot", plot.caption.position = "plot",
                   plot.caption = ggplot2::element_text(hjust = 0, colour = "#59595C", size = 8.5,
                                                        lineheight = 1.15,
                                                        margin = ggplot2::margin(t = 10)))
}

# Nota de leitura, uma frase por linha; as longas são quebradas.
nota_leitura <- function(...) {
  linhas <- unlist(lapply(c(...), strwrap, width = 112))
  if (length(linhas) == 0) NULL else paste(linhas, collapse = "\n")
}

# O que divide a medida (para ler 0,05 como 5%).
deflator_medida <- function(v) {
  d <- ifelse(v %in% c("da_mcnichols", "residuo_dd"), "do ativo m\u00E9dio",
              ifelse(v == "dllp", "da carteira de cr\u00E9dito de t-1",
                     ifelse(v == "rem_padronizado", "desvios-padr\u00E3o",
                            ifelse(v %in% names(rotulos_medidas), "do ativo de t-1", NA))))
  d <- unique(d)
  if (length(d) == 1) d else "do deflator de cada medida"
}

# Efeito dos valores com sinal sobre o lucro.
direcao_medida <- function(v) {
  aumenta <- "Acima de zero, a medida aumenta o lucro; abaixo, reduz."
  switch(v,
    da_jones = , da_jones_mod = , da_pareado = , da_kothari = , da_ks_iv = , da_kasznik = ,
    da_pae = , da_ball_shivakumar = , da_dhks = , da_mcnichols = , da_paulo = aumenta,
    ab_prod = "Acima de zero, produ\u00E7\u00E3o acima do normal, que dilui custos fixos e aumenta o lucro.",
    ab_desp = "Abaixo de zero, despesas menores que as normais, o que aumenta o lucro.",
    ab_cfo = "Abaixo de zero, caixa menor que o normal, compat\u00EDvel com descontos ou superprodu\u00E7\u00E3o.",
    rem = , rem_cfo_desp = , rem_padronizado =
      "Acima de zero, decis\u00F5es operacionais que aumentam o lucro; abaixo, que reduzem.",
    dllp = "Acima de zero, provis\u00E3o maior que a esperada, que reduz o lucro; abaixo, que aumenta.",
    residuo_dd = "Mede o erro de estima\u00E7\u00E3o dos accruals: importa a dist\u00E2ncia de zero, e n\u00E3o o sinal.",
    NULL)
}

sem_limite <- paste("N\u00E3o h\u00E1 valor a partir do qual se conclua que houve gerenciamento:",
                    "a leitura \u00E9 por compara\u00E7\u00E3o.")

nota_media <- function(variaveis, exemplo, absoluto) {
  if (length(variaveis) > 1) exemplo <- 0.05
  deflator <- deflator_medida(variaveis)
  leitura <- if (isTRUE(deflator == "desvios-padr\u00E3o")) {
    "Leitura: medida em desvios-padr\u00E3o (soma de tr\u00EAs componentes padronizados)"
  } else {
    paste0("Leitura: ", num_br(exemplo, 3), " equivale a ", num_br(100 * exemplo, 1), "% ", deflator)
  }
  nota_leitura(
    if (absoluto) paste0(leitura, ". Quanto maior, maior a magnitude (sem dire\u00E7\u00E3o).")
    else if (length(variaveis) == 1) direcao_medida(variaveis),
    if (!absoluto && all(variaveis == "da_pareado")) {
      "A m\u00E9dia com sinal da medida pareada n\u00E3o \u00E9 zero por constru\u00E7\u00E3o."
    } else if (!absoluto) {
      paste("A m\u00E9dia com sinal \u00E9 zero por constru\u00E7\u00E3o em cada grupo de",
            "estima\u00E7\u00E3o (em geral, setor-ano).")
    },
    sem_limite)
}

nota_descontinuidade <- function(x) {
  pr <- x$parametros; t <- x$teste
  critico <- paste0("Valores cr\u00EDticos de z (teste unicaudal): ", num_br(stats::qnorm(0.95)), " a 5% e ",
                    num_br(stats::qnorm(0.99)), " a 1%; negativos antes do corte.")
  ressalva <- "O salto \u00E9 compat\u00EDvel com gerenciamento, mas n\u00E3o o prova."
  if (!is.null(pr$por)) return(nota_leitura(critico, ressalva))
  p <- dplyr::coalesce(t$p_valor, 1)      # abaixo, acima
  nivel <- function(q) if (q < 0.01) "1%" else "5%"
  zero <- isTRUE(all.equal(pr$corte, 0))
  nomes <- if (zero && pr$variavel == "roa") c("pequenos preju\u00EDzos", "pequenos lucros") else
    if (zero && pr$variavel == "dlucro_esc") c("pequenas quedas do lucro", "pequenos aumentos do lucro") else
      c("observa\u00E7\u00F5es logo abaixo do corte", "observa\u00E7\u00F5es logo acima do corte")
  conclusao <- if (all(p < 0.05)) {
    paste0("Resultado: menos ", nomes[1], " e mais ", nomes[2], " do que o esperado (a ",
           nivel(max(p)), " dos dois lados).")
  } else if (p[2] < 0.05) {
    paste0("Resultado: ind\u00EDcio parcial, com mais ", nomes[2], " do que o esperado (", nivel(p[2]),
           "), mas sem falta significativa de ", nomes[1], ".")
  } else if (p[1] < 0.05) {
    paste0("Resultado: ind\u00EDcio parcial, com menos ", nomes[1], " do que o esperado (", nivel(p[1]),
           "), mas sem excesso significativo de ", nomes[2], ".")
  } else {
    "Resultado: sem salto significativo a 5% em torno do corte."
  }
  nota_leitura(conclusao, critico, if (any(p < 0.05)) ressalva)
}

escala_anos <- function(anos) {
  a <- sort(unique(anos))
  passo <- ceiling(length(a) / 12)
  ggplot2::scale_x_continuous(breaks = a[seq(1, length(a), by = passo)])
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_descontinuidade <- function(x, interpretar = TRUE, ...) {
  exigir_ggplot2()
  pr <- x$parametros
  meio <- pr$largura / 2
  # Tolerância relativa: `inicio` e `fim` são somas de números decimais.
  tol <- pr$largura * 1e-6
  d <- x$intervalos %>%
    mutate(centro = .data$inicio + meio,
           papel = dplyr::case_when(abs(.data$fim - pr$corte) < tol ~ "abaixo",
                                    abs(.data$inicio - pr$corte) < tol ~ "acima",
                                    TRUE ~ "demais"))
  t <- x$teste
  z <- function(k, pos) num_br(t$z[t$grupo == k & t$posicao == pos])
  rot <- vapply(unique(t$grupo), function(k) {
    paste0("z abaixo do corte: ", z(k, "abaixo"), "; acima: ", z(k, "acima"))
  }, character(1))
  g <- ggplot2::ggplot(d, ggplot2::aes(x = .data$centro, y = .data$n_obs)) +
    ggplot2::geom_col(ggplot2::aes(fill = .data$papel), width = pr$largura * 0.92) +
    ggplot2::geom_vline(xintercept = pr$corte, colour = "#333335", linetype = "22", linewidth = 0.4) +
    ggplot2::geom_point(data = d[d$papel != "demais", ],
                        ggplot2::aes(y = .data$esperado, shape = "Frequ\u00EAncia esperada"),
                        size = 2.6, stroke = 0.9, colour = "#1F1F21", fill = "white") +
    ggplot2::scale_fill_manual(values = c(abaixo = cinza_grafico, acima = "#F58634", demais = "#CFCFD2"),
                               breaks = c("abaixo", "acima"),
                               labels = c("Logo abaixo do corte", "Logo acima do corte")) +
    ggplot2::scale_shape_manual(values = 21) +
    ggplot2::scale_x_continuous(labels = rotulo_num()) +
    ggplot2::scale_y_continuous(labels = rotulo_num(0), expand = ggplot2::expansion(mult = c(0, 0.06))) +
    ggplot2::labs(x = rotular(pr$variavel), y = "Firmas-ano", title = "Descontinuidade na distribui\u00E7\u00E3o",
                  subtitle = if (is.null(pr$por)) rot[[1]],
                  caption = if (interpretar) nota_descontinuidade(x)) +
    ggplot2::guides(fill = ggplot2::guide_legend(order = 1), shape = ggplot2::guide_legend(order = 2)) +
    tema_grafico()
  if (!is.null(pr$por)) {
    g <- g + ggplot2::facet_wrap(ggplot2::vars(.data$grupo), scales = "free_y",
                                 labeller = ggplot2::as_labeller(function(k) paste0(k, "\n", rot[k])))
  }
  g
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_resultado <- function(x, variaveis = NULL, por = NULL, firma = NULL, absoluto = TRUE,
                                   interpretar = TRUE, ...) {
  exigir_ggplot2()
  if (!is.null(por) && !is.null(firma)) stop("gr_grafico(): use `por` ou `firma`, e n\u00E3o os dois.", call. = FALSE)
  if (!is.null(por) && (!is.character(por) || length(por) != 1)) {
    stop("gr_grafico(): informe uma s\u00F3 coluna em `por`.", call. = FALSE)
  }
  if ("aq_dd" %in% variaveis) {
    if (length(unique(variaveis)) > 1) {
      stop("gr_grafico(): `aq_dd` tem um valor por firma e n\u00E3o se combina com outras medidas.",
           call. = FALSE)
    }
    return(grafico_qualidade(x, por, firma, interpretar))
  }
  d <- dados_para_analise(x, c(variaveis, por), "gr_grafico()")
  if (is.null(variaveis)) {
    variaveis <- utils::head(intersect(c("da_kothari", "da_jones", "dllp"), medidas_presentes(d, x)), 1)
    if (length(variaveis) == 0) stop("gr_grafico(): nenhuma medida estimada.", call. = FALSE)
  }
  variaveis <- unique(variaveis)
  exigir_numericas(d, variaveis, "gr_grafico()")
  if (length(variaveis) > 6) stop("gr_grafico(): use at\u00E9 seis medidas.", call. = FALSE)
  if ((!is.null(por) || !is.null(firma)) && length(variaveis) > 1) {
    stop("gr_grafico(): com `por` ou `firma`, informe uma s\u00F3 medida.", call. = FALSE)
  }
  if (!is.null(firma)) return(grafico_firma(d, variaveis, firma, interpretar))

  resumo <- if (absoluto) function(v) mean(abs(v)) else mean
  longo <- dplyr::bind_rows(purrr::map(variaveis, function(v) tibble::tibble(
    ano = d$ano, valor = d[[v]],
    serie = if (is.null(por)) rotular(v) else as.character(d[[por]])))) %>%
    filter(is.finite(.data$valor), !is.na(.data$serie))
  if (nrow(longo) == 0) stop("gr_grafico(): nenhuma observa\u00E7\u00E3o com a medida.", call. = FALSE)
  ordem <- if (is.null(por)) rotular(variaveis) else if (is.factor(d[[por]])) levels(d[[por]]) else
    sort(unique(longo$serie))
  eixo_y <- if (absoluto) "M\u00E9dia do valor absoluto" else "M\u00E9dia com sinal"
  titulo <- if (length(variaveis) == 1) titulo_medida(variaveis) else "Medidas de gerenciamento de resultados"

  if (!is.null(por) && (por == "ano" || length(unique(longo$serie)) > 6)) {
    if (por != "ano") {
      nota <- if (interpretar) nota_media(variaveis, resumo(longo$valor), absoluto)
      return(grafico_ordenado(longo, resumo, eixo_y, titulo, nota))
    }
    longo$serie <- titulo; ordem <- titulo
  }
  m <- longo %>%
    group_by(.data$serie, .data$ano) %>%
    summarise(valor = resumo(.data$valor), .groups = "drop") %>%
    mutate(serie = factor(.data$serie, levels = intersect(ordem, .data$serie)))
  uma_serie <- nlevels(m$serie) == 1
  geral <- resumo(longo$valor)
  g <- ggplot2::ggplot(m, ggplot2::aes(x = .data$ano, y = .data$valor, colour = .data$serie,
                                       shape = .data$serie, fill = .data$serie)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 2.4) +
    ggplot2::scale_colour_manual(values = cores_grafico, aesthetics = c("colour", "fill")) +
    ggplot2::scale_shape_manual(values = formas_grafico) +
    escala_anos(m$ano) +
    ggplot2::scale_y_continuous(labels = rotulo_num()) +
    ggplot2::labs(x = NULL, y = eixo_y, title = titulo,
                  subtitle = if (interpretar && uma_serie && absoluto) {
                    paste0("Linha tracejada: m\u00E9dia do per\u00EDodo (", num_br(geral, 3), ")")
                  },
                  caption = if (interpretar) nota_media(variaveis, geral, absoluto)) +
    tema_grafico()
  if (uma_serie) g <- g + ggplot2::theme(legend.position = "none")
  # Mais de três séries: legenda em três colunas, para caber na largura.
  if (nlevels(m$serie) > 3) {
    k <- ggplot2::guide_legend(ncol = 3)
    g <- g + ggplot2::guides(colour = k, fill = k, shape = k)
  }
  if (interpretar && uma_serie && absoluto) {
    g <- g + ggplot2::geom_hline(yintercept = geral, colour = "#8A8A8D", linetype = "22", linewidth = 0.4)
  }
  if (absoluto) g + ggplot2::expand_limits(y = 0) else
    g + ggplot2::geom_hline(yintercept = 0, colour = "#8A8A8D", linewidth = 0.3)
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_dllp <- function(x, por = NULL, firma = NULL, absoluto = TRUE, interpretar = TRUE, ...) {
  if (!is.null(firma)) x$dados$setor <- "Institui\u00E7\u00F5es financeiras"
  gr_grafico.gr_resultado(x, "dllp", por = por, firma = firma, absoluto = absoluto,
                         interpretar = interpretar)
}

# Muitos grupos: pontos em ordem decrescente, com a média geral como linha.
grafico_ordenado <- function(longo, resumo, eixo, titulo, nota = NULL) {
  m <- longo %>%
    group_by(.data$serie) %>%
    summarise(valor = resumo(.data$valor), n = dplyr::n(), .groups = "drop") %>%
    arrange(.data$valor) %>%
    mutate(serie = factor(paste0(.data$serie, " (", num_br(.data$n, 0), ")"),
                          levels = paste0(.data$serie, " (", num_br(.data$n, 0), ")")))
  anos <- paste(range(longo$ano), collapse = "-")
  geral <- resumo(longo$valor)
  ggplot2::ggplot(m, ggplot2::aes(x = .data$valor, y = .data$serie)) +
    ggplot2::geom_vline(xintercept = geral, colour = "#8A8A8D", linetype = "22", linewidth = 0.4) +
    ggplot2::geom_point(size = 2.6, colour = "#E06A12") +
    ggplot2::scale_x_continuous(labels = rotulo_num()) +
    ggplot2::labs(x = eixo, y = NULL, title = titulo,
                  subtitle = paste0("M\u00E9dia de ", anos, "; firmas-ano entre par\u00EAnteses; ",
                                    "linha tracejada: m\u00E9dia geral (", num_br(geral, 3), ")"),
                  caption = nota) +
    tema_grafico() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_line(colour = "#F0F0F1", linewidth = 0.3))
}

grafico_firma <- function(d, variavel, firma, interpretar = TRUE) {
  if (length(firma) != 1) stop("gr_grafico(): informe uma s\u00F3 firma.", call. = FALSE)
  exigir_colunas(d, "setor", "gr_grafico()")
  da_firma <- !is.na(d$firma) & as.character(d$firma) == as.character(firma)
  if (!any(da_firma)) stop("gr_grafico(): firma ", firma, " n\u00E3o encontrada.", call. = FALSE)
  f <- tibble::tibble(ano = d$ano, setor = d$setor, valor = d[[variavel]])[da_firma, ]
  f <- f[is.finite(f$valor), ]
  if (nrow(f) == 0) {
    stop("gr_grafico(): a firma ", firma, " n\u00E3o tem ", rotular(variavel), " estimado.", call. = FALSE)
  }
  # Setor de cada ano da firma: ele pode mudar em painéis de outras fontes.
  s <- tibble::tibble(ano = d$ano, setor = d$setor, valor = d[[variavel]]) %>%
    filter(is.finite(.data$valor)) %>%
    dplyr::semi_join(f, by = c("ano", "setor")) %>%
    group_by(.data$ano) %>%
    summarise(q1 = stats::quantile(.data$valor, 0.25, names = FALSE),
              q3 = stats::quantile(.data$valor, 0.75, names = FALSE), .groups = "drop")
  # Um ano sem estimativa interrompe a linha.
  blocos <- function(t) {
    t <- t[order(t$ano), ]
    t$bloco <- cumsum(c(TRUE, diff(t$ano) != 1))
    t
  }
  f <- blocos(f)
  nome <- nome_firma(d, firma)
  setores <- unique(f$setor)
  faixa <- "Entre os quartis do setor"
  k <- match(f$ano, s$ano)
  fora <- sum(f$valor < s$q1[k] | f$valor > s$q3[k])
  nota <- if (interpretar) nota_leitura(
    direcao_medida(variavel),
    paste0("A barra re\u00FAne a metade central do setor em cada ano. A firma ficou fora dela em ", fora,
           " de ", nrow(f), if (nrow(f) == 1) " ano." else " anos."),
    "Metade do setor fica sempre fora da barra: \u00E9 uma posi\u00E7\u00E3o relativa, e n\u00E3o prova de gerenciamento.")
  ggplot2::ggplot(f, ggplot2::aes(x = .data$ano)) +
    ggplot2::geom_linerange(data = s, ggplot2::aes(ymin = .data$q1, ymax = .data$q3, colour = faixa),
                            linewidth = 5) +
    ggplot2::geom_hline(yintercept = 0, colour = "#8A8A8D", linewidth = 0.3) +
    ggplot2::geom_line(ggplot2::aes(y = .data$valor, group = .data$bloco, colour = "Firma"), linewidth = 0.8) +
    ggplot2::geom_point(ggplot2::aes(y = .data$valor, colour = "Firma"), size = 2.4) +
    ggplot2::scale_colour_manual(values = stats::setNames(c("#E06A12", "#D3D3D6"), c("Firma", faixa))) +
    escala_anos(f$ano) +
    ggplot2::scale_y_continuous(labels = rotulo_num()) +
    ggplot2::labs(x = NULL, y = titulo_medida(variavel), title = nome,
                  subtitle = if (length(setores) == 1) setores, caption = nota) +
    tema_grafico()
}

# Qualidade dos accruals: um valor por firma, sem dimensão de ano.
grafico_qualidade <- function(x, por, firma, interpretar) {
  aq <- x$aq
  if (is.null(aq) || nrow(aq) == 0) {
    stop("gr_grafico(): nenhuma firma com qualidade dos accruals calculada.", call. = FALSE)
  }
  mediana <- stats::median(aq$aq_dd)
  titulo <- rotular("aq_dd")
  eixo <- "Desvio-padr\u00E3o dos res\u00EDduos (maior = pior qualidade)"
  leitura <- paste0("Leitura: ", num_br(mediana, 3), " indica um erro t\u00EDpico de ",
                    num_br(100 * mediana, 1), "% do ativo m\u00E9dio. Valores maiores, pior qualidade.")
  limite <- paste0("N\u00E3o h\u00E1 valor que separe boa e m\u00E1 qualidade: a leitura \u00E9 por ",
                   "compara\u00E7\u00E3o.")

  if (!is.null(por)) {
    d <- dados_para_analise(x, por, "gr_grafico()")
    # Um valor por firma: vale o grupo do último ano em que ele é conhecido.
    g <- tibble::tibble(firma = d$firma, ano = d$ano, serie = as.character(d[[por]])) %>%
      filter(!is.na(.data$serie)) %>%
      arrange(.data$firma, dplyr::desc(.data$ano)) %>%
      dplyr::distinct(.data$firma, .keep_all = TRUE)
    m <- inner_join(aq, g, by = "firma") %>%
      group_by(.data$serie) %>%
      summarise(q1 = stats::quantile(.data$aq_dd, 0.25, names = FALSE),
                valor = stats::median(.data$aq_dd),
                q3 = stats::quantile(.data$aq_dd, 0.75, names = FALSE), n = dplyr::n(), .groups = "drop") %>%
      arrange(.data$valor) %>%
      mutate(rotulo = paste0(.data$serie, " (", num_br(.data$n, 0), ")"),
             rotulo = factor(.data$rotulo, levels = .data$rotulo))
    if (nrow(m) == 0) stop("gr_grafico(): nenhuma firma com grupo em `por`.", call. = FALSE)
    return(
      ggplot2::ggplot(m, ggplot2::aes(y = .data$rotulo)) +
        ggplot2::geom_vline(xintercept = mediana, colour = "#8A8A8D", linetype = "22", linewidth = 0.4) +
        ggplot2::geom_linerange(ggplot2::aes(xmin = .data$q1, xmax = .data$q3), colour = "#CFCFD2",
                                linewidth = 2) +
        ggplot2::geom_point(ggplot2::aes(x = .data$valor), size = 2.6, colour = "#E06A12") +
        ggplot2::scale_x_continuous(labels = rotulo_num()) +
        ggplot2::labs(x = eixo, y = NULL, title = titulo,
                      subtitle = paste0("Ponto: mediana; barra: quartis; firmas entre par\u00EAnteses; ",
                                        "tracejada: mediana geral (", num_br(mediana, 3), ")"),
                      caption = if (interpretar) nota_leitura(
                        leitura, limite, "Grupos com poucas firmas t\u00EAm medianas pouco precisas.")) +
        tema_grafico() +
        ggplot2::theme(panel.grid.major.y = ggplot2::element_line(colour = "#F0F0F1", linewidth = 0.3)))
  }

  linhas <- tibble::tibble(valor = mediana, tipo = "Mediana")
  nota_firma <- NULL
  if (!is.null(firma)) {
    if (length(firma) != 1) stop("gr_grafico(): informe uma s\u00F3 firma.", call. = FALSE)
    i <- which(as.character(aq$firma) == as.character(firma))
    if (length(i) == 0) {
      stop("gr_grafico(): firma ", firma, " sem qualidade dos accruals (n\u00E3o encontrada ou com poucos anos).",
           call. = FALSE)
    }
    nome <- nome_firma(x$dados, firma)
    linhas <- dplyr::bind_rows(linhas, tibble::tibble(valor = aq$aq_dd[i], tipo = nome))
    nota_firma <- paste0(nome, ": ", num_br(aq$aq_dd[i], 3), ", com ", aq$n_obs[i], " anos. ",
                         num_br(100 * mean(aq$aq_dd[-i] < aq$aq_dd[i]), 0),
                         "% das demais firmas t\u00EAm qualidade melhor.")
  }
  linhas$tipo <- factor(linhas$tipo, levels = linhas$tipo)
  largura <- max(aq$aq_dd) / 30
  ggplot2::ggplot(aq, ggplot2::aes(x = .data$aq_dd)) +
    ggplot2::geom_histogram(binwidth = if (largura > 0) largura else 0.01, boundary = 0, fill = "#CFCFD2",
                            colour = "white", linewidth = 0.4) +
    ggplot2::geom_vline(data = linhas, ggplot2::aes(xintercept = .data$valor, colour = .data$tipo,
                                                    linetype = .data$tipo), linewidth = 0.8,
                        key_glyph = "path") +
    ggplot2::scale_colour_manual(values = c(cinza_grafico, "#E06A12")) +
    ggplot2::scale_linetype_manual(values = c("22", "solid")) +
    ggplot2::scale_x_continuous(labels = rotulo_num()) +
    ggplot2::scale_y_continuous(labels = rotulo_num(0), expand = ggplot2::expansion(mult = c(0, 0.06))) +
    ggplot2::labs(x = eixo, y = "Firmas", title = titulo,
                  subtitle = paste0(num_br(nrow(aq), 0), " firmas; mediana de ", num_br(mediana, 3)),
                  caption = if (interpretar) nota_leitura(nota_firma, leitura, limite)) +
    tema_grafico()
}

nome_firma <- function(d, firma) {
  i <- !is.na(d$firma) & as.character(d$firma) == as.character(firma)
  nome <- if ("nome" %in% names(d)) utils::tail(stats::na.omit(d$nome[i]), 1) else character()
  if (length(nome) == 0) paste("Firma", firma) else as.character(nome)
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_testes <- function(x, tipo = c("poder", "especificacao"), interpretar = TRUE, ...) {
  exigir_ggplot2()
  tipo <- match.arg(tipo)
  if (tipo == "poder") grafico_poder(x, interpretar) else grafico_especificacao(x, interpretar)
}

pct_br <- function(v, d = 0) paste0(num_br(100 * v, d), "%")
# Porcentagem com as casas necessárias (1%, 2,5%)
pct_curto <- function(v) paste0(format(100 * v, decimal.mark = ",", digits = 3, trim = TRUE), "%")

# Taxas de rejeição compatíveis com um modelo bem especificado (95% dos casos)
faixa_especificacao <- function(pr) stats::qbinom(c(0.025, 0.975), pr$n_rep, pr$alfa) / pr$n_rep

subtitulo_testes <- function(pr) {
  paste0(num_br(pr$n_rep, 0), " amostras de ", num_br(pr$n_amostra, 0), " firmas-ano; teste t unicaudal a ",
         pct_curto(pr$alfa))
}

grafico_poder <- function(x, interpretar) {
  pr <- x$parametros
  d <- x$poder[is.finite(x$poder$deteccao), ]
  if (nrow(d) == 0) {
    stop("gr_grafico(): resultado sem teste de poder; use tipo = \"especificacao\" ou informe `niveis` ",
         "em gr_testar_modelos().", call. = FALSE)
  }
  # Cor e forma fixas por modelo, quaisquer que sejam os escolhidos
  todos <- unname(rotulos_testes)
  d$modelo <- factor(d$modelo, levels = intersect(todos, d$modelo))
  k <- match(levels(d$modelo), todos)
  niveis <- sort(unique(d$nivel))
  legenda <- ggplot2::guide_legend(ncol = 3)
  ggplot2::ggplot(d, ggplot2::aes(x = .data$nivel, y = .data$deteccao, colour = .data$modelo,
                                  shape = .data$modelo, fill = .data$modelo)) +
    ggplot2::geom_hline(yintercept = if (interpretar) c(0.8, pr$alfa) else numeric(), colour = "#8A8A8D",
                        linetype = "22", linewidth = 0.4) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 2.4) +
    ggplot2::scale_colour_manual(values = cores_grafico[k], aesthetics = c("colour", "fill")) +
    ggplot2::scale_shape_manual(values = formas_grafico[k]) +
    ggplot2::scale_x_continuous(breaks = niveis, labels = vapply(niveis, pct_curto, character(1))) +
    ggplot2::scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.2), labels = function(v) pct_br(v)) +
    ggplot2::guides(colour = legenda, shape = legenda, fill = legenda) +
    ggplot2::labs(x = "Manipula\u00E7\u00E3o induzida (% do ativo de t-1)", y = "Amostras em que \u00E9 detectada",
                  title = "Poder dos modelos", subtitle = subtitulo_testes(pr),
                  caption = if (interpretar) nota_poder(x, d)) +
    tema_grafico()
}

nota_poder <- function(x, d) {
  pr <- x$parametros
  # Menor manipulação detectada em 80% das amostras. Só se resume quando os
  # níveis têm o mesmo sinal.
  resumo <- if (all(d$nivel > 0) || all(d$nivel < 0)) {
    d80 <- d[d$deteccao >= 0.8, ]
    if (nrow(d80) == 0) {
      "Nenhum modelo alcan\u00E7a 80% de detec\u00E7\u00E3o nos n\u00EDveis testados."
    } else {
      m <- min(abs(d80$nivel))
      quais <- unique(as.character(d80$modelo[abs(d80$nivel) == m]))
      n_mod <- nlevels(d$modelo)
      paste0("Menor manipula\u00E7\u00E3o testada com 80% de detec\u00E7\u00E3o: ", pct_curto(m), " do ativo (",
             if (n_mod > 1 && length(quais) == n_mod) "todos os modelos" else paste(quais, collapse = ", "),
             ").")
    }
  }
  e <- x$especificacao[x$especificacao$amostra == "Aleat\u00F3ria", ]
  taxa <- if (all(d$nivel < 0)) e$rejeicao_negativo else
    if (all(d$nivel > 0)) e$rejeicao_positivo else pmax(e$rejeicao_positivo, e$rejeicao_negativo)
  mal <- e$modelo[which(taxa > faixa_especificacao(pr)[2] + 1e-9)]
  nota_leitura(
    paste0("Tracejadas: refer\u00EAncia usual de 80% e taxa esperada sem manipula\u00E7\u00E3o (",
           pct_curto(pr$alfa), "). Curva mais alta, mais poder."),
    resumo,
    if (length(mal) > 0) {
      paste0("Aten\u00E7\u00E3o: rejeitam demais mesmo sem manipula\u00E7\u00E3o, o que infla o poder: ",
             paste(mal, collapse = ", "), ".")
    },
    "Compare s\u00F3 modelos bem especificados (tipo = \"especificacao\").")
}

grafico_especificacao <- function(x, interpretar) {
  pr <- x$parametros
  faixa <- faixa_especificacao(pr)
  e <- x$especificacao
  lados <- c("Acusa aumento do lucro (DA > 0)", "Acusa redu\u00E7\u00E3o do lucro (DA < 0)")
  classes <- c("Rejeita de menos", "Dentro do esperado", "Rejeita demais")
  d <- dplyr::bind_rows(
    tibble::tibble(amostra = e$amostra, modelo = e$modelo, lado = lados[1], taxa = e$rejeicao_positivo),
    tibble::tibble(amostra = e$amostra, modelo = e$modelo, lado = lados[2], taxa = e$rejeicao_negativo)) %>%
    filter(is.finite(.data$taxa)) %>%
    mutate(classe = factor(dplyr::case_when(.data$taxa < faixa[1] - 1e-9 ~ classes[1],
                                            .data$taxa > faixa[2] + 1e-9 ~ classes[3], TRUE ~ classes[2]),
                           levels = classes),
           amostra = factor(.data$amostra, levels = rev(unique(e$amostra))),
           modelo = factor(.data$modelo, levels = unique(e$modelo)),
           lado = factor(.data$lado, levels = lados))
  if (nrow(d) == 0) stop("gr_grafico(): nenhuma amostra no teste de especifica\u00E7\u00E3o.", call. = FALSE)
  # Total de células acima da faixa, por modelo
  demais <- vapply(levels(d$modelo), function(m) sum(d$classe[d$modelo == m] == classes[3]), integer(1))
  total <- vapply(levels(d$modelo), function(m) sum(d$modelo == m), integer(1))
  ggplot2::ggplot(d, ggplot2::aes(x = .data$modelo, y = .data$amostra, fill = .data$classe)) +
    ggplot2::geom_tile(colour = "white", linewidth = 1) +
    ggplot2::geom_text(ggplot2::aes(label = ifelse(
      .data$taxa > 0 & .data$taxa < 0.0995, pct_br(.data$taxa, 1), pct_br(.data$taxa))), size = 3, colour = "#1F1F21") +
    ggplot2::facet_wrap(ggplot2::vars(.data$lado)) +
    ggplot2::scale_fill_manual(values = stats::setNames(c("#A9CBF2", "#ECECEE", "#F9A869"), classes)) +
    ggplot2::scale_x_discrete(labels = function(v) sub(" ", "\n", v)) +
    ggplot2::labs(x = NULL, y = NULL, title = "Especifica\u00E7\u00E3o dos modelos",
                  subtitle = paste0("Rejei\u00E7\u00F5es sem manipula\u00E7\u00E3o; ", subtitulo_testes(pr)),
                  caption = if (interpretar) nota_leitura(
                    paste0("Esperado para um modelo bem especificado: de ", pct_br(faixa[1], 1), " a ",
                           pct_br(faixa[2], 1), " (em torno de ", pct_curto(pr$alfa), ")."),
                    paste0("Rejeita demais em: ", paste0(levels(d$modelo), ", ", demais, " de ", total,
                                                          collapse = "; "), "."),
                    paste("Acima da faixa, o modelo confunde a caracter\u00EDstica da amostra com",
                          "gerenciamento."))) +
    tema_grafico() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(), axis.text.x = ggplot2::element_text(size = 8),
                   strip.text = ggplot2::element_text(colour = cinza_grafico, hjust = 0))
}
