# Dados simulados no formato do layout

Gera um painel simulado de empresas não financeiras ou de bancos, no
formato das abas do layout
([`gr_layout_modelo()`](https://alexsandroprado.github.io/mager/reference/gr_layout_modelo.md)).
Útil para testar as funções e entender o formato esperado. Os dados não
representam companhias reais.

## Usage

``` r
gr_dados_exemplo(
  tipo = c("empresas", "bancos"),
  n_firmas = NULL,
  anos = 2014:2024,
  n_setores = 4,
  semente = 2026
)
```

## Arguments

- tipo:

  `"empresas"` ou `"bancos"`.

- n_firmas:

  Número de firmas (ou de bancos).

- anos:

  Anos simulados.

- n_setores:

  Número de setores (só para empresas).

- semente:

  Semente aleatória, para reprodutibilidade.

## Value

Tibble no formato da aba correspondente do layout.

## Details

Nas empresas, os accruals totais são a variação do capital de giro
operacional menos a depreciação, mais um componente discricionário. Nos
bancos, a PCLD depende do crescimento da carteira e do lucro antes da
provisão (suavização).

## Examples

``` r
head(gr_dados_exemplo())
#> # A tibble: 6 × 21
#>   firma nome          ano setor   fonte ativo_total ativo_circulante      caixa
#>   <int> <chr>       <int> <chr>   <chr>       <dbl>            <dbl>      <dbl>
#> 1     1 Empresa 001  2014 Setor A con   1071358073.       406678024. 104870897.
#> 2     1 Empresa 001  2015 Setor A con   1019966016.       402861940.  99840337.
#> 3     1 Empresa 001  2016 Setor A con   1095365791.       447886573. 107220916.
#> 4     1 Empresa 001  2017 Setor A con   1151804647.       436841113. 112745486.
#> 5     1 Empresa 001  2018 Setor A con   1144129065.       425319192. 111994155.
#> 6     1 Empresa 001  2019 Setor A con    924903750.       373203562.  90535078.
#> # ℹ 13 more variables: aplicacoes_cp <dbl>, contas_receber <dbl>,
#> #   estoques <dbl>, imobilizado <dbl>, intangivel <dbl>,
#> #   passivo_circulante <dbl>, emprestimos_cp <dbl>, receita <dbl>,
#> #   custo_vendas <dbl>, despesas_vendas <dbl>, despesas_administrativas <dbl>,
#> #   lucro_liquido <dbl>, cfo <dbl>
head(gr_dados_exemplo("bancos"))
#> # A tibble: 6 × 8
#>   firma nome       ano fonte  ativo_total carteira_credito    pcld lucro_liquido
#>   <dbl> <chr>    <int> <chr>        <dbl>            <dbl>   <dbl>         <dbl>
#> 1  1001 Banco 01  2014 con   23134982911.      9543019670. -2.69e8    118426207.
#> 2  1001 Banco 01  2015 con   22756141528.      9334686082. -1.64e8    192988180.
#> 3  1001 Banco 01  2016 con   24602553215.     10505369478. -3.78e8    163648690.
#> 4  1001 Banco 01  2017 con   26157929021.     10777467788. -3.06e8    406717713.
#> 5  1001 Banco 01  2018 con   26593951113.     10567355368. -2.39e8    384330870.
#> 6  1001 Banco 01  2019 con   23102507794.      9734059569. -1.64e8     64742945.
```
