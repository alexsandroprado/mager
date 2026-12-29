# Arquivos da CVM usados num painel ou resultado

Lista os arquivos da CVM (DFP de cada ano e cadastro de companhias) de
que vieram os dados de um painel
([`cvm_painel()`](https://alexsandroprado.github.io/mager/reference/cvm_painel.md),
[`cvm_painel_financeiras()`](https://alexsandroprado.github.io/mager/reference/cvm_painel_financeiras.md))
ou de um resultado
([`gr_estimar_todos()`](https://alexsandroprado.github.io/mager/reference/gr_estimar_todos.md),
[`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md),
[`gr_testar_modelos()`](https://alexsandroprado.github.io/mager/reference/gr_testar_modelos.md),
[`gr_layout_estimar()`](https://alexsandroprado.github.io/mager/reference/gr_layout_estimar.md)
com um layout exportado por
[`cvm_exportar_layout()`](https://alexsandroprado.github.io/mager/reference/cvm_exportar_layout.md)),
com o identificador (MD5) da versão de cada arquivo. Sem `x`, descreve
os arquivos guardados em `pasta`.

## Usage

``` r
cvm_fontes(x = NULL, pasta = cvm_pasta_cache())
```

## Arguments

- x:

  Painel ou resultado do pacote. Se `NULL`, descreve os arquivos de
  `pasta`.

- pasta:

  Pasta dos arquivos, usada quando `x` é `NULL`. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

## Value

Tibble com `arquivo`, `ano`, `tamanho_bytes`, `md5`, `baixado_em` (data
e hora do download, em UTC, quando o arquivo foi baixado pelo pacote) e
`conferido_em` (data do arquivo na pasta: a do download ou a da última
conferência com o servidor da CVM, em UTC); `NULL` se `x` não tem
registro de fontes (dados de outra origem).

## Reprodutibilidade

A CVM continua atualizando os arquivos depois de publicados (entregas
tardias e reapresentações); os dos últimos cinco anos são regravados
toda semana. Assim, a mesma chamada feita em datas diferentes pode dar
resultados um pouco diferentes. Para que uma pesquisa possa ser
reproduzida:

- informe no trabalho a data de download e guarde a tabela de
  `cvm_fontes()` (ela também vai para a aba `fontes_cvm` de
  [`gr_exportar_resultados()`](https://alexsandroprado.github.io/mager/reference/gr_exportar_resultados.md));

- guarde uma cópia da pasta dos arquivos
  ([`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md))
  ou, ao menos, dos arquivos listados;

- durante o projeto, para que os arquivos não sejam atualizados, use
  `options(MAGER.max_idade_dias = Inf)`;

- quem for replicar pode conferir, com
  [`cvm_conferir_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_conferir_fontes.md),
  se tem exatamente as mesmas versões dos arquivos.

## Examples

``` r
cvm_fontes(pasta = tempdir())
#> # A tibble: 1 × 6
#>   arquivo        ano tamanho_bytes md5   baixado_em          conferido_em       
#>   <chr>        <int>         <dbl> <chr> <dttm>              <dttm>             
#> 1 cad_cia_abe…    NA       1497304 3fa3… 2026-12-29 13:46:34 2026-12-29 13:46:34
if (FALSE) { # \dontrun{
painel <- cvm_painel(2014:2025)
cvm_fontes(painel)
} # }
```
