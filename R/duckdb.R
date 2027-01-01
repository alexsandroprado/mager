#' Grava painéis e resultados num banco DuckDB
#'
#' Grava tabelas num arquivo DuckDB, para consultar depois com SQL ou dplyr
#' sem refazer o download e a estimação. Aceita data frames e objetos de
#' [gr_estimar_todos()] (gravados como `<nome>_dados`, `<nome>_da`,
#' `<nome>_aq`, `<nome>_suavizacao` e `<nome>_diagnostico_ks`), de
#' [gr_dllp()] (`<nome>_dados`), de [gr_testar_modelos()]
#' (`<nome>_especificacao` e `<nome>_poder`) ou de
#' [gr_layout_estimar()] (as mesmas tabelas com `<nome>_empresas_` e
#' `<nome>_bancos_dados`).
#'
#' Requer os pacotes `duckdb` e `DBI`.
#'
#' @param arquivo Caminho do arquivo `.duckdb`.
#' @param ... Tabelas nomeadas (ex.: `painel = p, resultado = res`).
#' @return Caminho do arquivo (invisível).
#' @export
#' @examples
#' \donttest{
#' if (requireNamespace("duckdb", quietly = TRUE) && requireNamespace("DBI", quietly = TRUE)) {
#'   d <- gr_dados_exemplo(n_firmas = 60)
#'   res <- gr_estimar_todos(d)
#'   gr_salvar_duckdb(tempfile(fileext = ".duckdb"), painel = d, resultado = res)
#' }
#' }
gr_salvar_duckdb <- function(arquivo, ...) {
  if (!requireNamespace("duckdb", quietly = TRUE) || !requireNamespace("DBI", quietly = TRUE)) {
    stop("Instale os pacotes duckdb e DBI.", call. = FALSE)
  }
  objetos <- list(...)
  if (length(objetos) == 0 || is.null(names(objetos)) || any(names(objetos) == "")) {
    stop("Informe as tabelas com nome (ex.: painel = p).", call. = FALSE)
  }
  tabelas <- list()
  tabelas_resultado <- function(r, prefixo) {
    out <- list(r$dados, r$da, r$aq)
    names(out) <- paste0(prefixo, c("_dados", "_da", "_aq"))
    if (!is.null(r$suavizacao)) out[[paste0(prefixo, "_suavizacao")]] <- r$suavizacao
    if (!is.null(r$diagnostico_ks) && nrow(r$diagnostico_ks) > 0) {
      out[[paste0(prefixo, "_diagnostico_ks")]] <- r$diagnostico_ks
    }
    if (!is.null(r$fontes_cvm) && nrow(r$fontes_cvm) > 0) {
      out[[paste0(prefixo, "_fontes_cvm")]] <- r$fontes_cvm
    }
    out
  }
  for (nm in names(objetos)) {
    x <- objetos[[nm]]
    if (inherits(x, "gr_layout_resultado")) {
      if (!is.null(x$empresas)) tabelas <- c(tabelas, tabelas_resultado(x$empresas, paste0(nm, "_empresas")))
      if (!is.null(x$bancos)) tabelas[[paste0(nm, "_bancos_dados")]] <- x$bancos$dados
    } else if (inherits(x, "gr_resultado")) {
      tabelas <- c(tabelas, tabelas_resultado(x, nm))
    } else if (inherits(x, "gr_testes")) {
      tabelas[[paste0(nm, "_especificacao")]] <- x$especificacao
      tabelas[[paste0(nm, "_poder")]] <- x$poder
    } else if (inherits(x, "gr_dllp")) {
      tabelas[[paste0(nm, "_dados")]] <- x$dados
    } else if (is.data.frame(x)) {
      tabelas[[nm]] <- x
    } else {
      stop("'", nm, "' n\u00E3o \u00E9 data frame nem resultado do MAGER.", call. = FALSE)
    }
  }
  # Versões recentes do duckdb avisam sobre a pasta de extensões a cada
  # conexão; o pacote não usa extensões, então aceita a pasta temporária.
  drv <- if ("shared_home" %in% names(formals(duckdb::duckdb))) {
    duckdb::duckdb(shared_home = FALSE)
  } else {
    duckdb::duckdb()
  }
  con <- DBI::dbConnect(drv, dbdir = arquivo)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  for (nm in names(tabelas)) {
    DBI::dbWriteTable(con, nm, as.data.frame(tabelas[[nm]]), overwrite = TRUE)
  }
  message("Tabelas gravadas em ", arquivo, ": ", paste(names(tabelas), collapse = ", "))
  invisible(arquivo)
}
