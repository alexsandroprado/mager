# Modelo de Pae (2005)

Acrescenta ao modelo de Jones o fluxo de caixa operacional de t e de t-1
e os accruals totais de t-1 e estima, por grupo (por padrão, setor-ano),
\$\$TA\_{it}/A\_{i,t-1} = a_0 + a_1 (1/A\_{i,t-1}) + a_2 \Delta
REV\_{it}/A\_{i,t-1} + a_3 PPE\_{it}/A\_{i,t-1} + a_4
CFO\_{it}/A\_{i,t-1} + a_5 CFO\_{i,t-1}/A\_{i,t-1} + a_6
TA\_{i,t-1}/A\_{i,t-1} + e\_{it}\$\$ O resíduo é o accrual
discricionário (`da_pae`).

## Uso

``` r
gr_pae(dados, grupos = c("setor", "ano"), n_min = 10, intercepto = TRUE)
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

Tibble com `firma`, `ano`, `setor` e `da_pae`.

## Detalhes

Pae (2005) incorpora três propriedades dos accruals: (i) a relação
negativa com o fluxo de caixa do próprio ano, que os accruals suavizam;
(ii) a relação positiva com o fluxo de caixa de t-1, pois accruals
negativos de t-1 se convertem em caixa em t; e (iii) a reversão dos
accruals de t-1. Pae (2005) mostra que os fluxos de caixa aumentam o
poder explicativo e preditivo do modelo de Jones, ao passo que os
accruals de t-1 pouco acrescentam.

Como os accruals totais são o lucro menos o CFO, controlar o CFO de t
reduz o viés das amostras com fluxo de caixa extremo, que os modelos da
família Jones tendem a classificar como gerenciadoras. Em contrapartida,
como a variação do lucro permanece nos resíduos, as amostras de ROA
extremo passam a ser classificadas como gerenciadoras, o que também
ocorre nos modelos de Kasznik (1999) e de Ball e Shivakumar (2006); ver
os testes de especificação da vinheta e
[`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md).
Os valores de t-1 também são divididos pelo ativo de t-1, como em Pae
(2005).

## Referências

Pae, J. (2005). Expected accrual models: The impact of operating cash
flows and reversals of accruals. *Review of Quantitative Finance and
Accounting*, 24(1), 5-22.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_pae(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor     da_pae
#>   <int> <int> <chr>      <dbl>
#> 1     1  2015 Setor A -0.0132 
#> 2     5  2015 Setor A -0.0171 
#> 3     9  2015 Setor A  0.0407 
#> 4    13  2015 Setor A -0.0381 
#> 5    17  2015 Setor A -0.00877
#> 6    21  2015 Setor A  0.0725 
```
