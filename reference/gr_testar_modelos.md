# Testes de especificação e de poder dos modelos de accruals

Avalia os modelos de accruals discricionários com o desenho de Dechow,
Sloan e Sweeney (1995), na versão de Kothari, Leone e Wasley (2005) para
modelos estimados em cross-section: em `n_rep` amostras de `n_amostra`
firmas-ano, testa se a média dos accruals discricionários é zero (teste
t unicaudal ao nível `alfa`).

## Uso

``` r
gr_testar_modelos(
  dados,
  modelos = names(rotulos_testes),
  n_amostra = 100,
  n_rep = 250,
  niveis = c(0.01, 0.02, 0.04, 0.1),
  alfa = 0.05,
  estratos = TRUE,
  vendas_prazo = 0.5,
  semente = NULL,
  preparar = TRUE,
  exigir_receita_positiva = TRUE,
  winsorizar = 0.01,
  n_min = 10,
  n_min_paulo = 30,
  verbose = TRUE
)
```

## Argumentos

- dados:

  Painel firma-ano (formato de
  [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
  ou do layout) ou, se `preparar = FALSE`, o resultado de
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md).

- modelos:

  Modelos a comparar: `"jones"`, `"jones_modificado"`,
  `"jones_mod_pareado"` (Jones Modificado pareado pelo ROA de t, ver
  [`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md)),
  `"kothari"` (ROA de t), `"kothari_t1"` (ROA de t-1), `"kasznik"`,
  `"pae"`, `"ball_shivakumar"`, `"dechow_2012"` (ver
  [`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md))
  e `"paulo"`.

- n_amostra:

  Firmas-ano por amostra.

- n_rep:

  Número de amostras em cada teste.

- niveis:

  Manipulação induzida no teste de poder, em proporção do ativo de t-1
  (negativos testam gerenciamento que reduz o lucro). `NULL` omite o
  teste de poder.

- alfa:

  Nível de significância dos testes t.

- estratos:

  Se `TRUE`, inclui as amostras dos quartis extremos no teste de
  especificação.

- vendas_prazo:

  Parcela da manipulação tratada como venda a prazo.

- semente:

  Semente aleatória, para reprodutibilidade, ou `NULL`.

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

- n_min_paulo:

  Mínimo de observações por setor no modelo de Paulo.

- verbose:

  Se `TRUE`, informa o andamento do teste de poder.

## Valor

Objeto da classe `gr_testes`: lista com `especificacao` (taxa de
rejeição da hipótese nula por amostra e modelo, contra as alternativas
de accruals positivos e negativos), `poder` (taxa de detecção por nível
de manipulação e modelo), `n_base` (firmas-ano da base comum) e
`parametros`.

## Detalhes

- **Especificação** (erro tipo I): amostras aleatórias e, se
  `estratos = TRUE`, amostras dos quartis inferior e superior de ROA,
  crescimento da receita, CFO e tamanho (ativo de t-1), formados em cada
  ano. Sem manipulação, um modelo bem especificado rejeita a hipótese
  nula em cerca de `alfa` das amostras; taxas maiores indicam que o
  modelo confunde a característica da amostra com gerenciamento.

- **Poder** (erro tipo II): soma-se manipulação artificial (`niveis`, em
  proporção do ativo de t-1) aos accruals totais das firmas-ano
  sorteadas, antes de estimar os modelos, e mede-se a frequência com que
  ela é detectada. A parcela `vendas_prazo` da manipulação é tratada
  como venda a prazo e somada à variação da receita e das contas a
  receber (e à receita, no modelo de Paulo), como em Kothari, Leone e
  Wasley (2005). Como a manipulação também aumenta o lucro, o ROA de t
  (e o seu quadrado) recebe o mesmo acréscimo; o fluxo de caixa
  operacional não muda, pois a manipulação é feita por accruals. No
  Jones Modificado pareado, o par é escolhido depois da manipulação,
  pelo ROA já alterado.

Todos os modelos são comparados na mesma base: as firmas-ano com accrual
discricionário em todos os modelos escolhidos. Ficam de fora o modelo de
Kang e Sivaramakrishnan, que cobre parte pequena da amostra, e o de
McNichols, cuja variável dependente são os accruals de capital de giro.

Cada repetição do teste de poder reestima os modelos: com os dados da
CVM de 2014 a 2025 e todos os modelos, cerca de 4 segundos por
repetição, ou pouco mais de uma hora com 250 repetições e quatro níveis.
Para uma avaliação rápida, use `n_rep` menor. Com `semente`, os
resultados são reprodutíveis, e cada nível de manipulação usa uma
semente própria, derivada de `semente` e do nível: acrescentar ou
retirar níveis não altera os resultados dos demais, e os níveis podem
ser rodados em sessões separadas.

Limitações: a manipulação não é revertida no ano seguinte. Como os
accruals totais são o lucro menos o CFO, as amostras de CFO extremo
tendem a rejeitar a hipótese nula nos modelos que não controlam o CFO, e
as de ROA extremo, nos que não controlam o desempenho (ver a seção de
resultados de referência da vinheta).

## Referências

Dechow, P. M., Sloan, R. G., & Sweeney, A. P. (1995). Detecting earnings
management. *The Accounting Review*, 70(2), 193-225.

Kothari, S. P., Leone, A. J., & Wasley, C. E. (2005). Performance
matched discretionary accrual measures. *Journal of Accounting and
Economics*, 39(1), 163-197.

## Veja também

[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
para a curva de poder e, com `tipo = "especificacao"`, o quadro das
taxas de rejeição.

## Exemplos

``` r
# \donttest{
# Poucas repetições, só para ilustrar; numa pesquisa, use o padrão
# (n_rep = 250) ou mais
tst <- gr_testar_modelos(gr_dados_exemplo(n_firmas = 80),
                         modelos = c("jones_modificado", "kothari"),
                         n_rep = 10, niveis = c(0.02, 0.10), semente = 1)
#> Poder: manipulação de 2% do ativo (10 amostras)...
#> Poder: manipulação de 10% do ativo (10 amostras)...
tst
#> Testes de especificação e de poder dos modelos de accruals
#> 10 amostras de 100 firmas-ano; base comum: 800 firmas-ano; teste t unicaudal a 5 %
#> 
#> Especificação: % de amostras sem manipulação que rejeitam DA = 0 (DA > 0 / DA < 0); o esperado é cerca de 5 %.
#>                               Jones Modificado Kothari (ROA t)
#> Aleatória                     30% / 0%         10% / 0%       
#> ROA: quartil inferior         0% / 100%        0% / 30%       
#> ROA: quartil superior         100% / 0%        0% / 10%       
#> Crescimento: quartil inferior 0% / 20%         0% / 0%        
#> Crescimento: quartil superior 100% / 0%        0% / 0%        
#> CFO: quartil inferior         90% / 0%         100% / 0%      
#> CFO: quartil superior         0% / 30%         0% / 100%      
#> Tamanho: quartil inferior     0% / 10%         0% / 10%       
#> Tamanho: quartil superior     20% / 0%         0% / 0%        
#> 
#> Poder: % de amostras em que a manipulação induzida é detectada.
#>              Jones Modificado Kothari (ROA t)
#> 2% do ativo  100%             100%           
#> 10% do ativo 100%             100%           
# }
```
