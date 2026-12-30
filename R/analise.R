# Aceita o resultado de gr_estimar_todos(), um painel preparado ou o painel
# original e devolve a tabela com as colunas pedidas.
dados_para_analise <- function(x, colunas, contexto) {
  if (inherits(x, "gr_layout_resultado")) {
    stop(contexto, ": use a parte de empresas ou de bancos do resultado (x$empresas ou x$bancos).",
         call. = FALSE)
  }
  if (inherits(x, "gr_resultado")) {
    extras <- setdiff(names(x$dados), setdiff(names(x$da), c("firma", "ano")))
    d <- left_join(x$da, x$dados[, extras], by = c("firma", "ano"))
  } else if (inherits(x, "gr_dllp")) {
    d <- x$dados
  } else if (is.data.frame(x)) {
    d <- tibble::as_tibble(dplyr::ungroup(x))
    faltam <- setdiff(colunas, names(d))
    if (length(faltam) > 0 && all(faltam %in% c("roa", "dlucro_esc")) &&
        !isTRUE(attr(x, "gr_preparado")) &&
        all(colunas_obrigatorias_empresas %in% names(d))) {
      d <- gr_preparar(d)
    }
  } else {
    stop(contexto, ": use o resultado de gr_estimar_todos() ou gr_dllp(), ou um painel firma-ano.",
         call. = FALSE)
  }
  exigir_colunas(d, colunas, contexto)
  d
}

rotulos_medidas <- c(
  da_jones = "Jones", da_jones_mod = "Jones Modificado",
  da_pareado = "Jones Modificado pareado por ROA", da_kothari = "Kothari et al.",
  da_ks_iv = "Kang-Sivaramakrishnan", da_kasznik = "Kasznik", da_pae = "Pae",
  da_ball_shivakumar = "Ball-Shivakumar", da_dhks = "Dechow et al. (2012)",
  da_mcnichols = "McNichols", da_paulo = "Paulo",
  residuo_dd = "Dechow-Dichev", ab_prod = "Produ\u00E7\u00E3o anormal",
  ab_desp = "Despesas anormais", ab_cfo = "CFO anormal", rem = "REM (atividades reais)",
  rem_cfo_desp = "REM (caixa e despesas)", rem_padronizado = "REM padronizado",
  aq_dd = "Qualidade dos accruals (Dechow-Dichev)", dllp = "PCLD discricion\u00E1ria", roa = "Lucro l\u00EDquido / Ativo(t-1)",
  dlucro_esc = "\u0394Lucro l\u00EDquido / Ativo(t-1)"
)
# Accruals discricionários (todos em proporção do ativo, com sinal).
medidas_da <- c("da_jones", "da_jones_mod", "da_pareado", "da_kothari", "da_ks_iv", "da_kasznik",
                "da_pae", "da_ball_shivakumar", "da_dhks", "da_mcnichols", "da_paulo")
# Título de um gráfico com uma só medida
titulo_medida <- function(v) {
  if (v %in% medidas_da) {
    return(paste("Accruals discricion\u00E1rios:", rotular(v)))
  }
  if (v == "residuo_dd") return("Erro de estima\u00E7\u00E3o dos accruals: Dechow-Dichev")
  rotular(v)
}
rotular <- function(v) unname(ifelse(v %in% names(rotulos_medidas), rotulos_medidas[v], v))

# Medidas estimadas presentes na tabela (as sem nenhum valor ficam de fora).
medidas_presentes <- function(d, x) {
  v <- setdiff(names(rotulos_medidas), if (inherits(x, "gr_resultado") || inherits(x, "gr_dllp"))
    c("roa", "dlucro_esc"))
  v <- intersect(v, names(d))
  v[vapply(v, function(k) any(is.finite(d[[k]])), logical(1))]
}

exigir_numericas <- function(d, variaveis, contexto) {
  ruins <- variaveis[!vapply(variaveis, function(v) is.numeric(d[[v]]), logical(1))]
  if (length(ruins) > 0) {
    stop(contexto, ": colunas n\u00E3o num\u00E9ricas: ", paste(ruins, collapse = ", "), ".", call. = FALSE)
  }
  invisible(TRUE)
}

#' Descontinuidade na distribuição dos lucros
#'
#' Verifica se há menos firmas-ano com pequenos prejuízos (ou pequenas
#' quedas do lucro) e mais com pequenos lucros do que se esperaria de uma
#' distribuição suave, com o teste de Burgstahler e Dichev (1997).
#'
#' @details
#' A variável é dividida em intervalos de mesma largura, com um limite em
#' `corte`. Sob a hipótese de distribuição suave, a frequência esperada de
#' cada intervalo é a média das frequências dos dois vizinhos. A diferença
#' padronizada é
#' \deqn{z_i = \frac{n_i - (n_{i-1} + n_{i+1})/2}{\sqrt{N p_i (1 - p_i) + \frac{1}{4} N (p_{i-1} + p_{i+1})(1 - p_{i-1} - p_{i+1})}}}
#' em que \eqn{N} é o total de firmas-ano, inclusive as que estão fora de
#' `limites`, e \eqn{p_i = n_i/N}. O gerenciamento para evitar prejuízos
#' prevê diferença negativa no intervalo logo abaixo do corte e positiva no
#' logo acima; os p-valores são unicaudais nesses sentidos. Valores iguais ao
#' corte ficam no intervalo de cima.
#'
#' Cuidados na leitura:
#' * os dois testes não são independentes, pois o intervalo de um entra na
#'   frequência esperada do outro;
#' * o teste supõe observações independentes, e a mesma firma aparece em
#'   vários anos;
#' * a fórmula original da variância ignora a covariância entre os
#'   intervalos vizinhos, o que a subestima um pouco;
#' * o resultado depende da largura dos intervalos (veja `sensibilidade`), e
#'   a frequência esperada é menos confiável perto do pico da distribuição;
#' * a descontinuidade é compatível com gerenciamento, mas não o prova: a
#'   escolha do deflator e a seleção da amostra também podem produzi-la
#'   (Durtschi e Easton, 2005).
#'
#' @param x Resultado de [gr_estimar_todos()], painel de [gr_preparar()] ou
#'   painel firma-ano original (que é preparado com as opções padrão).
#' @param variavel Coluna analisada: `"roa"` (padrão; lucro líquido sobre o
#'   ativo de t-1, para prejuízos), `"dlucro_esc"` (variação do lucro sobre o
#'   ativo de t-1, para quedas do lucro) ou outra coluna numérica.
#' @param largura Largura dos intervalos (padrão 0,01). Com `NULL`, usa a
#'   regra de Degeorge, Patel e Zeckhauser (1999): duas vezes o intervalo
#'   interquartil dividido pela raiz cúbica de N.
#' @param corte Ponto em que se testa a descontinuidade.
#' @param limites Faixa mostrada na tabela de intervalos e no gráfico. Não
#'   altera o teste.
#' @param por Coluna que define grupos (por exemplo, `"setor"`), com um teste
#'   para cada um. Grupos com menos de `n_min` observações são omitidos.
#' @param n_min Número mínimo de observações por grupo.
#' @return Objeto da classe `gr_descontinuidade`, uma lista com:
#'   * `teste`: diferença padronizada e p-valor dos intervalos logo abaixo e
#'     logo acima do corte;
#'   * `intervalos`: frequência observada e esperada de cada intervalo;
#'   * `sensibilidade`: o teste com metade, uma vez e meia e o dobro da
#'     largura;
#'   * `parametros`.
#'
#'   O histograma é feito com [gr_grafico()].
#' @references
#' Burgstahler, D., & Dichev, I. (1997). Earnings management to avoid
#' earnings decreases and losses. *Journal of Accounting and Economics*,
#' 24(1), 99-126.
#'
#' Degeorge, F., Patel, J., & Zeckhauser, R. (1999). Earnings management to
#' exceed thresholds. *The Journal of Business*, 72(1), 1-33.
#'
#' Durtschi, C., & Easton, P. (2005). Earnings management? The shapes of the
#' frequency distributions of earnings metrics are not evidence ipso facto.
#' *Journal of Accounting Research*, 43(4), 557-592.
#' @seealso [gr_grafico()] para o histograma; [gr_exportar_resultados()] para
#'   gravar as tabelas em Excel.
#' @export
#' @examples
#' prep <- gr_preparar(gr_dados_exemplo())
#' d <- gr_descontinuidade(prep)
#' d
#' d$intervalos
gr_descontinuidade <- function(x, variavel = "roa", largura = 0.01, corte = 0,
                               limites = c(-0.10, 0.10), por = NULL, n_min = 100) {
  um_numero <- function(v) is.numeric(v) && length(v) == 1 && is.finite(v)
  if (!is.character(variavel) || length(variavel) != 1) {
    stop("gr_descontinuidade(): informe uma s\u00F3 coluna em `variavel`.", call. = FALSE)
  }
  if (!is.null(por) && (!is.character(por) || length(por) != 1)) {
    stop("gr_descontinuidade(): informe uma s\u00F3 coluna em `por`.", call. = FALSE)
  }
  if (!is.null(largura) && (!um_numero(largura) || largura <= 0)) {
    stop("gr_descontinuidade(): `largura` deve ser um n\u00FAmero positivo.", call. = FALSE)
  }
  if (!um_numero(corte)) stop("gr_descontinuidade(): `corte` deve ser um n\u00FAmero.", call. = FALSE)
  if (!is.numeric(limites) || length(limites) != 2 || anyNA(limites) ||
      limites[1] >= corte || limites[2] <= corte) {
    stop("gr_descontinuidade(): `limites` deve ter um valor abaixo e outro acima do corte.",
         call. = FALSE)
  }
  d <- dados_para_analise(x, c(variavel, por), "gr_descontinuidade()")
  exigir_numericas(d, variavel, "gr_descontinuidade()")
  v <- d[[variavel]]
  g <- if (is.null(por)) rep("Todas", nrow(d)) else as.character(d[[por]])
  ok <- is.finite(v) & !is.na(g)
  v <- v[ok]; g <- g[ok]
  contagem <- table(g)
  manter <- names(contagem)[contagem >= n_min]
  if (length(manter) == 0) {
    stop("gr_descontinuidade(): menos de ", n_min, " observa\u00E7\u00F5es v\u00E1lidas",
         if (!is.null(por)) " em todos os grupos", ".", call. = FALSE)
  }
  if (length(manter) < length(contagem)) {
    message(length(contagem) - length(manter), " grupo(s) com menos de ", n_min,
            " observa\u00E7\u00F5es omitido(s).")
  }
  # A mesma largura vale para todos os grupos, para que sejam comparáveis.
  if (is.null(largura)) {
    largura <- 2 * stats::IQR(v) / length(v)^(1 / 3)
    if (largura <= 0) stop("gr_descontinuidade(): informe `largura`.", call. = FALSE)
  }

  por_grupo_ <- function(fun) dplyr::bind_rows(purrr::map(manter, function(k) {
    tibble::add_column(fun(v[g == k]), grupo = k, .before = 1)
  }))
  intervalos <- por_grupo_(function(z) contar_intervalos(z, largura, corte, limites))
  teste <- por_grupo_(function(z) testar_corte(z, largura, corte))
  sensibilidade <- por_grupo_(function(z) dplyr::bind_rows(purrr::map(
    largura * c(0.5, 1, 1.5, 2),
    function(w) tibble::add_column(testar_corte(z, w, corte), largura = w, .before = 1))))
  structure(list(teste = teste, intervalos = intervalos, sensibilidade = sensibilidade,
                 fontes_cvm = cvm_fontes(x),
                 parametros = list(variavel = variavel, largura = largura, corte = corte,
                                   limites = limites, por = por, n_min = n_min)),
            class = "gr_descontinuidade")
}

# Índice do intervalo: 0 começa no corte, -1 termina nele. O arredondamento
# evita que 0,03 / 0,01 = 2,9999... caia no intervalo anterior; os valores
# abaixo do corte nunca passam para cima dele.
indice_intervalo <- function(v, largura, corte) {
  i <- floor(round((v - corte) / largura, 8))
  ifelse(v < corte, pmin(i, -1), i)
}

# Frequência, frequência esperada e diferença padronizada dos intervalos `i`.
diferenca_padronizada <- function(idx, i) {
  n_total <- length(idx)
  freq <- function(k) vapply(k, function(j) sum(idx == j), numeric(1))
  n <- freq(i); viz <- freq(i - 1) + freq(i + 1)
  p <- n / n_total; q <- viz / n_total
  ep <- sqrt(n_total * p * (1 - p) + n_total * q * (1 - q) / 4)
  tibble::tibble(n_obs = as.integer(n), esperado = viz / 2, diferenca = n - viz / 2,
                 erro_padrao = ep, z = ifelse(ep > 0, (n - viz / 2) / ep, NA_real_))
}

contar_intervalos <- function(v, largura, corte, limites) {
  idx <- indice_intervalo(v, largura, corte)
  i <- seq(ceiling(round((limites[1] - corte) / largura, 8)),
           floor(round((limites[2] - corte) / largura, 8)) - 1)
  tibble::add_column(diferenca_padronizada(idx, i), inicio = corte + i * largura,
                     fim = corte + (i + 1) * largura, .before = 1)
}

testar_corte <- function(v, largura, corte) {
  r <- diferenca_padronizada(indice_intervalo(v, largura, corte), c(-1, 0))
  r$p_valor <- c(stats::pnorm(r$z[1]), stats::pnorm(r$z[2], lower.tail = FALSE))
  tibble::add_column(r, posicao = c("abaixo", "acima"), n_total = length(v), .before = 1)
}

num_br <- function(v, d = 2) {
  v <- round(v, d) + 0       # "+ 0" evita o "-0,000"
  ifelse(is.na(v), "-", formatC(v, format = "f", digits = d, big.mark = ".", decimal.mark = ","))
}
p_br <- function(p) ifelse(is.na(p), "-", ifelse(p < 0.001, "< 0,001", num_br(p, 3)))
imprimir <- function(d) print(as.data.frame(d), row.names = FALSE, right = TRUE)

#' @export
print.gr_descontinuidade <- function(x, ...) {
  pr <- x$parametros
  cat("Teste de descontinuidade (Burgstahler e Dichev, 1997)\n")
  cat("Vari\u00E1vel: ", pr$variavel, " | corte: ", format(pr$corte, decimal.mark = ","),
      " | largura dos intervalos: ", format(signif(pr$largura, 3), decimal.mark = ","), "\n\n", sep = "")
  t <- x$teste
  tab <- data.frame(grupo = t$grupo, intervalo = paste(t$posicao, "do corte"),
                    observado = t$n_obs, esperado = num_br(t$esperado, 1),
                    z = num_br(t$z), p = p_br(t$p_valor))
  if (is.null(pr$por)) tab$grupo <- NULL
  imprimir(tab)
  if (is.null(pr$por)) cat("\nFirmas-ano:", num_br(t$n_total[1], 0), "\n")
  cat("Ind\u00EDcio esperado: z negativo abaixo e positivo acima do corte (p-valores unicaudais).\n")
  cat("Outras larguras em $sensibilidade; histograma com gr_grafico().\n")
  resumo_fontes(x$fontes_cvm)
  invisible(x)
}

#' Estatísticas descritivas, correlações e comparação de grupos
#'
#' Resume as medidas de gerenciamento de resultados, no total ou por setor,
#' ano ou outro grupo, calcula as correlações entre elas e, com dois grupos,
#' testa a diferença de médias.
#'
#' @details
#' Os accruals discricionários são resíduos de regressões, quase sempre por
#' setor-ano, e por isso têm média zero em cada grupo de estimação, por
#' construção. A média com sinal não serve, portanto, para comparar setores
#' ou anos; use a média do valor absoluto (`media_abs`), que mede a
#' magnitude do gerenciamento em qualquer direção. A média com sinal é
#' informativa em grupos que cortam os setores e os anos, como os segmentos
#' de governança.
#'
#' Para comparar grupos que não vêm no painel, como os segmentos de
#' listagem da B3, junte a coluna ao painel antes da estimação: ela é
#' mantida no resultado e pode ser usada em `por`.
#'
#' O teste da diferença entre dois grupos usa erros-padrão agrupados por
#' firma, porque a mesma companhia aparece em vários anos. A diferença não
#' controla outras características das firmas: serve para descrever, e não
#' para inferir o efeito do grupo.
#'
#' @param x Resultado de [gr_estimar_todos()] ou de [gr_dllp()], ou um painel
#'   firma-ano com as medidas.
#' @param variaveis Colunas a resumir. Por padrão, todas as medidas
#'   estimadas.
#' @param por Coluna que define os grupos, como `"setor"` ou `"ano"`.
#' @return Objeto da classe `gr_descritiva`, uma lista com:
#'   * `descritivas`: número de observações, média, desvio-padrão, mínimo,
#'     quartis, máximo e média do valor absoluto, por variável e grupo;
#'   * `correlacoes`: coeficientes de Pearson e de Spearman de cada par de
#'     variáveis, com os p-valores, calculados com as observações em que as
#'     duas existem. Os p-valores supõem observações independentes;
#'   * `diferencas`: com exatamente dois grupos, a diferença de médias
#'     (segundo grupo menos o primeiro) da medida com sinal e do valor
#'     absoluto; caso contrário, `NULL`;
#'   * `parametros`.
#' @seealso [gr_grafico()] para os gráficos; [gr_exportar_resultados()] para
#'   gravar as tabelas em Excel.
#' @export
#' @examples
#' res <- gr_estimar_todos(gr_dados_exemplo())
#' gr_descritiva(res)
#' gr_descritiva(res, "da_kothari", por = "setor")
gr_descritiva <- function(x, variaveis = NULL, por = NULL) {
  if (!is.null(por) && (!is.character(por) || length(por) != 1)) {
    stop("gr_descritiva(): informe uma s\u00F3 coluna em `por`.", call. = FALSE)
  }
  d <- dados_para_analise(x, c(variaveis, por), "gr_descritiva()")
  if (is.null(variaveis)) variaveis <- medidas_presentes(d, x)
  if (length(variaveis) == 0) {
    stop("gr_descritiva(): nenhuma medida encontrada; informe `variaveis`.", call. = FALSE)
  }
  variaveis <- unique(variaveis)
  exigir_numericas(d, variaveis, "gr_descritiva()")
  g <- if (is.null(por)) rep("Todas", nrow(d)) else as.character(d[[por]])
  sem_grupo <- sum(is.na(g))
  if (sem_grupo > 0) {
    message(sem_grupo, " observa\u00E7\u00E3o(\u00F5es) sem valor em ", por, " fora da compara\u00E7\u00E3o.")
    d <- d[!is.na(g), ]; g <- g[!is.na(g)]
  }
  grupos <- if (!is.null(por) && is.factor(d[[por]])) intersect(levels(d[[por]]), g) else sort(unique(g))

  descritivas <- dplyr::bind_rows(purrr::map(variaveis, function(v) {
    dplyr::bind_rows(purrr::map(grupos, function(k) resumir(d[[v]][g == k], v, k)))
  }))
  diferencas <- if (length(grupos) == 2) {
    exigir_colunas(d, "firma", "gr_descritiva()")
    dplyr::bind_rows(purrr::map(variaveis, function(v) dplyr::bind_rows(
      comparar_grupos(d[[v]], g, d$firma, grupos, v, "com sinal"),
      comparar_grupos(abs(d[[v]]), g, d$firma, grupos, v, "valor absoluto"))))
  }
  structure(list(descritivas = descritivas, correlacoes = correlacionar(d, variaveis),
                 diferencas = diferencas, fontes_cvm = cvm_fontes(x),
                 parametros = list(variaveis = variaveis, por = por, grupos = grupos)),
            class = "gr_descritiva")
}

resumir <- function(v, variavel, grupo) {
  v <- v[is.finite(v)]
  q <- if (length(v) > 0) stats::quantile(v, c(0, .25, .5, .75, 1), names = FALSE) else rep(NA_real_, 5)
  media <- function(z) if (length(z) > 0) mean(z) else NA_real_
  tibble::tibble(variavel = variavel, grupo = grupo, n_obs = length(v), media = media(v),
                 desvio_padrao = stats::sd(v), minimo = q[1], q1 = q[2], mediana = q[3],
                 q3 = q[4], maximo = q[5], media_abs = media(abs(v)))
}

correlacionar <- function(d, variaveis) {
  vazio <- tibble::tibble(variavel_1 = character(), variavel_2 = character(), n_obs = integer(),
                          pearson = double(), p_pearson = double(), spearman = double(),
                          p_spearman = double())
  if (length(variaveis) < 2) return(vazio)
  pares <- utils::combn(variaveis, 2, simplify = FALSE)
  dplyr::bind_rows(vazio, purrr::map(pares, function(p) {
    a <- d[[p[1]]]; b <- d[[p[2]]]
    ok <- is.finite(a) & is.finite(b)
    a <- a[ok]; b <- b[ok]
    out <- tibble::tibble(variavel_1 = p[1], variavel_2 = p[2], n_obs = sum(ok))
    if (sum(ok) < 4 || stats::sd(a) == 0 || stats::sd(b) == 0) return(out)
    pe <- stats::cor.test(a, b)
    # Spearman é o Pearson dos postos; o p-valor usa a mesma aproximação t.
    sp <- stats::cor.test(rank(a), rank(b))
    out$pearson <- unname(pe$estimate); out$p_pearson <- pe$p.value
    out$spearman <- unname(sp$estimate); out$p_spearman <- sp$p.value
    out
  }))
}

comparar_grupos <- function(v, g, firma, grupos, variavel, medida) {
  ok <- is.finite(v)
  b <- data.frame(v = v[ok], segundo = as.numeric(g[ok] == grupos[2]), firma = firma[ok])
  out <- tibble::tibble(variavel = variavel, medida = medida, grupo_1 = grupos[1], grupo_2 = grupos[2],
                        media_1 = mean(b$v[b$segundo == 0]), media_2 = mean(b$v[b$segundo == 1]))
  out$diferenca <- out$media_2 - out$media_1
  n_firmas <- dplyr::n_distinct(b$firma)
  if (min(sum(b$segundo == 0), sum(b$segundo == 1)) < 2 || n_firmas < 3) return(out)
  m <- stats::lm(v ~ segundo, data = b)
  out$erro_padrao <- sqrt(sandwich::vcovCL(m, cluster = b$firma, type = "HC1")[2, 2])
  out$t <- out$diferenca / out$erro_padrao
  # Graus de liberdade pelo número de firmas, e não de firmas-ano
  out$p_valor <- 2 * stats::pt(-abs(out$t), df = n_firmas - 1)
  out
}

#' @export
print.gr_descritiva <- function(x, ...) {
  pr <- x$parametros
  cat("Estat\u00EDsticas descritivas", if (!is.null(pr$por)) paste0(" por ", pr$por), "\n\n", sep = "")
  d <- x$descritivas
  tab <- data.frame(variavel = d$variavel, grupo = d$grupo, n = d$n_obs)
  cols <- c(media = "media", dp = "desvio_padrao", min = "minimo", q1 = "q1", mediana = "mediana",
            q3 = "q3", max = "maximo", media_abs = "media_abs")
  for (k in names(cols)) tab[[k]] <- num_br(d[[cols[[k]]]], 3)
  if (is.null(pr$por)) tab$grupo <- NULL
  if (length(pr$variaveis) == 1) tab$variavel <- NULL
  imprimir(tab)
  if (length(pr$variaveis) == 1) cat("\nVari\u00E1vel: ", pr$variaveis, "\n", sep = "")
  if (nrow(x$correlacoes) > 0) {
    cat("\nCorrela\u00E7\u00F5es (Pearson abaixo da diagonal; Spearman acima):\n")
    k <- pr$variaveis
    m <- matrix("1", length(k), length(k), dimnames = list(k, k))
    r <- x$correlacoes
    m[cbind(match(r$variavel_2, k), match(r$variavel_1, k))] <- num_br(r$pearson)
    m[cbind(match(r$variavel_1, k), match(r$variavel_2, k))] <- num_br(r$spearman)
    print(noquote(m), right = TRUE)
  }
  if (!is.null(x$diferencas)) {
    f <- x$diferencas
    cat("\nDiferen\u00E7a de m\u00E9dias: ", pr$grupos[2], " - ", pr$grupos[1],
        " (erros-padr\u00E3o agrupados por firma)\n", sep = "")
    imprimir(data.frame(variavel = f$variavel, medida = f$medida, diferenca = num_br(f$diferenca, 4),
                        t = num_br(f$t), p = p_br(f$p_valor)))
  }
  resumo_fontes(x$fontes_cvm)
  invisible(x)
}
