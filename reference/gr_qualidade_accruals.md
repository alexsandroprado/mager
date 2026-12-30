# Qualidade dos accruals (Dechow e Dichev, 2002)

Desvio-padrão dos resíduos de
[`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md)
(ou de
[`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md),
com `coluna = "da_mcnichols"`). Valores maiores indicam pior qualidade
dos accruals.

## Uso

``` r
gr_qualidade_accruals(
  residuos,
  n_min_anos = 3,
  janela = NULL,
  coluna = "residuo_dd"
)
```

## Argumentos

- residuos:

  Resultado de
  [`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md)
  ou
  [`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md),
  ou qualquer tabela com `firma`, `ano` e a coluna de resíduos.

- n_min_anos:

  Número mínimo de resíduos por firma (ou por janela).

- janela:

  `NULL` (padrão) ou o número de anos da janela móvel.

- coluna:

  Nome da coluna de resíduos. Padrão: `"residuo_dd"`.

## Valor

Sem `janela`, tibble com `firma`, `aq_dd` e `n_obs`, ordenado do pior
para o melhor. Com `janela`, tibble com `firma`, `ano`, `aq_dd` e
`n_obs`.

## Detalhes

Sem `janela`, calcula uma medida por firma com todos os anos disponíveis
(como em Dechow e Dichev, 2002). Com `janela`, calcula uma medida por
firma e ano, com os resíduos dos anos t-janela+1 a t (Francis et al.,
2005, usam `janela = 5`), o que permite usar a qualidade dos accruals
como variável em painel. Anos sem resíduo dentro da janela apenas
reduzem `n_obs`.

## Referências

Francis, J., LaFond, R., Olsson, P., & Schipper, K. (2005). The market
pricing of accruals quality. *Journal of Accounting and Economics*,
39(2), 295-327.

## Veja também

[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
com `"aq_dd"`, para comparar firmas e setores a partir do resultado de
[`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md).

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
dd <- gr_dechow_dichev(prep)
head(gr_qualidade_accruals(dd))
#> # A tibble: 6 × 3
#>   firma  aq_dd n_obs
#>   <int>  <dbl> <int>
#> 1    53 0.0486     9
#> 2    68 0.0484     9
#> 3    83 0.0439     9
#> 4    32 0.0418     9
#> 5    37 0.0416     9
#> 6    87 0.0415     9

# Especificação de Francis et al. (2005): McNichols por setor e ano e
# desvio-padrão em janelas móveis de cinco anos
mc <- gr_mcnichols(prep, grupos = c("setor", "ano"))
head(gr_qualidade_accruals(mc, janela = 5, coluna = "da_mcnichols"))
#> # A tibble: 6 × 4
#>   firma   ano   aq_dd n_obs
#>   <int> <int>   <dbl> <int>
#> 1     1  2017 0.00120     3
#> 2     1  2018 0.00936     4
#> 3     1  2019 0.00991     5
#> 4     1  2020 0.0137      5
#> 5     1  2021 0.0146      5
#> 6     1  2022 0.0145      5
```
