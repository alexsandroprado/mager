# Teste de reversão dos accruals (Dechow, Hutton, Kim e Sloan, 2012)

Testa se há gerenciamento nos anos indicados em `evento` explorando a
reversão dos accruals nos anos seguintes. Estima, na amostra agrupada,
\$\$TA\_{it}/A\_{i,t-1} = a + b\\PART\_{it} + c\\PART^{R1}\_{it} +
d\\PART^{R2}\_{it} + \text{regressores de Jones} + e\_{it}\$\$ em que
\\PART = 1\\ no ano em que se supõe o gerenciamento e \\PART^{R1}\\ e
\\PART^{R2}\\ valem 1 no primeiro e no segundo ano seguintes, e testa
\\b - (c + d) = 0\\.

## Uso

``` r
gr_teste_reversao(
  dados,
  evento,
  reversao = 2,
  controles = c("jones", "jones_modificado", "kothari", "nenhum"),
  efeitos = c("setor", "ano"),
  alternativa = c("maior", "menor")
)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  (ou resultado de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md),
  cujo painel é `res$dados`), com a coluna `evento`.

- evento:

  Nome da coluna (lógica ou 0/1) que indica as firmas-ano em que se
  supõe o gerenciamento. Valores ausentes contam como sem evento.

- reversao:

  Número de anos de reversão (1 ou 2).

- controles:

  Regressores: `"jones"` (padrão), `"jones_modificado"` (variação da
  receita menos a das contas a receber), `"kothari"` (Jones com o ROA
  de t) ou `"nenhum"`.

- efeitos:

  Colunas com efeitos fixos (padrão: setor e ano); use
  [`character()`](https://rdrr.io/r/base/character.html) para nenhum.

- alternativa:

  `"maior"` para gerenciamento que aumenta o lucro (\\b - (c + d) \>
  0\\) ou `"menor"` para o que o reduz.

## Valor

Objeto da classe `gr_reversao`: lista com `teste` (coeficientes do ano
do evento e dos anos de reversão, com p-valores bicaudais, e a
combinação \\b - (c + d)\\, com p-valor unicaudal na direção de
`alternativa`), `modelo`, `vcov` e `n` (observações, firmas e firmas-ano
com evento).

## Detalhes

Se os accruals foram inflados no ano do evento, devem reverter nos anos
seguintes: espera-se \\b \> 0\\ e \\c, d \< 0\\, de modo que \\b - (c +
d) \> 0\\. Dechow et al. (2012) mostram que incorporar a reversão
aumenta o poder do teste e reduz o erro de especificação, porque as
variáveis omitidas correlacionadas com `evento` tendem a afetar os
accruals no mesmo sentido no ano do evento e nos seguintes, ao passo que
o gerenciamento os afeta em sentidos opostos. Os autores aplicam o teste
a dados anuais.

Como em Dechow et al. (2012), a variável dependente são os accruals
totais (e não os discricionários), e os regressores do modelo escolhido
entram na mesma regressão, com efeitos fixos de setor e de ano. As
firmas-ano dos primeiros `reversao` anos da amostra ficam de fora, pois
não se sabe se houve evento nos anos anteriores a elas; os eventos
desses anos continuam definindo as reversões dos anos seguintes. Os
erros-padrão são agrupados por firma (HC1), e os p-valores usam a
distribuição t com G - 1 graus de liberdade, em que G é o número de
firmas.

## Referências

Dechow, P. M., Hutton, A. P., Kim, J. H., & Sloan, R. G. (2012).
Detecting earnings management: A new approach. *Journal of Accounting
Research*, 50(2), 275-334.

## Veja também

[`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md)
para os accruals discricionários com os accruals de t-1 como regressor.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
# Evento hipotético: anos de 2018 das firmas com ROA acima da mediana
prep$evento <- prep$ano == 2018 & prep$roa > stats::median(prep$roa)
gr_teste_reversao(prep, "evento")
#> Teste de reversão dos accruals (Dechow et al., 2012)
#> Observações: 960 | firmas: 120 | firmas-ano com evento: 54 
#> 
#>                    termo estimativa erro_padrao       t p_valor
#>  b: ano do evento (PART)     0.0116      0.0046  2.5162  0.0132
#>    c: 1º ano de reversão    -0.0012      0.0048 -0.2476  0.8049
#>    d: 2º ano de reversão     0.0047      0.0049  0.9657  0.3361
#>              b - (c + d)     0.0081      0.0081  0.9950  0.1609
#> 
#> Indicadoras: p-valor bicaudal. Combinação: p-valor unicaudal (H1: > 0).
#> Erros-padrão agrupados por firma; regressores: jones; efeitos fixos de setor e ano.
```
