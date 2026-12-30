# Descontinuidade na distribuição dos lucros

Verifica se há menos firmas-ano com pequenos prejuízos (ou pequenas
quedas do lucro) e mais com pequenos lucros do que se esperaria de uma
distribuição suave, com o teste de Burgstahler e Dichev (1997).

## Uso

``` r
gr_descontinuidade(
  x,
  variavel = "roa",
  largura = 0.01,
  corte = 0,
  limites = c(-0.1, 0.1),
  por = NULL,
  n_min = 100
)
```

## Argumentos

- x:

  Resultado de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md),
  painel de
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  ou painel firma-ano original (que é preparado com as opções padrão).

- variavel:

  Coluna analisada: `"roa"` (padrão; lucro líquido sobre o ativo de t-1,
  para prejuízos), `"dlucro_esc"` (variação do lucro sobre o ativo de
  t-1, para quedas do lucro) ou outra coluna numérica.

- largura:

  Largura dos intervalos (padrão 0,01). Com `NULL`, usa a regra de
  Degeorge, Patel e Zeckhauser (1999): duas vezes o intervalo
  interquartil dividido pela raiz cúbica de N.

- corte:

  Ponto em que se testa a descontinuidade.

- limites:

  Faixa mostrada na tabela de intervalos e no gráfico. Não altera o
  teste.

- por:

  Coluna que define grupos (por exemplo, `"setor"`), com um teste para
  cada um. Grupos com menos de `n_min` observações são omitidos.

- n_min:

  Número mínimo de observações por grupo.

## Valor

Objeto da classe `gr_descontinuidade`, uma lista com:

- `teste`: diferença padronizada e p-valor dos intervalos logo abaixo e
  logo acima do corte;

- `intervalos`: frequência observada e esperada de cada intervalo;

- `sensibilidade`: o teste com metade, uma vez e meia e o dobro da
  largura;

- `parametros`.

O histograma é feito com
[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md).

## Detalhes

A variável é dividida em intervalos de mesma largura, com um limite em
`corte`. Sob a hipótese de distribuição suave, a frequência esperada de
cada intervalo é a média das frequências dos dois vizinhos. A diferença
padronizada é \$\$z_i = \frac{n_i - (n\_{i-1} + n\_{i+1})/2}{\sqrt{N p_i
(1 - p_i) + \frac{1}{4} N (p\_{i-1} + p\_{i+1})(1 - p\_{i-1} -
p\_{i+1})}}\$\$ em que \\N\\ é o total de firmas-ano, inclusive as que
estão fora de `limites`, e \\p_i = n_i/N\\. O gerenciamento para evitar
prejuízos prevê diferença negativa no intervalo logo abaixo do corte e
positiva no logo acima; os p-valores são unicaudais nesses sentidos.
Valores iguais ao corte ficam no intervalo de cima.

Cuidados na leitura:

- os dois testes não são independentes, pois o intervalo de um entra na
  frequência esperada do outro;

- o teste supõe observações independentes, e a mesma firma aparece em
  vários anos;

- a fórmula original da variância ignora a covariância entre os
  intervalos vizinhos, o que a subestima um pouco;

- o resultado depende da largura dos intervalos (veja `sensibilidade`),
  e a frequência esperada é menos confiável perto do pico da
  distribuição;

- a descontinuidade é compatível com gerenciamento, mas não o prova: a
  escolha do deflator e a seleção da amostra também podem produzi-la
  (Durtschi e Easton, 2005).

## Referências

Burgstahler, D., & Dichev, I. (1997). Earnings management to avoid
earnings decreases and losses. *Journal of Accounting and Economics*,
24(1), 99-126.

Degeorge, F., Patel, J., & Zeckhauser, R. (1999). Earnings management to
exceed thresholds. *The Journal of Business*, 72(1), 1-33.

Durtschi, C., & Easton, P. (2005). Earnings management? The shapes of
the frequency distributions of earnings metrics are not evidence ipso
facto. *Journal of Accounting Research*, 43(4), 557-592.

## Veja também

[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
para o histograma;
[`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
para gravar as tabelas em Excel.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
d <- gr_descontinuidade(prep)
d
#> Teste de descontinuidade (Burgstahler e Dichev, 1997)
#> Variável: roa | corte: 0 | largura dos intervalos: 0,01
#> 
#>        intervalo observado esperado     z     p
#>  abaixo do corte        21     26,5 -0,95 0,170
#>   acima do corte        33     33,5 -0,07 0,529
#> 
#> Firmas-ano: 1.200 
#> Indício esperado: z negativo abaixo e positivo acima do corte (p-valores unicaudais).
#> Outras larguras em $sensibilidade; histograma com gr_grafico().
d$intervalos
#> # A tibble: 20 × 8
#>    grupo inicio   fim n_obs esperado diferenca erro_padrao       z
#>    <chr>  <dbl> <dbl> <int>    <dbl>     <dbl>       <dbl>   <dbl>
#>  1 Todas  -0.1  -0.09     0      0         0          0    NA     
#>  2 Todas  -0.09 -0.08     0      0         0          0    NA     
#>  3 Todas  -0.08 -0.07     0      0         0          0    NA     
#>  4 Todas  -0.07 -0.06     0      0         0          0    NA     
#>  5 Todas  -0.06 -0.05     0      0         0          0    NA     
#>  6 Todas  -0.05 -0.04     0     11       -11          2.32 -4.73  
#>  7 Todas  -0.04 -0.03    22      6        16          4.96  3.23  
#>  8 Todas  -0.03 -0.02    12     21        -9          4.69 -1.92  
#>  9 Todas  -0.02 -0.01    20     16.5       3.5        5.26  0.665 
#> 10 Todas  -0.01  0       21     26.5      -5.5        5.77 -0.953 
#> 11 Todas   0     0.01    33     33.5      -0.5        6.92 -0.0722
#> 12 Todas   0.01  0.02    46     43         3          8.01  0.374 
#> 13 Todas   0.02  0.03    53     55        -2          8.70 -0.230 
#> 14 Todas   0.03  0.04    64     68.5      -4.5        9.54 -0.472 
#> 15 Todas   0.04  0.05    84     77         7         10.6   0.662 
#> 16 Todas   0.05  0.06    90     92        -2         11.1  -0.181 
#> 17 Todas   0.06  0.07   100     97         3         11.5   0.261 
#> 18 Todas   0.07  0.08   104     95.5       8.5       11.6   0.731 
#> 19 Todas   0.08  0.09    91    100.       -9.5       11.2  -0.847 
#> 20 Todas   0.09  0.1     97     78.5      18.5       11.1   1.67  
```
