# Lê uma demonstração da DFP

Lê uma demonstração do arquivo anual da DFP e devolve os dados
padronizados: valores em reais (a coluna `ESCALA_MOEDA` é aplicada),
códigos de conta como texto, código CVM como inteiro e só a versão mais
recente de cada demonstração.

## Usage

``` r
cvm_ler_demonstracao(
  ano,
  demonstracao = c("BPA", "BPP", "DRE", "DFC", "DFC_MI", "DFC_MD"),
  tipo = c("con_ind", "con", "ind"),
  pasta = cvm_pasta_cache(),
  baixar = TRUE
)
```

## Arguments

- ano:

  Ano da DFP.

- demonstracao:

  `"BPA"`, `"BPP"`, `"DRE"`, `"DFC_MI"`, `"DFC_MD"` ou `"DFC"` (empilha
  os dois métodos; cada companhia usa um só e, se alguma apresentar os
  dois no mesmo exercício, fica o indireto).

- tipo:

  `"con_ind"`, `"con"` (só consolidado) ou `"ind"` (só individual).

- pasta:

  Pasta dos arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- baixar:

  Se `TRUE`, baixa o arquivo do ano caso ele não esteja na pasta ou
  esteja desatualizado (ver
  [`cvm_baixar_dfp()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_dfp.md)).

## Value

Tibble com as colunas da CVM em minúsculas, mais `fonte`, ou `NULL` se o
arquivo não estiver disponível.

## Linhas repetidas

Os arquivos da CVM trazem, para algumas companhias, a demonstração
repetida no mesmo CSV (até 20 companhias por ano entre 2018 e 2025).
Linhas idênticas são lidas uma só vez; quando o mesmo exercício aparece
em dois documentos, fica o mais recente; e quando a mesma conta aparece
com valores diferentes no mesmo documento, a conta é descartada (fica
ausente) e uma mensagem informa as companhias afetadas.

## Consolidado ou individual

Companhias sem controladas não elaboram demonstrações consolidadas. Com
`tipo = "con_ind"` (padrão), a escolha é única por companhia e data: se
há balanço consolidado com valores naquele exercício, a demonstração vem
do consolidado; senão (inclusive quando o consolidado foi entregue
zerado), do individual. Decidir arquivo por arquivo seria errado:
algumas companhias apresentam a DFC consolidada por um método e a
individual pelo outro, e o CFO seria somado duas vezes. A coluna `fonte`
registra a origem.

## Examples

``` r
if (FALSE) { # \dontrun{
bpa <- cvm_ler_demonstracao(2023, "BPA")
} # }
```
