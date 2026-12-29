# Gráficos das medidas de gerenciamento de resultados

Faz, com o pacote ggplot2, o histograma do teste de descontinuidade, a
evolução das medidas por ano ou a sua comparação entre grupos e o perfil
de uma firma em relação ao seu setor.

## Uso

``` r
gr_grafico(x, ...)

# método S3 para a classe 'gr_descontinuidade'
gr_grafico(x, interpretar = TRUE, ...)

# método S3 para a classe 'gr_resultado'
gr_grafico(
  x,
  variaveis = NULL,
  por = NULL,
  firma = NULL,
  absoluto = TRUE,
  interpretar = TRUE,
  ...
)

# método S3 para a classe 'gr_dllp'
gr_grafico(
  x,
  por = NULL,
  firma = NULL,
  absoluto = TRUE,
  interpretar = TRUE,
  ...
)
```

## Argumentos

- x:

  Resultado de
  [`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md),
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
  ou
  [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md).

- ...:

  Não utilizado.

- interpretar:

  Se `TRUE` (padrão), inclui a nota com os parâmetros de interpretação e
  a linha da média do período.

- variaveis:

  Medidas do gráfico, até seis. O padrão é a primeira medida disponível
  entre Kothari, Jones e a PCLD discricionária. Com `por` ou `firma`, só
  uma.

- por:

  Coluna que define os grupos, como `"setor"`.

- firma:

  Código da firma (coluna `firma`).

- absoluto:

  Se `TRUE` (padrão), usa a média do valor absoluto; se `FALSE`, a média
  com sinal. Não se aplica a `firma`.

## Valor

Objeto `ggplot`.

## Detalhes

O gráfico depende do objeto e dos argumentos:

- com
  [`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md),
  o histograma da variável, com os intervalos vizinhos ao corte em
  destaque e a frequência esperada como ponto;

- com
  [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md),
  a média do valor absoluto de cada medida por ano;

- com `por`, a mesma média por ano em cada grupo ou, com mais de seis
  grupos (caso dos setores), a média de todo o período, em ordem;

- com `firma`, a medida da firma em cada ano, com sinal, sobre a barra
  que vai do primeiro ao terceiro quartil do seu setor no ano.

O padrão é o valor absoluto porque a média com sinal dos resíduos é zero
em cada grupo de estimação, por construção (veja
[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md),
que também dá os números de cada gráfico).

O resultado é um objeto do ggplot2: pode ser alterado com `+` e gravado
com
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).

## Parâmetros de interpretação

Com `interpretar = TRUE`, a nota abaixo do gráfico traz as referências
para a leitura, calculadas com os próprios resultados:

- **Descontinuidade**: os valores críticos do teste unicaudal (z de 1,64
  a 5% e de 2,33 a 1%, negativos abaixo do corte e positivos acima) e a
  conclusão. Só é indício completo o salto significativo dos dois lados.

- **Média do valor absoluto**: a conversão para porcentagem do deflator
  (0,05 equivale a 5% do ativo) e a média geral como linha tracejada.
  Quanto maior, maior a magnitude, sem indicar a direção.

- **Medidas com sinal**: a direção do efeito sobre o lucro, que depende
  da medida. Accruals, produção anormal e REM positivos aumentam o
  lucro; despesas anormais negativas o aumentam; PCLD discricionária
  positiva o reduz.

- **Perfil da firma**: o número de anos fora da barra, isto é, abaixo do
  primeiro ou acima do terceiro quartil do setor. Metade das firmas do
  setor está sempre fora: a posição é relativa, e não um teste.

Não há na literatura um valor dos accruals discricionários a partir do
qual se conclua que houve gerenciamento. Por isso, as notas comparam com
o setor, o período ou a média, e não classificam as firmas.

## Exemplos

``` r
res <- gr_estimar_todos(gr_dados_exemplo(n_firmas = 60))
#> Kang-Sivaramakrishnan: 5 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
gr_grafico(gr_descontinuidade(res))

gr_grafico(res, "da_kothari", por = "setor")

gr_grafico(res, "da_kothari", firma = 1)
```
