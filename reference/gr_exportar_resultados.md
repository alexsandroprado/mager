# Grava os resultados em Excel

Grava, em abas separadas, os accruals discricionários e as atividades
reais anormais por firma-ano (aba `accruals_discricionarios`), a
qualidade dos accruals e as medidas de suavização por firma (abas
`qualidade_accruals` e `suavizacao`), os coeficientes dos modelos
agrupados (com erros-padrão agrupados por firma), o diagnóstico de
instrumentos fracos de cada grupo do modelo de Kang e Sivaramakrishnan
(aba `instrumentos_ks`) e, se houver, a provisão discricionária dos
bancos. Com um objeto de
[`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md),
grava as abas `especificacao` e `poder`; com um de
[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md),
[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
ou
[`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md),
uma aba para cada tabela. Quando os dados vieram da CVM, a aba
`fontes_cvm` lista os arquivos usados e o identificador (MD5) da versão
de cada um (ver
[`cvm_fontes()`](https://alexsandroprado.site/mager/reference/cvm_fontes.md)).

## Uso

``` r
gr_exportar_resultados(resultado, arquivo)
```

## Argumentos

- resultado:

  Objeto de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md),
  [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md),
  [`gr_layout_estimar()`](https://alexsandroprado.site/mager/reference/gr_layout_estimar.md),
  [`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md),
  [`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md),
  [`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
  ou
  [`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md).

- arquivo:

  Caminho do arquivo `.xlsx`.

## Valor

Caminho do arquivo (invisível).

## Exemplos

``` r
res <- gr_estimar_todos(gr_dados_exemplo())
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
gr_exportar_resultados(res, tempfile(fileext = ".xlsx"))
#> Resultados gravados em /tmp/Rtmp5qtRdG/file18b72b5787f4.xlsx
```
