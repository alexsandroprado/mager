# Modelo de Kang e Sivaramakrishnan (1995) por variáveis instrumentais

Estima por mínimos quadrados em dois estágios (2SLS), por grupo,
\$\$TA\_{it}/A\_{i,t-1} = b_0 + b_1 (1/A\_{i,t-1}) + b_2
\widehat{REC}\_{it}/A\_{i,t-1} + b_3 PPE\_{it}/A\_{i,t-1} + e\_{it}\$\$
em que \\\widehat{REC}\_{it} = REV\_{it} \times
(REC\_{i,t-1}/REV\_{i,t-1})\\ são as contas a receber previstas. Os
regressores são instrumentalizados por seus próprios valores de t-1. O
resíduo é `da_ks_iv`.

## Uso

``` r
gr_kang_siva(
  dados,
  grupos = c("setor", "ano"),
  n_min = 10,
  f_min = 10,
  cd_min = 7.03,
  criterio_iv = c("ambos", "cragg_donald", "f_individual"),
  winsorizar = 0.01,
  verbose = TRUE
)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

- f_min:

  F mínimo de primeiro estágio de cada regressor endógeno.

- cd_min:

  Valor mínimo da estatística de Cragg-Donald. O padrão, 7,03, é o valor
  crítico de Stock e Yogo (2005) para distorção máxima de 10%.

- criterio_iv:

  `"ambos"` (padrão), `"cragg_donald"` ou `"f_individual"`.

- winsorizar:

  Proporção de winsorização dos regressores do modelo.

- verbose:

  Se `TRUE`, informa quantos grupos foram descartados.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_ks_iv`, com o atributo
`"diagnostico"`: uma linha por grupo com observações suficientes, com
`n_iv`, `f_rec`, `f_ppe`, `cragg_donald`, `sw_rec`, `sw_ppe` e `aceito`.

## Detalhes

Nos modelos da família Jones, receita e imobilizado entram como
regressores contemporâneos, mas podem ser afetados pelo próprio
gerenciamento (por exemplo, a antecipação de receitas infla \\\Delta
REV\\ no mesmo período em que se medem os accruals). Há endogeneidade, e
o MQO é viesado. Kang e Sivaramakrishnan (1995) propõem instrumentalizar
os regressores com valores defasados, não afetados pela manipulação
corrente.

Esta é uma versão simplificada: o artigo original também modela despesas
e depreciação previstas separadamente, e usa saldos de accruals como
variável dependente.

## Instrumentos fracos

O modelo tem dois regressores endógenos e dois instrumentos, de modo que
cada regressor precisa de variação exógena própria. O F de primeiro
estágio de cada regressor (regra de Staiger e Stock, 1997) mostra se os
instrumentos explicam cada um, mas não se os explicam separadamente: se
os valores previstos dos dois regressores andam juntos, os dois F podem
ser altos e a identificação continuar fraca. A estatística de Cragg e
Donald (1993), menor autovalor da versão em matriz do F de primeiro
estágio, mede a direção mais fraca e é comparada aos valores críticos de
Stock e Yogo (2005): com 2 regressores endógenos e 2 instrumentos, 7,03
corresponde a uma distorção máxima de 10% no tamanho de um teste de Wald
a 5% (4,58, 3,95 e 3,63 correspondem a 15%, 20% e 25%).

Pelo critério padrão (`criterio_iv = "ambos"`), o grupo só é estimado se
o F de cada regressor for de pelo menos `f_min` e a estatística de
Cragg-Donald for de pelo menos `cd_min`; os demais recebem `NA`. Com
`"cragg_donald"`, vale só a segunda condição (que pode aceitar grupos
com F individual entre `cd_min` e `f_min`, pois a estatística de
Cragg-Donald nunca supera o menor F individual); com `"f_individual"`,
só a primeira, que era a regra das versões anteriores. Os F condicionais
de Sanderson e Windmeijer (2016), que indicam qual regressor está
fracamente identificado, são calculados para diagnóstico. Todas as
estatísticas supõem erros homocedásticos.

O diagnóstico de cada grupo fica no atributo `"diagnostico"` do
resultado (e em `$diagnostico_ks` de
[`gr_estimar_todos()`](https://alexsandroprado.github.io/mager/reference/gr_estimar_todos.md)).
Além disso, o instrumento das contas a receber previstas depende de
dados de t-2, de modo que o modelo começa um ano depois dos demais. Por
isso, costuma cobrir uma parte menor da amostra e é mais adequado como
teste de robustez.

## Referências

Cragg, J. G., & Donald, S. G. (1993). Testing identifiability and
specification in instrumental variable models. *Econometric Theory*,
9(2), 222-240.

Kang, S.-H., & Sivaramakrishnan, K. (1995). Issues in testing earnings
management and an instrumental variable approach. *Journal of Accounting
Research*, 33(2), 353-367.

Sanderson, E., & Windmeijer, F. (2016). A weak instrument F-test in
linear IV models with multiple endogenous variables. *Journal of
Econometrics*, 190(2), 212-221.

Staiger, D., & Stock, J. H. (1997). Instrumental variables regression
with weak instruments. *Econometrica*, 65(3), 557-586.

Stock, J. H., & Yogo, M. (2005). Testing for weak instruments in linear
IV regression. In D. W. K. Andrews & J. H. Stock (Eds.), *Identification
and Inference for Econometric Models* (pp. 80-108). Cambridge University
Press.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
ks <- gr_kang_siva(prep)
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
head(ks)
#> # A tibble: 6 × 4
#>   firma   ano setor   da_ks_iv
#>   <int> <int> <chr>      <dbl>
#> 1     1  2016 Setor A  0.0209 
#> 2     5  2016 Setor A  0.0355 
#> 3     9  2016 Setor A -0.0340 
#> 4    13  2016 Setor A  0.00243
#> 5    17  2016 Setor A  0.0192 
#> 6    21  2016 Setor A -0.0137 
attr(ks, "diagnostico")
#> # A tibble: 36 × 9
#>    setor     ano  n_iv f_rec f_ppe cragg_donald sw_rec sw_ppe aceito
#>    <chr>   <int> <int> <dbl> <dbl>        <dbl>  <dbl>  <dbl> <lgl> 
#>  1 Setor A  2016    30  30.7 140.          21.1   44.7   103. TRUE  
#>  2 Setor A  2017    30  19.8 193.          16.1   33.7   143. TRUE  
#>  3 Setor A  2018    30  28.9 112.          22.5   49.6   138. TRUE  
#>  4 Setor A  2019    30  33.9 153.          28.6   61.5   209. TRUE  
#>  5 Setor A  2020    30  33.7 202.          28.7   60.6   240. TRUE  
#>  6 Setor A  2021    30  63.0 146.          38.4   93.6   162. TRUE  
#>  7 Setor A  2022    30  28.6 140.          24.6   53.3   206. TRUE  
#>  8 Setor A  2023    30  23.0 136.          19.3   41.4   163. TRUE  
#>  9 Setor A  2024    30  28.6  90.1         23.6   53.0   145. TRUE  
#> 10 Setor B  2016    30  39.1 101.          34.9   82.2   230. TRUE  
#> # ℹ 26 more rows
```
