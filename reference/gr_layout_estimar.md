# Estima todos os modelos a partir do layout preenchido

Lê as abas `empresas` e `bancos` do layout
([`gr_layout_modelo()`](https://alexsandroprado.site/mager/reference/gr_layout_modelo.md))
e estima, respectivamente, todos os modelos de accruals
([`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md))
e o modelo de PCLD discricionária
([`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md)).
Abas vazias são ignoradas.

## Uso

``` r
gr_layout_estimar(
  arquivo,
  arquivo_saida = NULL,
  exigir_receita_positiva = TRUE,
  winsorizar = 0.01,
  n_min = 10,
  f_min = 10,
  cd_min = 7.03,
  criterio_iv = c("ambos", "cragg_donald", "f_individual"),
  n_min_paulo = 30,
  pcld_positiva = FALSE,
  carteira_min = 0.05,
  decimal = NULL
)
```

## Argumentos

- arquivo:

  Layout preenchido (`.xlsx`) ou CSV com as colunas da aba `empresas`.

- arquivo_saida:

  Se informado, grava os resultados em Excel com
  [`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md).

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

- n_min_paulo:

  Mínimo de observações por setor no modelo de Paulo.

- pcld_positiva:

  Use `TRUE` se a PCLD estiver como valor positivo de despesa. Por
  padrão, segue o sinal da DRE (despesa negativa).

- carteira_min:

  Participação mínima da carteira no ativo (padrão 0,05).

- decimal:

  Separador decimal de células de texto (`","` ou `"."`). Com `NULL`
  (padrão), é detectado em cada coluna: em valores com ponto e vírgula
  ("1.234,56" ou "1,234.56"), o último separador é o decimal; só com
  vírgula, a vírgula é decimal; valores como "1.234.567" são lidos com
  ponto de milhar. Valores ambíguos como "123.456" são lidos com ponto
  de milhar em CSV separado por ";" (padrão do Excel em português) e com
  ponto decimal nos demais casos; nesses casos, informe `decimal`.

## Valor

Objeto da classe `gr_layout_resultado`: lista com `empresas`
(`gr_resultado` ou `NULL`) e `bancos` (`gr_dllp` ou `NULL`).

## Exemplos

``` r
arq <- tempfile(fileext = ".xlsx")
gr_layout_modelo(arq, exemplo = TRUE)
res <- gr_layout_estimar(arq)
#> Estimando os modelos de accruals (1320 linhas na aba 'empresas')...
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
#> Estimando o modelo de PCLD discricionária (275 linhas na aba 'bancos')...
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
#> 
#> Resultado de gr_dllp()
#> Observações: 250 | instituições: 25 
#> 
#>          termo estimativa erro_padrao        t      p_valor
#>    (Intercept) 0.01683936  0.00107267 15.69855 1.339224e-38
#>  dcarteira_esc 0.10418711  0.00329682 31.60231 3.909578e-87
#>   lucropre_esc 0.12894769  0.01216409 10.60068 9.325533e-22
#> 
#> (erros-padrão agrupados por instituição; efeitos de ano omitidos)
```
