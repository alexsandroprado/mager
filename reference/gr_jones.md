# Modelo de Jones (1991)

Estima, por grupo (por padrão, setor-ano), a regressão
\$\$TA\_{it}/A\_{i,t-1} = a_0 + a_1 (1/A\_{i,t-1}) + a_2 \Delta
REV\_{it}/A\_{i,t-1} + a_3 PPE\_{it}/A\_{i,t-1} + e\_{it}\$\$ e devolve
o resíduo como accrual discricionário (`da_jones`).

## Uso

``` r
gr_jones(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE)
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

Tibble com `firma`, `ano`, `setor` e `da_jones`. Grupos com menos de
`n_min` observações completas recebem `NA`.

## Detalhes

Jones (1991) modela os accruals "normais" como função do nível de
atividade (variação da receita) e do imobilizado, que gera a despesa de
depreciação (accrual negativo). A estimação cross-sectional por
setor-ano supõe que firmas do mesmo setor e ano compartilham a mesma
"tecnologia" de geração de accruals (DeFond e Jiambalvo, 1994).
Limitação conhecida: o modelo trata toda a receita como não
discricionária, o que motivou o Jones Modificado
([`gr_jones_modificado()`](https://alexsandroprado.github.io/mager/reference/gr_jones_modificado.md)).

A especificação original de Jones (1991) não tem intercepto; aqui ele é
incluído por padrão, como em Kothari, Leone e Wasley (2005). Use
`intercepto = FALSE` para a forma original.

## Referências

Jones, J. J. (1991). Earnings management during import relief
investigations. *Journal of Accounting Research*, 29(2), 193-228.

DeFond, M. L., & Jiambalvo, J. (1994). Debt covenant violation and
manipulation of accruals. *Journal of Accounting and Economics*,
17(1-2), 145-176.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_jones(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_jones
#>   <int> <int> <chr>      <dbl>
#> 1     1  2015 Setor A -0.0144 
#> 2     5  2015 Setor A -0.0307 
#> 3     9  2015 Setor A  0.0366 
#> 4    13  2015 Setor A -0.0346 
#> 5    17  2015 Setor A -0.00858
#> 6    21  2015 Setor A  0.0714 
```
