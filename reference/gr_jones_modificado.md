# Modelo de Jones Modificado (Dechow, Sloan e Sweeney, 1995)

Estima os coeficientes com a especificação de Jones (1991) e recalcula o
valor ajustado substituindo \\\Delta REV\\ por \\\Delta REV - \Delta
REC\\ (variação da receita menos variação das contas a receber). O
accrual discricionário é `da_jones_mod`.

## Uso

``` r
gr_jones_modificado(
  dados,
  grupos = c("setor", "ano"),
  n_min = 10,
  intercepto = TRUE
)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

- intercepto:

  Se `TRUE`, inclui intercepto.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_jones_mod`.

## Detalhes

A ideia é que vendas a prazo são mais fáceis de manipular do que vendas
à vista; o componente "normal" dos accruals deve refletir só o
crescimento das vendas recebidas em caixa. Em simulações, Dechow, Sloan
e Sweeney (1995) mostram que essa versão tem mais poder para detectar
manipulação de receitas.

## Referências

Dechow, P. M., Sloan, R. G., & Sweeney, A. P. (1995). Detecting earnings
management. *The Accounting Review*, 70(2), 193-225.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_jones_modificado(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_jones_mod
#>   <int> <int> <chr>          <dbl>
#> 1     1  2015 Setor A     -0.0123 
#> 2     5  2015 Setor A     -0.0394 
#> 3     9  2015 Setor A      0.0451 
#> 4    13  2015 Setor A     -0.0352 
#> 5    17  2015 Setor A     -0.00752
#> 6    21  2015 Setor A      0.0734 
```
