# Modelo de Paulo (2007)

Estima, por grupo (por padrão, setor, empilhando os anos), \$\$TA\_{it}
= a + b_1 R\_{it} + b_2 PPE\_{it} + b_3 Int\_{it} + b_4 E\_{it} + b_5
E\_{it}^2 + b_6 \Delta E\_{i,t-1} + b_7 D\Delta E\_{i,t-1} + b_8 \Delta
E\_{i,t-1} D\Delta E\_{i,t-1} + b_9 CFO\_{i,t-1} + b\_{10} TA\_{i,t-1} +
g_1 Ab\\Prod\_{it} + g_2 Ab\\Desp\_{it} + e\_{it}\$\$ e devolve o
resíduo como accrual discricionário (`da_paulo`). As variáveis de t são
divididas pelo ativo total de t-1 e as de t-1 (\\\Delta E\\, CFO e TA),
pelo ativo total de t-2.

## Uso

``` r
gr_paulo(
  dados,
  grupos = "setor",
  n_min = 30,
  roychowdhury = NULL,
  grupos_roychowdhury = "setor",
  n_min_roychowdhury = 10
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

- roychowdhury:

  Resultado de
  [`gr_roychowdhury()`](https://alexsandroprado.github.io/mager/reference/gr_roychowdhury.md)
  (com `firma`, `ano`, `ab_prod` e `ab_desp`) ou `NULL` para estimá-lo.

- grupos_roychowdhury, n_min_roychowdhury:

  Grupos e mínimo de observações de
  [`gr_roychowdhury()`](https://alexsandroprado.github.io/mager/reference/gr_roychowdhury.md),
  quando `roychowdhury = NULL` (padrão: por setor, com pelo menos dez
  observações).

## Valor

Tibble com `firma`, `ano`, `setor` e `da_paulo`.

## Detalhes

O modelo, proposto na tese de Paulo (2007) e aplicado em Paulo e Mota
(2019), acrescenta aos regressores da família Jones variáveis que
controlam a relação entre accruals, fluxo de caixa e lucro, o
conservadorismo (a variação do lucro de t-1, a indicadora de variação
negativa \\D\Delta E\\ e a interação das duas), a reversão dos accruals
(accruals de t-1) e o gerenciamento por atividades reais (`ab_prod` e
`ab_desp` de
[`gr_roychowdhury()`](https://alexsandroprado.github.io/mager/reference/gr_roychowdhury.md)),
que também afeta os accruals. \\R\\ é a receita líquida em nível,
\\Int\\ o intangível e \\E\\ o lucro líquido, de modo que \\E\_{it}\\ é
o ROA e \\E\_{it}^2\\, o seu quadrado. O original de Paulo (2007) usa o
ativo diferido, extinto com a adoção das IFRS; Mota (2018) o substitui
pelo intangível, e Paulo e Mota (2019), pela soma do intangível com o
diferido. Nos dados da CVM, as duas formas coincidem, pois o plano de
contas padronizado da DFP não tem grupo de ativo diferido.

Diferenças em relação ao original: (i) os accruals totais vêm da
abordagem do fluxo de caixa (lucro menos CFO), como nos demais modelos
do pacote, e não da abordagem do balanço usada por Paulo (2007); por
isso o lucro de t, que entra como regressor, compõe a variável
dependente, e parte do ajuste é mecânica, como no Kothari com o ROA de
t; (ii) a variação do lucro de t-1 é dividida pelo ativo do fim de t-2,
como o CFO e os accruals de t-1 (Paulo e Mota, 2019, indicam o ativo "no
início do ano t-2").

Com 12 regressores, o modelo precisa de mais observações por grupo que
os da família Jones. Mota (2018) estima por país e setor, empilhando os
anos (*pooling of independent cross sections*), inclusive nas equações
de Roychowdhury (2006), e mantém só os setores com pelo menos dez
observações e teste F significativo a 5%. O padrão do pacote segue esse
agrupamento: o modelo é estimado por setor, empilhando os anos, com pelo
menos 30 observações (com 13 parâmetros, grupos menores teriam poucos
graus de liberdade, e grupos sem nenhum recebem `NA`), e os resíduos de
Roychowdhury, se não forem informados em `roychowdhury`, são estimados
por
[`gr_roychowdhury()`](https://alexsandroprado.github.io/mager/reference/gr_roychowdhury.md)
também por setor, com pelo menos dez observações (`grupos_roychowdhury`
e `n_min_roychowdhury`). Assim, eles diferem das medidas de
[`gr_roychowdhury()`](https://alexsandroprado.github.io/mager/reference/gr_roychowdhury.md)
com o padrão por setor-ano, que segue Roychowdhury (2006). O pacote não
aplica o filtro do teste F.

## Referências

Mota, R. H. G. (2018). *A influência dos ciclos econômicos no
gerenciamento de resultados contábeis* (Tese de doutorado). Programa
Multi-Institucional e Inter-Regional de Pós-Graduação em Ciências
Contábeis (UnB/UFPB/UFRN), Natal.

Paulo, E. (2007). *Manipulação das informações contábeis: uma análise
teórica e empírica sobre os modelos operacionais de detecção de
gerenciamento de resultados* (Tese de doutorado). Universidade de São
Paulo, São Paulo.

Paulo, E., & Mota, R. H. G. (2019). Ciclos econômicos e estratégias de
gerenciamento de resultados contábeis: um estudo nas companhias abertas
brasileiras. *Revista Contabilidade & Finanças*, 30(80), 216-233.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_paulo(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_paulo
#>   <int> <int> <chr>      <dbl>
#> 1     1  2015 Setor A NA      
#> 2     1  2016 Setor A  0.0228 
#> 3     1  2017 Setor A -0.0336 
#> 4     1  2018 Setor A  0.00775
#> 5     1  2019 Setor A -0.00557
#> 6     1  2020 Setor A -0.0148 
```
