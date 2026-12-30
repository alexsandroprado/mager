# Funções internas de apoio. Não são exportadas.

# Distingue "ÚLTIMO" de "PENÚLTIMO" pelo prefixo "PEN", usando só ASCII.
# Comparar com o literal acentuado falha em sessões que não são UTF-8
# (R anterior ao 4.2 no Windows, locale C no Linux): o filtro devolveria
# zero linhas sem nenhum erro.
no_exercicio <- function(ordem, exercicio = "ultimo") {
  pen <- startsWith(ordem, "PEN")
  if (tolower(exercicio) == "ultimo") !pen else pen
}

# Defasagem que só aceita o valor do ano imediatamente anterior. lag() pega a
# linha anterior da firma, não o ano anterior: se a companhia não tem DFP em
# 2017, o "t-1" de 2018 viraria 2016. Com `fonte`, também exige que t e t-1
# tenham a mesma origem (consolidado ou individual), para que variações como
# ΔReceita não comparem entidades contábeis diferentes. Origem ausente (NA)
# significa "não informada" e não bloqueia a defasagem: só origens conhecidas
# e diferentes bloqueiam. Sem isso, uma coluna `fonte` preenchida em parte no
# layout descartaria, sem aviso, as observações vizinhas às lacunas.
lag_consec <- function(x, ano, fonte = NULL) {
  out <- dplyr::lag(x)
  quebra <- is.na(dplyr::lag(ano)) | (ano - dplyr::lag(ano)) != 1
  if (!is.null(fonte)) quebra <- quebra | dplyr::coalesce(fonte != dplyr::lag(fonte), FALSE)
  out[quebra] <- NA
  out
}

lead_consec <- function(x, ano, fonte = NULL) {
  out <- dplyr::lead(x)
  quebra <- is.na(dplyr::lead(ano)) | (dplyr::lead(ano) - ano) != 1
  if (!is.null(fonte)) quebra <- quebra | dplyr::coalesce(fonte != dplyr::lead(fonte), FALSE)
  out[quebra] <- NA
  out
}

# Winsorização nos percentis p e 1 - p. Com p = 0, devolve x sem alteração.
winsorizar <- function(x, p = 0.01) {
  if (is.null(p) || p <= 0 || all(is.na(x))) return(x)
  q <- stats::quantile(x, probs = c(p, 1 - p), na.rm = TRUE, names = FALSE)
  pmin(pmax(x, q[1]), q[2])
}

# Mantém, em cada (cd_cvm, dt_fim_exerc), só as contas de nível mais alto: o
# plano de contas é hierárquico (1.01.03 é mãe de 1.01.03.01), e somar mãe e
# filhas contaria o mesmo saldo mais de uma vez.
manter_nivel_mais_alto <- function(df) {
  df %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    filter(!vapply(cd_conta, function(cc) {
      any(startsWith(cc, paste0(setdiff(cd_conta, cc), ".")))
    }, logical(1))) %>%
    ungroup()
}

# Estima o modelo só nas linhas completas e devolve um vetor do tamanho do
# grupo, com cada resíduo na sua linha e NA nas demais. lm() descarta linhas
# com NA, e atribuir residuals() diretamente desalinharia os resíduos.
# `ajustar` recebe os dados completos e devolve um modelo (ou gera erro, que
# vira NA para o grupo inteiro). Sem graus de liberdade (observações em
# número igual ou menor que o de parâmetros), o ajuste é exato e os resíduos
# seriam zero, não ausência de gerenciamento: o grupo recebe NA.
residuos_alinhados <- function(df, vars, ajustar, n_min, silencioso = TRUE) {
  out <- rep(NA_real_, nrow(df))
  m <- as.matrix(df[, vars])
  ok <- rowSums(!is.finite(m)) == 0
  if (sum(ok) < n_min) return(out)
  mod <- tryCatch(ajustar(df[ok, , drop = FALSE]), error = function(e) {
    if (!silencioso) message("Grupo descartado: ", conditionMessage(e))
    NULL
  })
  if (is.null(mod)) return(out)
  gl <- tryCatch(stats::df.residual(mod), error = function(e) NULL)
  if (length(gl) == 1 && is.finite(gl) && gl < 1) return(out)
  out[ok] <- stats::residuals(mod)
  out
}

# Só as colunas de que um modelo precisa. Copiar o painel inteiro, com
# dezenas de colunas, para cada grupo é o que mais pesa na estimação por
# grupo (e nos testes de poder, que a repetem centenas de vezes).
colunas_modelo <- function(dados, vars, grupos) {
  dados[, unique(c(intersect(c("firma", "ano", "setor"), names(dados)), grupos, vars)), drop = FALSE]
}

# Aplica `fun` a cada grupo e devolve os dados com as colunas de grupo.
por_grupo <- function(dados, grupos, fun) {
  dados %>%
    group_by(dplyr::across(dplyr::all_of(grupos))) %>%
    group_modify(~ fun(.x)) %>%
    ungroup()
}

# Verifica se as colunas existem; erro informativo caso contrário.
exigir_colunas <- function(dados, colunas, contexto) {
  faltam <- setdiff(colunas, names(dados))
  if (length(faltam) > 0) {
    stop(contexto, ": faltam as colunas ", paste(faltam, collapse = ", "),
         call. = FALSE)
  }
  invisible(TRUE)
}

# Erro se houver mais de uma linha por firma-ano.
exigir_firma_ano_unico <- function(dados, contexto) {
  dup <- dados %>% count(firma, ano) %>% filter(.data$n > 1)
  if (nrow(dup) > 0) {
    ex <- utils::head(paste0(dup$firma, "/", dup$ano), 5)
    stop(contexto, ": h\u00E1 ", nrow(dup), " pares firma-ano repetidos (ex.: ",
         paste(ex, collapse = ", "), "). Deixe uma linha por firma e ano.",
         call. = FALSE)
  }
  invisible(TRUE)
}

# Covariância agrupada por firma para um modelo ajustado em `dados`. Os
# rownames do model.frame apontam para as linhas do data frame original, já
# descontadas as linhas com NA.
vcov_cluster_firma <- function(m, dados) {
  # Os nomes de linha do model.frame são os do data frame usado no ajuste;
  # casá-los pelo nome (e não usá-los como posições) mantém a firma certa
  # mesmo num data.frame reordenado ou filtrado.
  linhas <- match(rownames(stats::model.frame(m)), rownames(dados))
  if (anyNA(linhas)) stop("N\u00E3o foi poss\u00EDvel associar as observa\u00E7\u00F5es \u00E0s firmas.", call. = FALSE)
  # HC1 em todos os modelos (lm e ivreg): o padrão do sandwich é HC1 só para
  # lm; no ivreg seria HC0, e os erros-padrão da mesma tabela usariam
  # correções de amostra pequena diferentes.
  sandwich::vcovCL(m, cluster = dados$firma[linhas], type = "HC1")
}

# Caminho absoluto de um arquivo que ainda não existe. normalizePath() só
# resolve caminhos existentes no Linux e no macOS; um caminho relativo
# passado ao pandoc ou ao rmarkdown seria interpretado a partir da pasta
# temporária de trabalho, e o arquivo iria parar lá.
caminho_absoluto <- function(arquivo) {
  pasta <- dirname(arquivo)
  if (!dir.exists(pasta)) {
    stop("A pasta de destino n\u00E3o existe: ", pasta, call. = FALSE)
  }
  file.path(normalizePath(pasta, winslash = "/", mustWork = TRUE), basename(arquivo))
}
