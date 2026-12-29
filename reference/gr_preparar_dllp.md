# Prepara as variáveis do modelo de PCLD discricionária

Calcula as variáveis do modelo de
[`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md)
a partir de um painel de instituições financeiras (formato de
[`cvm_painel_financeiras()`](https://alexsandroprado.github.io/mager/reference/cvm_painel_financeiras.md)
ou da aba `bancos` do layout).

## Usage

``` r
gr_preparar_dllp(
  dados,
  pcld_positiva = FALSE,
  carteira_min = 0.05,
  winsorizar = 0.01
)
```

## Arguments

- dados:

  Painel com `firma`, `ano`, `ativo_total`, `carteira_credito`, `pcld` e
  `lucro_liquido` (opcionais: `fonte` e `carteira_liquida`).

- pcld_positiva:

  Use `TRUE` se a PCLD estiver como valor positivo de despesa. Por
  padrão, segue o sinal da DRE (despesa negativa).

- carteira_min:

  Participação mínima da carteira no ativo (padrão 0,05).

- winsorizar:

  Proporção para winsorização em cada cauda (padrão 0,01); use 0 para
  não winsorizar.

## Value

Tibble com as variáveis do modelo.

## Details

Mantém só instituições com carteira de crédito de pelo menos
`carteira_min` do ativo em t e em t-1. A carteira de t-1 é o denominador
do modelo; quando a busca por descrição captura uma linha residual em
vez da carteira, o denominador quase nulo gera pontos extremos que
podem, sozinhos, mudar os resultados.

O lucro antes da PCLD é o lucro líquido (depois dos tributos) somado à
despesa de PCLD. A literatura costuma usar o lucro antes dos tributos e
da provisão; como a PCLD é dedutível, a soma mistura um valor depois dos
tributos com outro antes deles, o que pode afetar a magnitude do
coeficiente do lucro.

Quando o painel tem a coluna `carteira_liquida` (`TRUE` se a carteira
está líquida da provisão), a variação da carteira não é calculada no ano
em que essa base muda, como já ocorre quando `fonte` muda entre
consolidado e individual.

## Examples

``` r
b <- gr_dados_exemplo("bancos")
prep <- gr_preparar_dllp(b)
```
