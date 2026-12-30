# Estima todos os modelos de accruals discricionários

Prepara os dados (opcional) e estima Jones, Jones Modificado (também
pareado pelo desempenho), Kothari, Kang e Sivaramakrishnan (IV),
Kasznik, Pae, Ball e Shivakumar, Dechow et al. (2012), Dechow e Dichev,
McNichols, as atividades reais anormais de Roychowdhury, o modelo de
Paulo e as medidas de suavização de Leuz, Nanda e Wysocki (2003). Também
estima versões agrupadas (pooled) de nove modelos, com efeitos fixos de
setor e ano, para reportar os coeficientes com
[`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md).

## Uso

``` r
gr_estimar_todos(
  dados,
  preparar = TRUE,
  exigir_receita_positiva = TRUE,
  winsorizar = 0.01,
  n_min = 10,
  f_min = 10,
  cd_min = 7.03,
  criterio_iv = c("ambos", "cragg_donald", "f_individual"),
  n_min_anos_aq = 3,
  n_min_paulo = 30,
  n_min_anos_suavizacao = 5,
  verbose = TRUE
)
```

## Argumentos

- dados:

  Painel firma-ano (formato de
  [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
  ou do layout) ou, com `preparar = FALSE`, o resultado de
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md).

- preparar:

  Se `TRUE`, aplica
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  antes.

- exigir_receita_positiva:

  Se `TRUE` (padrão), mantém só firmas-ano com receita positiva em t e
  t-1. Os modelos da família Jones explicam os accruals pela receita;
  firmas inativas ou pré-operacionais geram razões extremas e não têm
  "accruals normais" a modelar.

- winsorizar:

  Proporção para winsorização em cada cauda (padrão 0,01); use 0 para
  não winsorizar.

- n_min:

  Número mínimo de observações completas por grupo em todos os modelos,
  exceto o de Paulo; vale também para as regressões de Roychowdhury por
  setor que fornecem os regressores do modelo de Paulo.

- f_min:

  F mínimo de primeiro estágio de cada regressor endógeno.

- cd_min:

  Valor mínimo da estatística de Cragg-Donald. O padrão, 7,03, é o valor
  crítico de Stock e Yogo (2005) para distorção máxima de 10%.

- criterio_iv:

  `"ambos"` (padrão), `"cragg_donald"` ou `"f_individual"`.

- n_min_anos_aq:

  Mínimo de anos por firma para a qualidade dos accruals.

- n_min_paulo:

  Mínimo de observações por setor no modelo de Paulo.

- n_min_anos_suavizacao:

  Mínimo de anos por firma para as medidas de suavização.

- verbose:

  Se `TRUE`, informa quantos grupos foram descartados.

## Valor

Objeto da classe `gr_resultado`, uma lista com:

- `dados`: painel preparado;

- `da`: accruals discricionários por firma-ano (`da_jones`,
  `da_jones_mod`, `da_pareado`, `da_kothari`, `da_ks_iv`, `da_kasznik`,
  `da_pae`, `da_ball_shivakumar`, `da_dhks`, `da_mcnichols`,
  `da_paulo`), resíduo de Dechow-Dichev (`residuo_dd`) e atividades
  reais anormais (`ab_prod`, `ab_desp`, `ab_cfo`, `rem`, `rem_cfo_desp`
  e `rem_padronizado`; ver
  [`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md));

- `aq`: qualidade dos accruals por firma (para a medida por firma-ano em
  janela móvel, use `gr_qualidade_accruals(res$da, janela = 5)`);

- `suavizacao`: medidas de Leuz, Nanda e Wysocki (2003) por firma (ver
  [`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md));

- `modelos` e `vcov`: modelos agrupados e matrizes de covariância
  agrupadas por firma, usados por
  [`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md);

- `diagnostico_ks`: diagnóstico de instrumentos fracos de cada grupo do
  modelo de Kang e Sivaramakrishnan (F de cada regressor, Cragg-Donald,
  Sanderson-Windmeijer e se o grupo foi aceito).

## Detalhes

Os accruals discricionários usados na análise vêm das regressões por
grupo (setor-ano nos modelos da família Jones, nos que controlam o fluxo
de caixa e nos de Roychowdhury; setor nos de Dechow-Dichev, McNichols e
Paulo, cujos regressores de Roychowdhury também são estimados por setor,
como em Mota, 2018). O Jones Modificado pareado subtrai o accrual da
firma do mesmo setor-ano com o ROA de t mais próximo
([`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md)).
As versões agrupadas servem só para relatório e diagnóstico.

## Veja também

[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md),
[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md)
e
[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
para a análise dos resultados;
[`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md)
para a tabela dos coeficientes.

## Exemplos

``` r
res <- gr_estimar_todos(gr_dados_exemplo())
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
res
#> Resultado de gr_estimar_todos()
#> Observações preparadas: 1200 | firmas: 120 | anos: 2015-2024 
#> 
#> Observações com accrual discricionário estimado:
#>           da_jones       da_jones_mod         da_pareado         da_kothari 
#>               1200               1200               1200               1200 
#>           da_ks_iv         da_kasznik             da_pae da_ball_shivakumar 
#>               1080               1200               1200               1200 
#>            da_dhks       da_mcnichols           da_paulo         residuo_dd 
#>               1080               1080               1080               1080 
#> 
#> Kang-Sivaramakrishnan: 36 de 36 grupos aceitos no teste de instrumentos fracos (ver $diagnostico_ks).
#> 
#> Atividades reais anormais (Roychowdhury): 1080 firmas-ano com ab_prod e ab_desp
#> 
#> Firmas com qualidade dos accruals (Dechow-Dichev): 120 
#> Firmas com medidas de suavização (Leuz et al., 2003): 120 
#> Use gr_tabela() para a tabela dos modelos e $da para os accruals.
head(res$da)
#> # A tibble: 6 × 21
#>   firma   ano setor    da_jones da_jones_mod da_pareado da_kothari da_ks_iv
#>   <int> <int> <chr>       <dbl>        <dbl>      <dbl>      <dbl>    <dbl>
#> 1     1  2015 Setor A -0.0144      -0.0123      0.0106    0.00507  NA      
#> 2     1  2016 Setor A  0.00661      0.00988     0.0162    0.0330    0.0209 
#> 3     1  2017 Setor A -0.0338      -0.0362     -0.0455   -0.0365   -0.0469 
#> 4     1  2018 Setor A  0.0153       0.0148      0.0945    0.0196   -0.00489
#> 5     1  2019 Setor A -0.000240    -0.000803    0.00950   0.000939 -0.0151 
#> 6     1  2020 Setor A -0.0206      -0.0271     -0.0151   -0.00415  -0.0410 
#> # ℹ 13 more variables: da_kasznik <dbl>, da_pae <dbl>,
#> #   da_ball_shivakumar <dbl>, da_dhks <dbl>, da_mcnichols <dbl>,
#> #   da_paulo <dbl>, residuo_dd <dbl>, ab_prod <dbl>, ab_desp <dbl>,
#> #   ab_cfo <dbl>, rem <dbl>, rem_cfo_desp <dbl>, rem_padronizado <dbl>
```
