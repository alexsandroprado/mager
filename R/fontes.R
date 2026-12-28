# Registro dos arquivos da CVM usados nas estimativas, para reprodutibilidade.
#
# A CVM regrava os arquivos dos últimos cinco anos toda semana (entregas
# tardias e reapresentações): a mesma chamada, feita em datas diferentes, pode
# dar resultados um pouco diferentes. Por isso, cada download bem-sucedido é
# anotado em "MAGER_downloads.csv", na pasta dos arquivos (data e hora, URL,
# tamanho e MD5), e os painéis e resultados carregam a lista dos arquivos
# usados (atributo ou elemento `fontes_cvm`), com o MD5 que identifica a
# versão de cada um.

arquivo_registro <- function(pasta) file.path(pasta, "MAGER_downloads.csv")

registro_vazio <- function() {
  data.frame(arquivo = character(), url = character(), baixado_em = character(),
             tamanho_bytes = numeric(), md5 = character(), stringsAsFactors = FALSE)
}

ler_registro <- function(pasta) {
  reg <- arquivo_registro(pasta)
  if (!file.exists(reg)) return(registro_vazio())
  r <- tryCatch(utils::read.csv(reg, colClasses = "character", stringsAsFactors = FALSE),
                error = function(e) NULL)
  if (is.null(r) || !all(names(registro_vazio()) %in% names(r))) return(registro_vazio())
  r$tamanho_bytes <- as.numeric(r$tamanho_bytes)
  r[names(registro_vazio())]
}

# Anota o download de `destino` (substitui a anotação anterior do mesmo
# arquivo). Falha ao gravar o registro não interrompe o download.
registrar_download <- function(destino, url) {
  pasta <- dirname(destino)
  novo <- data.frame(arquivo = basename(destino), url = url,
                     baixado_em = format(Sys.time(), "%Y-%m-%d %H:%M:%S", tz = "UTC"),
                     tamanho_bytes = file.size(destino),
                     md5 = unname(tools::md5sum(destino)), stringsAsFactors = FALSE)
  antigo <- ler_registro(pasta)
  antigo <- antigo[antigo$arquivo != novo$arquivo, , drop = FALSE]
  tryCatch(utils::write.csv(rbind(antigo, novo), arquivo_registro(pasta), row.names = FALSE),
           error = function(e) NULL, warning = function(w) NULL)
  invisible(TRUE)
}

fontes_vazias <- function() {
  tibble::tibble(arquivo = character(), ano = integer(), tamanho_bytes = numeric(),
                 md5 = character(), baixado_em = as.POSIXct(character(), tz = "UTC"),
                 conferido_em = as.POSIXct(character(), tz = "UTC"))
}

# Descreve os arquivos: nome, ano, tamanho, MD5, data do download (do
# registro, quando o MD5 confere) e data da última conferência (data do
# arquivo local, renovada quando o servidor não tem versão nova).
descrever_fontes <- function(caminhos) {
  caminhos <- unique(caminhos[!is.na(caminhos)])
  caminhos <- caminhos[file.exists(caminhos)]
  if (length(caminhos) == 0) return(fontes_vazias())
  info <- file.info(caminhos)
  out <- tibble::tibble(
    arquivo = basename(caminhos),
    ano = suppressWarnings(as.integer(stringr::str_extract(basename(caminhos), "[0-9]{4}"))),
    tamanho_bytes = as.numeric(info$size),
    md5 = unname(tools::md5sum(caminhos)),
    baixado_em = as.POSIXct(NA, tz = "UTC"),
    conferido_em = as.POSIXct(format(info$mtime, tz = "UTC"), tz = "UTC"))
  reg <- do.call(rbind, lapply(unique(dirname(caminhos)), ler_registro))
  if (nrow(reg) > 0) {
    i <- match(paste(out$arquivo, out$md5), paste(reg$arquivo, reg$md5))
    out$baixado_em <- as.POSIXct(reg$baixado_em[i], tz = "UTC")
  }
  out[order(is.na(out$ano), out$ano, out$arquivo), ]
}

#' Arquivos da CVM usados num painel ou resultado
#'
#' Lista os arquivos da CVM (DFP de cada ano e cadastro de companhias) de que
#' vieram os dados de um painel ([cvm_painel()], [cvm_painel_financeiras()])
#' ou de um resultado ([gr_estimar_todos()], [gr_dllp()],
#' [gr_testar_modelos()], [gr_layout_estimar()] com um layout exportado por
#' [cvm_exportar_layout()]), com o identificador (MD5) da versão de cada
#' arquivo. Sem `x`, descreve os arquivos guardados em `pasta`.
#'
#' @section Reprodutibilidade:
#' A CVM continua atualizando os arquivos depois de publicados (entregas
#' tardias e reapresentações); os dos últimos cinco anos são regravados toda
#' semana. Assim, a mesma chamada feita em datas diferentes pode dar
#' resultados um pouco diferentes. Para que uma pesquisa possa ser
#' reproduzida:
#' * informe no trabalho a data de download e guarde a tabela de
#'   `cvm_fontes()` (ela também vai para a aba `fontes_cvm` de
#'   [gr_exportar_resultados()]);
#' * guarde uma cópia da pasta dos arquivos ([cvm_pasta_cache()]) ou, ao
#'   menos, dos arquivos listados;
#' * durante o projeto, para que os arquivos não sejam atualizados, use
#'   `options(MAGER.max_idade_dias = Inf)`;
#' * quem for replicar pode conferir, com [cvm_conferir_fontes()], se tem
#'   exatamente as mesmas versões dos arquivos.
#'
#' @param x Painel ou resultado do pacote. Se `NULL`, descreve os arquivos
#'   de `pasta`.
#' @param pasta Pasta dos arquivos, usada quando `x` é `NULL`. Padrão:
#'   [cvm_pasta_cache()].
#' @return Tibble com `arquivo`, `ano`, `tamanho_bytes`, `md5`, `baixado_em`
#'   (data e hora do download, em UTC, quando o arquivo foi baixado pelo
#'   pacote) e `conferido_em` (data do arquivo na pasta: a do download ou a da
#'   última conferência com o servidor da CVM, em UTC); `NULL` se `x` não tem
#'   registro de fontes (dados de outra origem).
#' @export
#' @examples
#' cvm_fontes(pasta = tempdir())
#' \dontrun{
#' painel <- cvm_painel(2014:2025)
#' cvm_fontes(painel)
#' }
cvm_fontes <- function(x = NULL, pasta = cvm_pasta_cache()) {
  if (is.null(x)) {
    caminhos <- list.files(pasta, "^(dfp_cia_aberta_[0-9]{4}\\.zip|cad_cia_aberta\\.csv)$",
                           full.names = TRUE)
    return(descrever_fontes(caminhos))
  }
  extrair <- function(o) {
    if (is.null(o)) return(NULL)
    f <- attr(o, "fontes_cvm")
    if (is.null(f) && is.list(o) && !is.data.frame(o)) f <- o[["fontes_cvm"]]
    f
  }
  f <- extrair(x)
  if (is.null(f) && inherits(x, "gr_layout_resultado")) {
    partes <- Filter(Negate(is.null), list(extrair(x$empresas), extrair(x$bancos)))
    if (length(partes) > 0) f <- dplyr::distinct(dplyr::bind_rows(partes))
  }
  f
}

# Junta as fontes de vários objetos (sem repetir arquivos).
juntar_fontes <- function(...) {
  partes <- Filter(Negate(is.null), list(...))
  if (length(partes) == 0) return(NULL)
  dplyr::distinct(dplyr::bind_rows(partes))
}

#' Confere se os arquivos da CVM são as mesmas versões de uma pesquisa
#'
#' Compara o MD5 dos arquivos guardados em `pasta` com o registrado em
#' [cvm_fontes()], por exemplo para replicar os resultados de um trabalho
#' publicado. Arquivos com MD5 diferente foram atualizados pela CVM depois
#' da pesquisa original (e podem dar resultados um pouco diferentes).
#'
#' @param fontes Tabela de [cvm_fontes()] (também a aba `fontes_cvm` de
#'   [gr_exportar_resultados()], lida de volta), ou um painel ou resultado
#'   do pacote.
#' @param pasta Pasta dos arquivos a conferir. Padrão: [cvm_pasta_cache()].
#' @return Tibble com `arquivo`, `md5_registrado`, `md5_atual` e `situacao`
#'   (`"igual"`, `"diferente"` ou `"ausente"`), de forma invisível; um resumo
#'   é mostrado como mensagem.
#' @export
#' @examples
#' pasta <- file.path(tempdir(), "fontes_exemplo")
#' dir.create(pasta, showWarnings = FALSE)
#' writeLines("x", file.path(pasta, "dfp_cia_aberta_2023.zip"))
#' fontes <- cvm_fontes(pasta = pasta)
#' cvm_conferir_fontes(fontes, pasta)
#' # Arquivo atualizado depois do registro
#' writeLines("y", file.path(pasta, "dfp_cia_aberta_2023.zip"))
#' cvm_conferir_fontes(fontes, pasta)
#' # Com resultados exportados por gr_exportar_resultados():
#' # fontes <- readxl::read_excel("resultados.xlsx", sheet = "fontes_cvm")
cvm_conferir_fontes <- function(fontes, pasta = cvm_pasta_cache()) {
  if (!(is.data.frame(fontes) && all(c("arquivo", "md5") %in% names(fontes)))) {
    fontes <- cvm_fontes(fontes)
  }
  if (is.null(fontes)) stop("O objeto n\u00E3o tem registro de fontes da CVM.", call. = FALSE)
  caminhos <- file.path(pasta, fontes$arquivo)
  existe <- file.exists(caminhos)
  md5_atual <- rep(NA_character_, length(caminhos))
  if (any(existe)) md5_atual[existe] <- unname(tools::md5sum(caminhos[existe]))
  out <- tibble::tibble(arquivo = fontes$arquivo, md5_registrado = as.character(fontes$md5),
                        md5_atual = md5_atual,
                        situacao = dplyr::case_when(!existe ~ "ausente",
                                                    md5_atual == md5_registrado ~ "igual",
                                                    TRUE ~ "diferente"))
  n <- table(factor(out$situacao, c("igual", "diferente", "ausente")))
  message(n[["igual"]], " de ", nrow(out), " arquivos s\u00E3o as mesmas vers\u00F5es",
          if (n[["diferente"]] > 0) paste0("; ", n[["diferente"]], " foram atualizados pela CVM (",
                                           paste(out$arquivo[out$situacao == "diferente"], collapse = ", "), ")"),
          if (n[["ausente"]] > 0) paste0("; ", n[["ausente"]], " n\u00E3o est\u00E3o na pasta"),
          ".")
  invisible(out)
}
