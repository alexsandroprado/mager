# Modelo de Kothari, Leone e Wasley (2005)

Acrescenta o retorno sobre o ativo (ROA) ao modelo de Jones e devolve o
resíduo como accrual discricionário (`da_kothari`).

## Uso

``` r
gr_kothari(dados, grupos = c("setor", "ano"), n_min = 10, roa = c("t", "t-1"))
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

- roa:

  `"t"` (padrão) para o ROA do ano ou `"t-1"` para o do ano anterior.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_kothari`.

## Detalhes

O desempenho operacional está correlacionado com os accruals por razões
econômicas, não discricionárias. Se a amostra de interesse tem
desempenho diferente da de controle, os modelos de Jones e Jones
Modificado tendem a rejeitar a hipótese nula de ausência de
gerenciamento com frequência excessiva. A solução linear de Kothari,
Leone e Wasley (2005) inclui o ROA como regressor; a alternativa é
parear cada firma com outra de ROA semelhante.

Como os accruals totais são o lucro menos o CFO, o ROA do próprio ano
contém o lucro que compõe a variável dependente, inclusive a parcela
discricionária: parte do ganho de R² é mecânica, e o modelo pode
absorver parte do gerenciamento. O ROA do ano anterior (`roa = "t-1"`,
lucro de t-1 sobre o ativo de t-2) evita esse componente, ao custo de
controlar pior o desempenho corrente.

## Referências

Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance
matched discretionary accrual measures. *Journal of Accounting and
Economics*, 39(1), 163-197.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_kothari(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_kothari
#>   <int> <int> <chr>        <dbl>
#> 1     1  2015 Setor A    0.00507
#> 2     5  2015 Setor A   -0.0239 
#> 3     9  2015 Setor A    0.0282 
#> 4    13  2015 Setor A   -0.0317 
#> 5    17  2015 Setor A    0.00558
#> 6    21  2015 Setor A    0.0308 
```
