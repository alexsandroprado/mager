# Modelo de Ball e Shivakumar (2006)

Acrescenta ao modelo de Jones o fluxo de caixa operacional, uma
indicadora de fluxo de caixa negativo e a interação entre os dois, e
estima, por grupo (por padrão, setor-ano), \$\$TA\_{it}/A\_{i,t-1} =
a_0 + a_1 (1/A\_{i,t-1}) + a_2 \Delta REV\_{it}/A\_{i,t-1} + a_3
PPE\_{it}/A\_{i,t-1} + a_4 CFO\_{it}/A\_{i,t-1} + a_5 DCFO\_{it} + a_6
DCFO\_{it} \times CFO\_{it}/A\_{i,t-1} + e\_{it}\$\$ em que \\DCFO = 1\\
quando o CFO de t é negativo. O resíduo é o accrual discricionário
(`da_ball_shivakumar`).

## Uso

``` r
gr_ball_shivakumar(
  dados,
  grupos = c("setor", "ano"),
  n_min = 10,
  intercepto = TRUE
)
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

Tibble com `firma`, `ano`, `setor` e `da_ball_shivakumar`.

## Detalhes

Pelo conservadorismo condicional, as perdas econômicas são reconhecidas
mais tempestivamente que os ganhos, em grande parte por meio de accruals
(*impairment*, provisões). A relação entre accruals e fluxo de caixa é,
portanto, assimétrica: negativa quando o caixa é positivo (suavização) e
menos negativa ou positiva quando ele indica perda, o que se traduz em
coeficiente positivo para a interação. Ball e Shivakumar (2006) mostram
que a forma linear dos modelos usuais omite essa assimetria e que a
versão por partes explica parcela substancialmente maior dos accruals.

Os autores testam outras medidas de ganhos e perdas (variação do CFO,
CFO ajustado pelo setor e retornos); aqui se usa o sinal do CFO de t, a
forma mais comum nas aplicações.

## Referências

Ball, R., & Shivakumar, L. (2006). The role of accruals in
asymmetrically timely gain and loss recognition. *Journal of Accounting
Research*, 44(2), 207-242.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_ball_shivakumar(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_ball_shivakumar
#>   <int> <int> <chr>                <dbl>
#> 1     1  2015 Setor A           -0.0135 
#> 2     5  2015 Setor A           -0.0309 
#> 3     9  2015 Setor A            0.0368 
#> 4    13  2015 Setor A           -0.0351 
#> 5    17  2015 Setor A           -0.00788
#> 6    21  2015 Setor A            0.0703 
```
