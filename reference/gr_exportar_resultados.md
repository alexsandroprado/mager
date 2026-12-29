# Grava os resultados em Excel

Grava, em abas separadas, os accruals discricionários e as atividades
reais anormais por firma-ano (aba `accruals_discricionarios`), a
qualidade dos accruals por firma, os coeficientes dos modelos agrupados
(com erros-padrão agrupados por firma), o diagnóstico de instrumentos
fracos de cada grupo do modelo de Kang e Sivaramakrishnan (aba
`instrumentos_ks`) e, se houver, a provisão discricionária dos bancos.
Com um objeto de
[`gr_testar_modelos()`](https://alexsandroprado.github.io/mager/reference/gr_testar_modelos.md),
grava as abas `especificacao` e `poder`. Quando os dados vieram da CVM,
a aba `fontes_cvm` lista os arquivos usados e o identificador (MD5) da
versão de cada um (ver
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)).

## Usage

``` r
gr_exportar_resultados(resultado, arquivo)
```

## Arguments

- resultado:

  Objeto de
  [`gr_estimar_todos()`](https://alexsandroprado.github.io/mager/reference/gr_estimar_todos.md),
  [`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md),
  [`gr_layout_estimar()`](https://alexsandroprado.github.io/mager/reference/gr_layout_estimar.md)
  ou
  [`gr_testar_modelos()`](https://alexsandroprado.github.io/mager/reference/gr_testar_modelos.md).

- arquivo:

  Caminho do arquivo `.xlsx`.

## Value

Caminho do arquivo (invisível).

## Examples

``` r
res <- gr_estimar_todos(gr_dados_exemplo())
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
gr_exportar_resultados(res, tempfile(fileext = ".xlsx"))
#> Resultados gravados em /tmp/Rtmpn7wvpD/file189e308cf87a.xlsx
```
