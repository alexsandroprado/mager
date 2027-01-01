#' Abre ou exporta o documento de metodologia
#'
#' O pacote inclui uma vinheta com a metodologia completa: fonte e coleta dos
#' dados, tratamentos aplicados, critérios de amostra, mensuração dos
#' accruals, equações de todos os modelos, estimação, inferência, resultados
#' de referência com os dados da CVM (inclusive os testes de especificação e
#' de poder), comparação com resultados publicados, análise das medidas,
#' limitações e referências (ABNT). O
#' texto pode servir de base para a seção de procedimentos metodológicos de
#' trabalhos que utilizem o pacote.
#'
#' Sem argumentos, abre a vinheta no navegador ou no painel de ajuda (o
#' mesmo que `vignette("metodologia", package = "MAGER")`). Com
#' `arquivo` terminado em `.docx`, gera uma versão editável em Word (requer
#' os pacotes rmarkdown e knitr e o pandoc, já incluído no RStudio e no
#' Positron).
#'
#' @param arquivo `NULL` para abrir a vinheta, ou caminho de um arquivo
#'   `.docx` ou `.html` a gerar.
#' @return Caminho do documento (invisível).
#' @export
#' @examples
#' gr_metodologia()
#' \donttest{
#' # Versão editável em Word (requer o pandoc)
#' if (requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available()) {
#'   gr_metodologia(tempfile(fileext = ".docx"))
#' }
#' }
gr_metodologia <- function(arquivo = NULL) {
  fonte <- system.file("doc", "metodologia.Rmd", package = "MAGER")
  html <- system.file("doc", "metodologia.html", package = "MAGER")
  if (is.null(arquivo)) {
    if (!nzchar(html)) {
      message("A vinheta n\u00E3o foi instalada. Instale o pacote a partir do arquivo .tar.gz ",
              "ou, pelo GitHub, com remotes::install_github(\"alexsandroprado/mager\", build_vignettes = TRUE).")
      return(invisible(NULL))
    }
    if (interactive()) print(utils::vignette("metodologia", package = "MAGER"))
    return(invisible(html))
  }
  if (!nzchar(fonte)) stop("O arquivo-fonte da metodologia n\u00E3o est\u00E1 instalado.", call. = FALSE)
  ext <- tolower(tools::file_ext(arquivo))
  if (!ext %in% c("docx", "html")) stop("Use um arquivo .docx ou .html.", call. = FALSE)
  if (!requireNamespace("rmarkdown", quietly = TRUE) || !requireNamespace("knitr", quietly = TRUE)) {
    stop("Instale os pacotes rmarkdown e knitr.", call. = FALSE)
  }
  if (!rmarkdown::pandoc_available()) {
    stop("Para gerar o arquivo, \u00E9 preciso o pandoc (https://pandoc.org), que j\u00E1 vem ",
         "com o RStudio e o Positron.", call. = FALSE)
  }
  formato <- if (ext == "docx") rmarkdown::word_document() else rmarkdown::html_document()
  destino <- caminho_absoluto(arquivo)
  tmp <- tempfile("metodologia_")
  dir.create(tmp)
  file.copy(fonte, tmp)
  rmarkdown::render(file.path(tmp, "metodologia.Rmd"), output_format = formato,
                    output_file = basename(destino), output_dir = dirname(destino),
                    intermediates_dir = tmp, quiet = TRUE, envir = new.env())
  message("Metodologia gravada em ", destino)
  invisible(destino)
}
