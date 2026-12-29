# Exporta os dados da CVM no formato do layout

Monta os painéis de empresas
([`cvm_painel()`](https://alexsandroprado.github.io/mager/reference/cvm_painel.md))
e de instituições financeiras
([`cvm_painel_financeiras()`](https://alexsandroprado.github.io/mager/reference/cvm_painel_financeiras.md))
e grava-os no formato do layout de
[`gr_layout_modelo()`](https://alexsandroprado.github.io/mager/reference/gr_layout_modelo.md).
O arquivo pode ser conferido, completado (por exemplo, com carteira e
PCLD de bancos obtidas no IF.data) ou corrigido antes de ser estimado
com
[`gr_layout_estimar()`](https://alexsandroprado.github.io/mager/reference/gr_layout_estimar.md).

## Uso

``` r
cvm_exportar_layout(
  anos,
  arquivo = "layout_gerenciamento_cvm.xlsx",
  tipo = c("con_ind", "con", "ind"),
  apenas_categoria_A = TRUE,
  incluir_bancos = TRUE,
  pasta = cvm_pasta_cache(),
  baixar = TRUE,
  sobrescrever = FALSE,
  valores = c("originais", "reapresentados"),
  ativo_minimo = 1000
)
```

## Argumentos

- anos:

  Anos de DFP. O primeiro ano serve só como t-1; para cobrir o período
  T1 a T2 (inclusive no Dechow-Dichev e no McNichols, que usam o CFO de
  t+1), use `(T1 - 1):(T2 + 1)`. O Kang e Sivaramakrishnan, o Paulo e os
  custos de produção de Roychowdhury também exigem t-2: para incluí-los,
  use `(T1 - 2):(T2 + 1)`.

- arquivo:

  Caminho do arquivo `.xlsx`.

- tipo:

  `"con_ind"` (padrão), `"con"` ou `"ind"`. Ver
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- apenas_categoria_A:

  Se `TRUE` (padrão), mantém só companhias Categoria A.

- incluir_bancos:

  Se `TRUE`, preenche também a aba `bancos`.

- pasta:

  Pasta dos arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- baixar:

  Se `TRUE`, baixa os arquivos que faltarem e atualiza os desatualizados
  (ver
  [`cvm_baixar_dfp()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_dfp.md)).

- sobrescrever:

  Se `TRUE`, substitui um arquivo existente.

- valores:

  `"originais"` (padrão), valores como publicados na DFP do próprio ano,
  ou `"reapresentados"`, valores do comparativo da DFP do ano seguinte.
  Ver a seção "Valores originais ou reapresentados".

- ativo_minimo:

  Ativo total mínimo, em reais, para a firma-ano entrar no painel
  (padrão: 1000). Abaixo disso, os valores são tratados como simbólicos
  (DFPs de preenchimento). Use `0` para não excluir nenhuma firma-ano
  por esse critério.

## Valor

Lista com os painéis `empresas` e `bancos` (invisível).

## Detalhes

Os argumentos `valores` e `ativo_minimo` têm o mesmo efeito que em
[`cvm_painel()`](https://alexsandroprado.github.io/mager/reference/cvm_painel.md);
`valores` vale só para a aba `empresas`, pois o painel de instituições
financeiras usa sempre os valores originais.

## Exemplos

``` r
if (FALSE) { # \dontrun{
cvm_exportar_layout(2014:2025, "dados_cvm.xlsx")
res <- gr_layout_estimar("dados_cvm.xlsx", arquivo_saida = "resultados.xlsx")
} # }
```
