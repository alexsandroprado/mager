# Estatísticas descritivas, correlações e comparação de grupos

Resume as medidas de gerenciamento de resultados, no total ou por setor,
ano ou outro grupo, calcula as correlações entre elas e, com dois
grupos, testa a diferença de médias.

## Uso

``` r
gr_descritiva(x, variaveis = NULL, por = NULL)
```

## Argumentos

- x:

  Resultado de
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
  ou de
  [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md),
  ou um painel firma-ano com as medidas.

- variaveis:

  Colunas a resumir. Por padrão, todas as medidas estimadas.

- por:

  Coluna que define os grupos, como `"setor"` ou `"ano"`.

## Valor

Objeto da classe `gr_descritiva`, uma lista com:

- `descritivas`: número de observações, média, desvio-padrão, mínimo,
  quartis, máximo e média do valor absoluto, por variável e grupo;

- `correlacoes`: coeficientes de Pearson e de Spearman de cada par de
  variáveis, com os p-valores, calculados com as observações em que as
  duas existem. Os p-valores supõem observações independentes;

- `diferencas`: com exatamente dois grupos, a diferença de médias
  (segundo grupo menos o primeiro) da medida com sinal e do valor
  absoluto; caso contrário, `NULL`;

- `parametros`.

## Detalhes

Os accruals discricionários são resíduos de regressões, quase sempre por
setor-ano, e por isso têm média zero em cada grupo de estimação, por
construção. A média com sinal não serve, portanto, para comparar setores
ou anos; use a média do valor absoluto (`media_abs`), que mede a
magnitude do gerenciamento em qualquer direção. A média com sinal é
informativa em grupos que cortam os setores e os anos, como os segmentos
de governança.

Para comparar grupos que não vêm no painel, como os segmentos de
listagem da B3, junte a coluna ao painel antes da estimação: ela é
mantida no resultado e pode ser usada em `por`.

O teste da diferença entre dois grupos usa erros-padrão agrupados por
firma, porque a mesma companhia aparece em vários anos. A diferença não
controla outras características das firmas: serve para descrever, e não
para inferir o efeito do grupo.

## Veja também

[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
para os gráficos;
[`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
para gravar as tabelas em Excel.

## Exemplos

``` r
res <- gr_estimar_todos(gr_dados_exemplo())
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
gr_descritiva(res)
#> Estatísticas descritivas
#> 
#>            variavel    n media    dp    min     q1 mediana    q3   max
#>            da_jones 1200 0,000 0,026 -0,085 -0,018   0,001 0,017 0,071
#>        da_jones_mod 1200 0,002 0,029 -0,088 -0,018   0,002 0,021 0,089
#>          da_pareado 1200 0,000 0,038 -0,133 -0,024  -0,001 0,025 0,125
#>          da_kothari 1200 0,000 0,023 -0,066 -0,015   0,000 0,015 0,064
#>            da_ks_iv 1080 0,000 0,033 -0,087 -0,023   0,000 0,021 0,100
#>          da_kasznik 1200 0,000 0,028 -0,084 -0,018   0,000 0,018 0,094
#>              da_pae 1200 0,000 0,023 -0,075 -0,016   0,000 0,015 0,074
#>  da_ball_shivakumar 1200 0,000 0,025 -0,082 -0,016   0,000 0,016 0,070
#>             da_dhks 1080 0,000 0,027 -0,071 -0,018   0,000 0,018 0,090
#>        da_mcnichols 1080 0,000 0,018 -0,060 -0,012   0,000 0,011 0,054
#>            da_paulo 1080 0,000 0,027 -0,090 -0,018   0,001 0,017 0,087
#>          residuo_dd 1080 0,000 0,025 -0,074 -0,017  -0,002 0,015 0,080
#>             ab_prod 1080 0,000 0,062 -0,196 -0,045  -0,001 0,044 0,212
#>             ab_desp 1200 0,000 0,031 -0,067 -0,025  -0,002 0,026 0,076
#>              ab_cfo 1200 0,000 0,040 -0,119 -0,028  -0,001 0,026 0,114
#>                 rem 1080 0,000 0,070 -0,225 -0,046  -0,001 0,042 0,222
#>        rem_cfo_desp 1200 0,000 0,050 -0,166 -0,034   0,001 0,033 0,158
#>     rem_padronizado 1080 0,000 1,748 -6,022 -1,062   0,027 1,137 5,178
#>  media_abs
#>      0,021
#>      0,023
#>      0,030
#>      0,018
#>      0,026
#>      0,022
#>      0,018
#>      0,020
#>      0,021
#>      0,014
#>      0,021
#>      0,020
#>      0,051
#>      0,026
#>      0,032
#>      0,055
#>      0,040
#>      1,375
#> 
#> Correlações (Pearson abaixo da diagonal; Spearman acima):
#>                    da_jones da_jones_mod da_pareado da_kothari da_ks_iv
#> da_jones                  1         0,98       0,65       0,87     0,76
#> da_jones_mod           0,98            1       0,66       0,86     0,82
#> da_pareado             0,66         0,67          1       0,71     0,52
#> da_kothari             0,87         0,87       0,72          1     0,67
#> da_ks_iv               0,76         0,83       0,53       0,68        1
#> da_kasznik             0,95         0,96       0,60       0,78     0,81
#> da_pae                 0,89         0,87       0,56       0,73     0,67
#> da_ball_shivakumar     0,95         0,93       0,60       0,79     0,73
#> da_dhks                0,93         0,94       0,61       0,82     0,79
#> da_mcnichols           0,65         0,70       0,46       0,53     0,49
#> da_paulo               0,63         0,69       0,56       0,76     0,72
#> residuo_dd             0,44         0,58       0,30       0,32     0,71
#> ab_prod                0,00         0,00      -0,01       0,01     0,01
#> ab_desp               -0,02        -0,02       0,01      -0,02    -0,02
#> ab_cfo                -0,14        -0,15      -0,37      -0,54    -0,11
#> rem                    0,01         0,02      -0,01       0,02     0,02
#> rem_cfo_desp           0,13         0,14       0,29       0,44     0,10
#> rem_padronizado        0,11         0,11       0,21       0,33     0,08
#>                    da_kasznik da_pae da_ball_shivakumar da_dhks da_mcnichols
#> da_jones                 0,94   0,88               0,95    0,92         0,62
#> da_jones_mod             0,95   0,86               0,93    0,94         0,67
#> da_pareado               0,59   0,55               0,59    0,61         0,44
#> da_kothari               0,77   0,72               0,78    0,81         0,49
#> da_ks_iv                 0,80   0,66               0,72    0,78         0,45
#> da_kasznik                  1   0,90               0,94    0,91         0,66
#> da_pae                   0,90      1               0,90    0,91         0,56
#> da_ball_shivakumar       0,94   0,91                  1    0,88         0,61
#> da_dhks                  0,91   0,91               0,88       1         0,62
#> da_mcnichols             0,68   0,58               0,62    0,63            1
#> da_paulo                 0,60   0,54               0,53    0,69         0,39
#> residuo_dd               0,58   0,42               0,45    0,53         0,72
#> ab_prod                  0,00   0,00               0,00    0,00        -0,02
#> ab_desp                 -0,01  -0,01              -0,02   -0,03         0,00
#> ab_cfo                  -0,01   0,00               0,00   -0,15         0,00
#> rem                      0,01   0,01               0,02    0,02        -0,01
#> rem_cfo_desp             0,02   0,01               0,01    0,14         0,00
#> rem_padronizado          0,02   0,01               0,02    0,11        -0,01
#>                    da_paulo residuo_dd ab_prod ab_desp ab_cfo   rem
#> da_jones               0,62       0,41    0,02   -0,02  -0,13  0,04
#> da_jones_mod           0,67       0,54    0,02   -0,02  -0,14  0,04
#> da_pareado             0,55       0,28   -0,01    0,01  -0,36 -0,01
#> da_kothari             0,74       0,28    0,01   -0,02  -0,52  0,02
#> da_ks_iv               0,70       0,67    0,02   -0,03  -0,11  0,03
#> da_kasznik             0,58       0,55    0,02   -0,01  -0,01  0,03
#> da_pae                 0,52       0,40    0,02   -0,01   0,00  0,03
#> da_ball_shivakumar     0,52       0,42    0,02   -0,02   0,00  0,04
#> da_dhks                0,67       0,50    0,03   -0,03  -0,14  0,04
#> da_mcnichols           0,36       0,69    0,00    0,01   0,02  0,00
#> da_paulo                  1       0,43    0,00    0,01  -0,55 -0,01
#> residuo_dd             0,47          1    0,00    0,00   0,11  0,00
#> ab_prod                0,00      -0,01       1    0,00   0,01  0,89
#> ab_desp                0,00      -0,01   -0,02       1  -0,03 -0,44
#> ab_cfo                -0,56       0,10   -0,01   -0,02      1  0,01
#> rem                    0,00       0,00    0,90   -0,46  -0,01     1
#> rem_cfo_desp           0,45      -0,08    0,02   -0,60  -0,79  0,28
#> rem_padronizado        0,32      -0,05    0,59   -0,58  -0,58  0,78
#>                    rem_cfo_desp rem_padronizado
#> da_jones                   0,13            0,12
#> da_jones_mod               0,13            0,12
#> da_pareado                 0,28            0,20
#> da_kothari                 0,43            0,32
#> da_ks_iv                   0,11            0,09
#> da_kasznik                 0,02            0,04
#> da_pae                     0,01            0,03
#> da_ball_shivakumar         0,02            0,04
#> da_dhks                    0,14            0,12
#> da_mcnichols              -0,02           -0,02
#> da_paulo                   0,42            0,29
#> residuo_dd                -0,08           -0,06
#> ab_prod                    0,00            0,54
#> ab_desp                   -0,60           -0,59
#> ab_cfo                    -0,76           -0,54
#> rem                        0,27            0,75
#> rem_cfo_desp                  1            0,80
#> rem_padronizado            0,81               1
gr_descritiva(res, "da_kothari", por = "setor")
#> Estatísticas descritivas por setor
#> 
#>    grupo   n media    dp    min     q1 mediana    q3   max media_abs
#>  Setor A 300 0,000 0,022 -0,064 -0,014   0,001 0,015 0,052     0,018
#>  Setor B 300 0,000 0,023 -0,066 -0,016   0,002 0,016 0,059     0,018
#>  Setor C 300 0,000 0,022 -0,056 -0,014   0,000 0,015 0,064     0,018
#>  Setor D 300 0,000 0,023 -0,062 -0,016  -0,001 0,015 0,060     0,019
#> 
#> Variável: da_kothari
```
