# Abre ou exporta o documento de metodologia

O pacote inclui uma vinheta com a metodologia completa: fonte e coleta
dos dados, tratamentos aplicados, critérios de amostra, mensuração dos
accruals, equações de todos os modelos, estimação, inferência,
resultados de referência com os dados da CVM, limitações e referências
(ABNT). O texto pode servir de base para a seção de procedimentos
metodológicos de trabalhos que utilizem o pacote.

## Usage

``` r
gr_metodologia(arquivo = NULL)
```

## Arguments

- arquivo:

  `NULL` para abrir a vinheta, ou caminho de um arquivo `.docx` ou
  `.html` a gerar.

## Value

Caminho do documento (invisível).

## Details

Sem argumentos, abre a vinheta no navegador ou no painel de ajuda (o
mesmo que
[`vignette("metodologia", package = "MAGER")`](https://alexsandroprado.github.io/mager/articles/metodologia.md)).
Com `arquivo` terminado em `.docx`, gera uma versão editável em Word
(requer os pacotes rmarkdown e knitr e o pandoc, já incluído no RStudio
e no Positron).

## Examples

``` r
gr_metodologia()
#> A vinheta não foi instalada. Instale o pacote a partir do arquivo .tar.gz ou, pelo GitHub, com remotes::install_github("alexsandroprado/mager", build_vignettes = TRUE).
# \donttest{
# Versão editável em Word (requer o pandoc)
if (requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available()) {
  gr_metodologia(tempfile(fileext = ".docx"))
}
#> Error: O arquivo-fonte da metodologia não está instalado.
# }
```
