# Modelo de Kasznik (1999)

Acrescenta a variação do fluxo de caixa operacional ao modelo de Jones
Modificado e estima, por grupo (por padrão, setor-ano),
\$\$TA\_{it}/A\_{i,t-1} = a_0 + a_1 (1/A\_{i,t-1}) + a_2 (\Delta
REV\_{it} - \Delta REC\_{it})/A\_{i,t-1} + a_3 PPE\_{it}/A\_{i,t-1} +
a_4 \Delta CFO\_{it}/A\_{i,t-1} + e\_{it}\$\$ O resíduo é o accrual
discricionário (`da_kasznik`).

## Uso

``` r
gr_kasznik(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

- intercepto:

  Se `TRUE`, inclui intercepto.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_kasznik`.

## Detalhes

Accruals e fluxo de caixa operacional são negativamente correlacionados
(Dechow, 1994): parte dos accruals existe justamente para suavizar as
oscilações do caixa entre os períodos. Sem controlar essa relação, os
modelos da família Jones atribuem ao gerenciamento os accruals que só
compensam a variação do caixa. Kasznik (1999) inclui a variação do CFO
como regressor, e espera-se para ela coeficiente negativo.

Diferentemente de
[`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md),
em que a variação das contas a receber só ajusta o valor previsto, aqui
a variação da receita menos a das contas a receber entra na própria
regressão, como em Kasznik (1999).

## Referências

Dechow, P. M. (1994). Accounting earnings and cash flows as measures of
firm performance: The role of accounting accruals. *Journal of
Accounting and Economics*, 18(1), 3-42.

Kasznik, R. (1999). On the association between voluntary disclosure and
earnings management. *Journal of Accounting Research*, 37(1), 57-81.

## Veja também

[`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md) e
[`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md),
que também controlam o fluxo de caixa operacional.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_kasznik(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_kasznik
#>   <int> <int> <chr>        <dbl>
#> 1     1  2015 Setor A   -0.0139 
#> 2     5  2015 Setor A   -0.0393 
#> 3     9  2015 Setor A    0.0443 
#> 4    13  2015 Setor A   -0.0423 
#> 5    17  2015 Setor A   -0.00695
#> 6    21  2015 Setor A    0.0635 
```
