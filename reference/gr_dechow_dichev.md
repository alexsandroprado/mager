# Modelo de Dechow e Dichev (2002)

Estima, por grupo (por padrão, setor, empilhando os anos), \$\$\Delta
WC\_{it} = b_0 + b_1 CFO\_{i,t-1} + b_2 CFO\_{it} + b_3 CFO\_{i,t+1} +
e\_{it}\$\$ com todas as variáveis divididas pelo ativo médio de t, e
devolve o resíduo (`residuo_dd`). A qualidade dos accruals de cada firma
é o desvio-padrão desses resíduos ao longo do tempo
([`gr_qualidade_accruals()`](https://alexsandroprado.github.io/mager/reference/gr_qualidade_accruals.md)).

## Uso

``` r
gr_dechow_dichev(dados, grupos = "setor", n_min = 10)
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

Tibble com `firma`, `ano`, `setor` e `residuo_dd`.

## Detalhes

Accruals de capital de giro antecipam ou diferem fluxos de caixa que se
realizam em até um ano. Quanto maior a parcela dos accruals não
explicada pelos fluxos de caixa passados, presentes e futuros, maior o
erro de estimação (intencional ou não) e pior a qualidade dos accruals.
A teoria prevê coeficientes positivos para CFO(t-1) e CFO(t+1) e
negativo para CFO(t). O modelo é definido para accruals de capital de
giro, e não para accruals totais. O CFO de t+1 exige o ano seguinte ao
último ano de interesse.

## Agrupamento

Dechow e Dichev (2002) estimam o modelo por firma, em séries temporais
de pelo menos oito anos. Francis et al. (2005) estimam a versão com os
regressores de McNichols (2002) por setor e ano e medem a qualidade dos
accruals pelo desvio-padrão dos resíduos em janelas móveis de cinco
anos. O padrão do pacote (`grupos = "setor"`, anos empilhados) é uma
adaptação às amostras brasileiras, com séries curtas e muitos
setores-ano com menos de dez firmas: com os dados da DFP de 2014 a 2025,
o empilhamento estima o resíduo para 3.269 das 3.272 firmas-ano
elegíveis (AQ para 419 firmas), contra 2.715 (AQ para 361 firmas) com
`grupos = c("setor", "ano")`. Para reproduzir Francis et al. (2005), use
[`gr_mcnichols()`](https://alexsandroprado.github.io/mager/reference/gr_mcnichols.md)
com `grupos = c("setor", "ano")` e
[`gr_qualidade_accruals()`](https://alexsandroprado.github.io/mager/reference/gr_qualidade_accruals.md)
com `janela = 5` e `coluna = "da_mcnichols"`.

## Referências

Dechow, P. M., & Dichev, I. D. (2002). The quality of accruals and
earnings: The role of accrual estimation errors. *The Accounting
Review*, 77(s-1), 35-59.

Francis, J., LaFond, R., Olsson, P., & Schipper, K. (2005). The market
pricing of accruals quality. *Journal of Accounting and Economics*,
39(2), 295-327.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
dd <- gr_dechow_dichev(prep)
head(gr_qualidade_accruals(dd))
#> # A tibble: 6 × 3
#>   firma  aq_dd n_obs
#>   <int>  <dbl> <int>
#> 1    53 0.0486     9
#> 2    68 0.0484     9
#> 3    83 0.0439     9
#> 4    32 0.0418     9
#> 5    37 0.0416     9
#> 6    87 0.0415     9
```
