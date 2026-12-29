#' Gráficos das medidas de gerenciamento de resultados
#'
#' Faz, com o pacote ggplot2, o histograma do teste de descontinuidade, a
#' evolução das medidas por ano ou a sua comparação entre grupos e o perfil
#' de uma firma em relação ao seu setor.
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
#'   barra que vai do primeiro ao terceiro quartil do seu setor no ano.
#'
#' O padrão é o valor absoluto porque a média com sinal dos resíduos é zero
#' em cada grupo de estimação, por construção (veja [gr_descritiva()], que
#' também dá os números de cada gráfico).
#'
#' O resultado é um objeto do ggplot2: pode ser alterado com `+` e gravado
#' com `ggplot2::ggsave()`.
#'
#' @param x Resultado de [gr_descontinuidade()], [gr_estimar_todos()] ou
#'   [gr_dllp()].
#' @param variaveis Medidas do gráfico, até seis. O padrão é a primeira
#'   medida disponível entre Kothari, Jones e a PCLD discricionária. Com
#'   `por` ou `firma`, só uma.
#' @param por Coluna que define os grupos, como `"setor"`.
#' @param firma Código da firma (coluna `firma`).
#' @param absoluto Se `TRUE` (padrão), usa a média do valor absoluto; se
#'   `FALSE`, a média com sinal. Não se aplica a `firma`.
#' @param ... Não utilizado.
#' @return Objeto `ggplot`.
#' @export
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' res <- gr_estimar_todos(gr_dados_exemplo(n_firmas = 60))
#' gr_grafico(gr_descontinuidade(res))
#' gr_grafico(res, "da_kothari", por = "setor")
#' gr_grafico(res, "da_kothari", firma = 1)
gr_grafico <- function(x, ...) UseMethod("gr_grafico")

#' @export
gr_grafico.default <- function(x, ...) {
  stop("gr_grafico(): use o resultado de gr_descontinuidade(), gr_estimar_todos() ou gr_dllp().",
       call. = FALSE)
}

exigir_ggplot2 <- function() {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Os gr\u00E1ficos usam o pacote ggplot2: install.packages(\"ggplot2\").", call. = FALSE)
  }
}

# Seis cores que se distinguem também com daltonismo, sempre na mesma ordem.
# A forma dos pontos repete a informação.
cores_grafico <- c("#E06A12", "#2A78D6", "#1BAF7A", "#4A3AA7", "#D55181", "#C98500")
formas_grafico <- c(16, 17, 15, 18, 25, 4)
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
                   plot.title.position = "plot")
}

escala_anos <- function(anos) {
  a <- sort(unique(anos))
  passo <- ceiling(length(a) / 12)
  ggplot2::scale_x_continuous(breaks = a[seq(1, length(a), by = passo)])
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_descontinuidade <- function(x, ...) {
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
                  subtitle = if (is.null(pr$por)) rot[[1]]) +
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
gr_grafico.gr_resultado <- function(x, variaveis = NULL, por = NULL, firma = NULL, absoluto = TRUE, ...) {
  exigir_ggplot2()
  if (!is.null(por) && !is.null(firma)) stop("gr_grafico(): use `por` ou `firma`, e n\u00E3o os dois.", call. = FALSE)
  if (!is.null(por) && (!is.character(por) || length(por) != 1)) {
    stop("gr_grafico(): informe uma s\u00F3 coluna em `por`.", call. = FALSE)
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
  if (!is.null(firma)) return(grafico_firma(d, variaveis, firma))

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
    if (por != "ano") return(grafico_ordenado(longo, resumo, eixo_y, titulo))
    longo$serie <- titulo; ordem <- titulo
  }
  m <- longo %>%
    group_by(.data$serie, .data$ano) %>%
    summarise(valor = resumo(.data$valor), .groups = "drop") %>%
    mutate(serie = factor(.data$serie, levels = intersect(ordem, .data$serie)))
  g <- ggplot2::ggplot(m, ggplot2::aes(x = .data$ano, y = .data$valor, colour = .data$serie,
                                       shape = .data$serie, fill = .data$serie)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 2.4) +
    ggplot2::scale_colour_manual(values = cores_grafico, aesthetics = c("colour", "fill")) +
    ggplot2::scale_shape_manual(values = formas_grafico) +
    escala_anos(m$ano) +
    ggplot2::scale_y_continuous(labels = rotulo_num()) +
    ggplot2::labs(x = NULL, y = eixo_y, title = titulo) +
    tema_grafico()
  if (nlevels(m$serie) == 1) g <- g + ggplot2::theme(legend.position = "none")
  if (absoluto) g + ggplot2::expand_limits(y = 0) else
    g + ggplot2::geom_hline(yintercept = 0, colour = "#8A8A8D", linewidth = 0.3)
}

#' @rdname gr_grafico
#' @export
gr_grafico.gr_dllp <- function(x, por = NULL, firma = NULL, absoluto = TRUE, ...) {
  if (!is.null(firma)) x$dados$setor <- "Institui\u00E7\u00F5es financeiras"
  gr_grafico.gr_resultado(x, "dllp", por = por, firma = firma, absoluto = absoluto)
}

# Muitos grupos: pontos em ordem decrescente, com a média geral como linha.
grafico_ordenado <- function(longo, resumo, eixo, titulo) {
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
                                    "linha tracejada: m\u00E9dia geral")) +
    tema_grafico() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_line(colour = "#F0F0F1", linewidth = 0.3))
}

grafico_firma <- function(d, variavel, firma) {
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
  nome <- if ("nome" %in% names(d)) utils::tail(stats::na.omit(d$nome[da_firma]), 1) else character()
  if (length(nome) == 0) nome <- paste("Firma", firma)
  setores <- unique(f$setor)
  faixa <- "Entre os quartis do setor"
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
                  subtitle = if (length(setores) == 1) setores) +
    tema_grafico()
}
