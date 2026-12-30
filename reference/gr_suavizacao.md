# Medidas de suavização e de discricionariedade de Leuz, Nanda e Wysocki (2003)

Calcula as medidas de gerenciamento de resultados de Leuz, Nanda e
Wysocki (2003), por firma ou por grupo de firmas:

- `em1`: desvio-padrão do lucro dividido pelo desvio-padrão do fluxo de
  caixa operacional, ambos sobre o ativo de t-1. Valores menores indicam
  lucros mais suaves que o caixa;

- `em2`: correlação de Spearman entre a variação dos accruals totais e a
  do fluxo de caixa operacional, ambas sobre o ativo de t-1. Valores
  mais negativos indicam que os accruals compensam as oscilações do
  caixa;

- `em3`: mediana da razão entre o valor absoluto dos accruals totais e o
  do fluxo de caixa operacional. Valores maiores indicam maior
  discricionariedade;

- `em4` (só por grupo): número de pequenos lucros dividido pelo de
  pequenos prejuízos, com o lucro líquido sobre o ativo de t-1 entre 0 e
  `limite` e entre `-limite` e 0, respectivamente.

## Uso

``` r
gr_suavizacao(
  dados,
  nivel = c("firma", "grupo"),
  grupos = "setor",
  n_min_anos = 5,
  janela = NULL,
  n_min = 10,
  limite = 0.01
)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  ou resultado de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md).

- nivel:

  `"firma"` (padrão) ou `"grupo"`.

- grupos:

  Com `nivel = "grupo"`, colunas que definem os grupos.

- n_min_anos:

  Mínimo de anos por firma (ou por janela) para `em1`, `em2` e `em3` no
  nível da firma e para entrar na mediana de `em1` no nível do grupo.

- janela:

  `NULL` (padrão) ou o número de anos da janela móvel, no nível da
  firma.

- n_min:

  Mínimo de firmas-ano por grupo, no nível do grupo.

- limite:

  Limite dos pequenos lucros e prejuízos, em proporção do ativo de t-1.

## Valor

No nível da firma, tibble com `firma` (e `ano`, com `janela`), `n_obs`,
`em1`, `em2` e `em3`. No nível do grupo, tibble com as colunas de
`grupos`, `n_firmas`, `n_obs`, `em1` a `em4` e `em_agregado`.

## Detalhes

Leuz, Nanda e Wysocki (2003) calculam as medidas por país: `em1` é a
mediana das razões de cada firma, `em2` é a correlação no conjunto das
firmas-ano e `em3`, a mediana das razões de cada firma-ano. Com
`nivel = "grupo"`, a função reproduz esse cálculo para cada grupo (por
exemplo, setor ou ano) e acrescenta `em_agregado`, a média das posições
do grupo nas quatro medidas, com `em1` e `em2` multiplicadas por -1, de
modo que valores maiores indicam mais gerenciamento. Como `em1` usa a
série temporal de cada firma dentro do grupo, ela (e, com ela,
`em_agregado`) fica sem valor em grupos que incluem o ano. Com
`nivel = "firma"`, a função calcula `em1`, `em2` e `em3` com os anos de
cada firma, para uso como variável em pesquisas no nível da firma; com
`janela`, uma medida por firma e ano, com os anos t-janela+1 a t.

Diferenças em relação ao artigo: o lucro é o lucro líquido (e não o
lucro operacional), e os accruals e o fluxo de caixa vêm da demonstração
dos fluxos de caixa, e não do balanço. Os accruals totais incluem,
portanto, a depreciação e os itens não operacionais.

## Referências

Leuz, C., Nanda, D., & Wysocki, P. D. (2003). Earnings management and
investor protection: An international comparison. *Journal of Financial
Economics*, 69(3), 505-527.

## Veja também

[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md),
para o teste formal de descontinuidade em torno do lucro zero.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_suavizacao(prep))
#> # A tibble: 6 × 5
#>   firma n_obs   em1     em2   em3
#>   <int> <int> <dbl>   <dbl> <dbl>
#> 1     1    10 0.763 -0.442  0.458
#> 2     2    10 1.28   0.0788 0.316
#> 3     3    10 1.61   0.382  0.202
#> 4     4    10 1.35   0.0909 0.207
#> 5     5    10 1.43   0.212  0.625
#> 6     6    10 1.13  -0.370  0.537
gr_suavizacao(prep, nivel = "grupo", grupos = "setor")
#> # A tibble: 4 × 8
#>   setor   n_firmas n_obs   em1    em2   em3    em4 em_agregado
#>   <chr>      <int> <int> <dbl>  <dbl> <dbl>  <dbl>       <dbl>
#> 1 Setor D       30   300  1.17 -0.307 0.300 10            3.25
#> 2 Setor B       30   300  1.22 -0.252 0.337  4            2.75
#> 3 Setor C       30   300  1.17 -0.192 0.309  0.222        2.25
#> 4 Setor A       30   300  1.19 -0.194 0.293  1.12         1.75
```
