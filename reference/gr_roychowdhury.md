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
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

## Valor

Tibble com `firma`, `ano`, `setor`, `ab_prod`, `ab_desp`, `ab_cfo`,
`rem`, `rem_cfo_desp` e `rem_padronizado`.

## Detalhes

Roychowdhury (2006) identifica três formas de manipular o resultado
pelas decisões operacionais: descontos e condições de crédito que
antecipam vendas (fluxo de caixa operacional anormalmente baixo),
produção acima do necessário para diluir os custos fixos (custos de
produção anormalmente altos) e corte de despesas discricionárias
(despesas anormalmente baixas). Os resíduos são `ab_prod`, `ab_desp` e
`ab_cfo`. Há três medidas agregadas, todas com valores maiores para
decisões operacionais que aumentam o resultado:

- `rem`: `ab_prod` menos `ab_desp`, como em Zang (2012) e Paulo e Mota
  (2019). O fluxo de caixa anormal fica de fora porque os efeitos sobre
  ele têm sinais opostos (descontos e superprodução reduzem o caixa, o
  corte de despesas o aumenta);

- `rem_cfo_desp`: menos a soma de `ab_cfo` e `ab_desp`, combinação usada
  em estudos que seguem Cohen e Zarowin (2010). Por não somar produção e
  caixa, evita contar duas vezes a superprodução, que eleva os custos e
  reduz o caixa;

- `rem_padronizado`: soma dos três componentes padronizados (média zero
  e desvio-padrão um nas firmas-ano com os três), com `ab_cfo` e
  `ab_desp` multiplicados por -1, como em Cohen, Dey e Lys (2008) e
  Cohen e Zarowin (2010). Está em desvios-padrão, e não em proporção do
  ativo, e depende da amostra usada na padronização.

Roychowdhury (2006) estima as regressões por setor e ano, com pelo menos
15 observações; as despesas discricionárias incluem, além das despesas
de vendas, gerais e administrativas, pesquisa e desenvolvimento e
propaganda, que a DFP não separa.

## Referências

Cohen, D. A., Dey, A., & Lys, T. Z. (2008). Real and accrual-based
earnings management in the pre- and post-Sarbanes-Oxley periods. *The
Accounting Review*, 83(3), 757-787.

Cohen, D. A., & Zarowin, P. (2010). Accrual-based and real earnings
management activities around seasoned equity offerings. *Journal of
Accounting and Economics*, 50(1), 2-19.

Paulo, E., & Mota, R. H. G. (2019). Ciclos econômicos e estratégias de
gerenciamento de resultados contábeis: um estudo nas companhias abertas
brasileiras. *Revista Contabilidade & Finanças*, 30(80), 216-233.

Roychowdhury, S. (2006). Earnings management through real activities
manipulation. *Journal of Accounting and Economics*, 42(3), 335-370.

Zang, A. Y. (2012). Evidence on the trade-off between real activities
manipulation and accrual-based earnings management. *The Accounting
Review*, 87(2), 675-703.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_roychowdhury(prep))
#> # A tibble: 6 × 9
#>   firma   ano setor ab_prod  ab_desp   ab_cfo   rem rem_cfo_desp rem_padronizado
#>   <int> <int> <chr>   <dbl>    <dbl>    <dbl> <dbl>        <dbl>           <dbl>
#> 1     1  2015 Seto…      NA  0.00641 -5.54e-2    NA      0.0490               NA
#> 2     5  2015 Seto…      NA  0.0156  -2.91e-3    NA     -0.0126               NA
#> 3     9  2015 Seto…      NA  0.0406  -6.20e-4    NA     -0.0400               NA
#> 4    13  2015 Seto…      NA -0.0398   1.13e-2    NA      0.0285               NA
#> 5    17  2015 Seto…      NA  0.0327  -3.60e-2    NA      0.00334              NA
#> 6    21  2015 Seto…      NA -0.0224   2.87e-2    NA     -0.00636              NA
```
