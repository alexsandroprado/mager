# Modelo de McNichols (2002)

Combina Dechow e Dichev (2002) com os regressores de Jones (1991):
\$\$\Delta WC\_{it} = b_0 + b_1 CFO\_{i,t-1} + b_2 CFO\_{it} + b_3
CFO\_{i,t+1} + b_4 \Delta REV\_{it} + b_5 PPE\_{it} + e\_{it}\$\$ com
todas as variáveis divididas pelo ativo médio de t. O resíduo é
`da_mcnichols`.

## Uso

``` r
gr_mcnichols(dados, grupos = "setor", n_min = 10)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_mcnichols`.

## Detalhes

McNichols (2002) argumenta que os dois enfoques são complementares: a
variação da receita e o imobilizado ajudam a separar a parcela
discricionária dos erros de estimação, e a combinação melhora o poder
explicativo do modelo. Como mede accruals de capital de giro, seus
resultados não são diretamente comparáveis aos dos modelos de accruals
totais.

## Referências

McNichols, M. F. (2002). Discussion of the quality of accruals and
earnings: The role of accrual estimation errors. *The Accounting
Review*, 77(s-1), 61-69.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_mcnichols(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_mcnichols
#>   <int> <int> <chr>          <dbl>
#> 1     1  2015 Setor A      0.0141 
#> 2     1  2016 Setor A     -0.00210
#> 3     1  2017 Setor A     -0.00905
#> 4     1  2018 Setor A     -0.00227
#> 5     1  2019 Setor A      0.0160 
#> 6     1  2020 Setor A     -0.0252 
```
