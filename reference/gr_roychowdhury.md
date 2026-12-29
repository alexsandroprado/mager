# Atividades reais anormais (Roychowdhury, 2006)

Estima, por grupo (por padrão, setor-ano), os níveis normais dos custos
de produção, das despesas com vendas, gerais e administrativas e do
fluxo de caixa operacional, e devolve os resíduos como medidas de
gerenciamento por atividades reais: \$\$PROD\_{it}/A\_{i,t-1} = a_0 +
a_1 (1/A\_{i,t-1}) + b_1 S\_{it}/A\_{i,t-1} + b_2 \Delta
S\_{it}/A\_{i,t-1} + b_3 \Delta S\_{i,t-1}/A\_{i,t-1} + e\_{it}\$\$
\$\$DESP\_{it}/A\_{i,t-1} = a_0 + a_1 (1/A\_{i,t-1}) + b_1
S\_{i,t-1}/A\_{i,t-1} + e\_{it}\$\$ \$\$CFO\_{it}/A\_{i,t-1} = a_0 + a_1
(1/A\_{i,t-1}) + b_1 S\_{it}/A\_{i,t-1} + b_2 \Delta
S\_{it}/A\_{i,t-1} + e\_{it}\$\$ em que \\S\\ é a receita líquida,
\\PROD\\ é o custo dos produtos vendidos mais a variação dos estoques
(circulantes e de longo prazo) e \\DESP\\ são as despesas com vendas,
gerais e administrativas.

## Uso

``` r
gr_roychowdhury(dados, grupos = c("setor", "ano"), n_min = 10)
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

Tibble com `firma`, `ano`, `setor`, `ab_prod`, `ab_desp`, `ab_cfo` e
`rem`.

## Detalhes

Roychowdhury (2006) identifica três formas de manipular o resultado
pelas decisões operacionais: descontos e condições de crédito que
antecipam vendas (fluxo de caixa operacional anormalmente baixo),
produção acima do necessário para diluir os custos fixos (custos de
produção anormalmente altos) e corte de despesas discricionárias
(despesas anormalmente baixas). Os resíduos são `ab_prod`, `ab_desp` e
`ab_cfo`. A medida agregada `rem` segue Paulo e Mota (2019): `ab_prod`
menos `ab_desp`, de modo que valores maiores indicam decisões
operacionais que aumentam o resultado. O fluxo de caixa anormal fica de
fora da medida agregada porque os efeitos sobre ele têm sinais opostos
(descontos e superprodução reduzem o caixa, o corte de despesas o
aumenta).

Roychowdhury (2006) estima as regressões por setor e ano, com pelo menos
15 observações; as despesas discricionárias incluem, além das despesas
de vendas, gerais e administrativas, pesquisa e desenvolvimento e
propaganda, que a DFP não separa.

## Referências

Paulo, E., & Mota, R. H. G. (2019). Ciclos econômicos e estratégias de
gerenciamento de resultados contábeis: um estudo nas companhias abertas
brasileiras. *Revista Contabilidade & Finanças*, 30(80), 216-233.

Roychowdhury, S. (2006). Earnings management through real activities
manipulation. *Journal of Accounting and Economics*, 42(3), 335-370.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_roychowdhury(prep))
#> # A tibble: 6 × 7
#>   firma   ano setor   ab_prod  ab_desp    ab_cfo   rem
#>   <int> <int> <chr>     <dbl>    <dbl>     <dbl> <dbl>
#> 1     1  2015 Setor A      NA  0.00641 -0.0554      NA
#> 2     5  2015 Setor A      NA  0.0156  -0.00291     NA
#> 3     9  2015 Setor A      NA  0.0406  -0.000620    NA
#> 4    13  2015 Setor A      NA -0.0398   0.0113      NA
#> 5    17  2015 Setor A      NA  0.0327  -0.0360      NA
#> 6    21  2015 Setor A      NA -0.0224   0.0287      NA
```
