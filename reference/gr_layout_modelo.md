# Gera o layout de planilha para estimar os modelos

Cria um arquivo Excel com as abas `instrucoes`, `empresas` (dados para
os modelos de accruals), `bancos` (dados para o modelo de PCLD
discricionária) e `dicionario` (descrição de cada coluna e conta
correspondente na DFP). Depois de preenchido, o arquivo é lido por
[`gr_layout_estimar()`](https://alexsandroprado.github.io/mager/reference/gr_layout_estimar.md).
O layout permite usar dados de outras fontes (Economatica, Refinitiv,
IF.data) ou completar e corrigir os dados da CVM exportados por
[`cvm_exportar_layout()`](https://alexsandroprado.github.io/mager/reference/cvm_exportar_layout.md).

## Usage

``` r
gr_layout_modelo(
  arquivo = "layout_gerenciamento.xlsx",
  exemplo = FALSE,
  sobrescrever = FALSE
)
```

## Arguments

- arquivo:

  Caminho do arquivo `.xlsx`.

- exemplo:

  Se `TRUE`, preenche as abas com dados simulados de
  [`gr_dados_exemplo()`](https://alexsandroprado.github.io/mager/reference/gr_dados_exemplo.md).

- sobrescrever:

  Se `TRUE`, substitui um arquivo existente.

## Value

Caminho do arquivo (invisível).

## Examples

``` r
arq <- tempfile(fileext = ".xlsx")
gr_layout_modelo(arq, exemplo = TRUE)
```
