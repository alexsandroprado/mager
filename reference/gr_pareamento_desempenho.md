# Accruals discricionários pareados pelo desempenho (Kothari, Leone e Wasley, 2005)

Subtrai do accrual discricionário de cada firma-ano o de outra firma do
mesmo grupo (por padrão, setor-ano) com o ROA mais próximo:
\$\$DA^{pareado}\_{it} = DA\_{it} - DA\_{jt}, \quad j = \arg\min\_{k \ne
i} \|ROA\_{it} - ROA\_{kt}\|\$\$

## Uso

``` r
gr_pareamento_desempenho(
  da,
  dados = NULL,
  coluna = "da_jones_mod",
  grupos = c("setor", "ano"),
  roa = c("t", "t-1")
)
```

## Argumentos

- da:

  Tabela com `firma`, `ano` e a coluna `coluna`, como o resultado de
  [`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md)
  ou o elemento `da` de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md).

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md),
  com o ROA e as colunas de `grupos`, ou `NULL` se `da` já tiver essas
  colunas.

- coluna:

  Coluna de accruals discricionários a parear.

- grupos:

  Colunas que definem os grupos em que se busca o par.

- roa:

  `"t"` (padrão) para parear pelo ROA do ano ou `"t-1"` para o do ano
  anterior.

## Valor

Tibble com `firma`, `ano`, as colunas de `grupos`, `da_pareado`,
`firma_par` e `dif_roa` (ROA da firma menos o do par).

## Detalhes

Kothari, Leone e Wasley (2005) mostram que os modelos da família Jones
rejeitam com frequência excessiva a hipótese de ausência de
gerenciamento em amostras de desempenho extremo, e propõem duas
soluções: incluir o ROA na regressão
([`gr_kothari()`](https://alexsandroprado.site/mager/reference/gr_kothari.md))
ou parear cada firma com outra de desempenho semelhante. O pareamento
não impõe forma linear à relação entre desempenho e accruals e remove o
componente comum às duas firmas.

O par é escolhido entre as firmas do mesmo grupo com accrual
discricionário e ROA disponíveis, com reposição (uma firma pode servir
de par a várias). Em caso de empate, vale a de menor ROA. Como a
diferença de duas medidas acumula o erro de ambas, a medida pareada é
mais ruidosa e, em geral, tem menos poder; diferentemente dos resíduos,
sua média por grupo não é zero por construção.

## Referências

Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance
matched discretionary accrual measures. *Journal of Accounting and
Economics*, 39(1), 163-197.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
jm <- gr_jones_modificado(prep)
head(gr_pareamento_desempenho(jm, prep))
#> # A tibble: 6 × 6
#>   firma   ano setor   da_pareado firma_par    dif_roa
#>   <int> <int> <chr>        <dbl>     <int>      <dbl>
#> 1     1  2015 Setor A    0.0106         77  0.00115  
#> 2     1  2016 Setor A    0.0162         61  0.00370  
#> 3     1  2017 Setor A   -0.0455         49  0.00326  
#> 4     1  2018 Setor A    0.0945         53 -0.000146 
#> 5     1  2019 Setor A    0.00950        17 -0.00301  
#> 6     1  2020 Setor A   -0.0151         61  0.0000838
```
