# Lê e valida uma aba do layout preenchido

Lê e valida uma aba do layout preenchido

## Usage

``` r
gr_layout_ler(arquivo, aba = c("empresas", "bancos"), decimal = NULL)
```

## Arguments

- arquivo:

  Arquivo `.xlsx` do layout ou um `.csv` com as mesmas colunas de uma
  das abas.

- aba:

  `"empresas"` ou `"bancos"`. Em CSV, indica o tipo de tabela.

- decimal:

  Separador decimal de células de texto (`","` ou `"."`). Com `NULL`
  (padrão), é detectado em cada coluna: em valores com ponto e vírgula
  ("1.234,56" ou "1,234.56"), o último separador é o decimal; só com
  vírgula, a vírgula é decimal; valores como "1.234.567" são lidos com
  ponto de milhar. Valores ambíguos como "123.456" são lidos com ponto
  de milhar em CSV separado por ";" (padrão do Excel em português) e com
  ponto decimal nos demais casos; nesses casos, informe `decimal`.

## Value

Tibble validado, ou `NULL` se a aba não existir ou estiver vazia.

## Examples

``` r
arq <- tempfile(fileext = ".xlsx")
gr_layout_modelo(arq, exemplo = TRUE)
emp <- gr_layout_ler(arq, "empresas")
```
