# Modelo de provisão discricionária para créditos de liquidação duvidosa

Estima, para instituições financeiras, \$\$PCLD\_{it}/C\_{i,t-1} = b_0 +
b_1 \Delta C\_{it}/C\_{i,t-1} + b_2 LAP\_{it}/C\_{i,t-1} + \text{efeitos
de ano} + e\_{it}\$\$ em que \\C\\ é a carteira de crédito e \\LAP\\ o
lucro antes da PCLD. O resíduo é a provisão discricionária (`dllp`).

## Uso

``` r
gr_dllp(
  dados,
  preparar = TRUE,
  pcld_positiva = FALSE,
  carteira_min = 0.05,
  winsorizar = 0.01,
  efeitos_ano = TRUE,
  n_min = 10
)
```

## Argumentos

- dados:

  Painel de instituições financeiras ou, com `preparar = FALSE`, o
  resultado de
  [`gr_preparar_dllp()`](https://alexsandroprado.site/mager/reference/gr_preparar_dllp.md).

- preparar:

  Se `TRUE`, aplica
  [`gr_preparar_dllp()`](https://alexsandroprado.site/mager/reference/gr_preparar_dllp.md)
  antes.

- pcld_positiva:

  Use `TRUE` se a PCLD estiver como valor positivo de despesa. Por
  padrão, segue o sinal da DRE (despesa negativa).

- carteira_min:

  Participação mínima da carteira no ativo (padrão 0,05).

- winsorizar:

  Proporção para winsorização em cada cauda (padrão 0,01); use 0 para
  não winsorizar.

- efeitos_ano:

  Se `TRUE`, inclui efeitos fixos de ano.

- n_min:

  Número mínimo de observações.

## Valor

Objeto da classe `gr_dllp`: lista com `dados` (incluindo `dllp`),
`modelo` e `vcov`.

## Detalhes

Em instituições financeiras, a principal conta sujeita ao julgamento
gerencial é a provisão para créditos de liquidação duvidosa, e não os
accruals de capital de giro dos modelos da família Jones. Resíduos
positivos indicam provisionamento acima do esperado para a carteira e o
lucro do ano; negativos, abaixo do esperado. Como o lucro antes da PCLD
é regressor, o resíduo não capta a suavização (é ortogonal a esse lucro
por construção): a suavização aparece no coeficiente do lucro antes da
PCLD, cujo valor positivo é o indício esperado.

A especificação original inclui créditos em atraso e baixas para
prejuízo, que não estão disponíveis de forma estruturada na DFP; podem
ser obtidos no IF.data do Banco Central. Os efeitos de ano controlam
choques macroeconômicos e mudanças de regime comuns a todas as
instituições. O modelo de perda esperada, porém, vale desde 2018 nas
demonstrações em IFRS (IFRS 9) e só desde 2025 nas elaboradas pelas
normas do Banco Central (Resolução CMN nº 4.966/2021); com os dois
padrões na amostra, os efeitos de ano não absorvem toda a mudança.
Erros-padrão são agrupados por instituição; com poucas instituições,
leia a significância com cautela.

## Referências

Beatty, A. L., Ke, B., & Petroni, K. R. (2002). Earnings management to
avoid earnings declines across publicly and privately held banks. *The
Accounting Review*, 77(3), 547-570.

Kanagaretnam, K., Lobo, G. J., & Mathieu, R. (2003). Managerial
incentives for income smoothing through bank loan loss provisions.
*Review of Quantitative Finance and Accounting*, 20(1), 63-80.

## Veja também

[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
e
[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
para a análise da provisão discricionária.

## Exemplos

``` r
res <- gr_dllp(gr_dados_exemplo("bancos"))
res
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
