# Remove os arquivos da CVM guardados pelo pacote

Apaga da pasta de cache as DFPs dos anos indicados (todas, por padrão)
e, se pedido, o cadastro de companhias, junto com as anotações
correspondentes no registro de downloads (ver
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)).
Quando a pasta fica vazia, ela também é removida. Os arquivos são
baixados de novo quando forem necessários.

## Usage

``` r
cvm_limpar_cache(
  anos = NULL,
  cadastro = is.null(anos),
  pasta = cvm_pasta_cache(),
  perguntar = interactive()
)
```

## Arguments

- anos:

  Anos das DFPs a remover. Se `NULL` (padrão), remove todas.

- cadastro:

  Se `TRUE`, remove também o cadastro de companhias. Por padrão, só
  quando `anos` é `NULL`.

- pasta:

  Pasta dos arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- perguntar:

  Se `TRUE` (padrão em sessões interativas), pede confirmação antes de
  apagar.

## Value

Vetor com os caminhos dos arquivos removidos, de forma invisível.

## Details

Antes de limpar, guarde a tabela de
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)
dos resultados que precisarão ser reproduzidos: com os arquivos
apagados, a versão usada só poderá ser conferida contra uma cópia
guardada à parte.

## Examples

``` r
pasta <- file.path(tempdir(), "cache_exemplo")
dir.create(pasta)
writeLines("x", file.path(pasta, "dfp_cia_aberta_2023.zip"))
writeLines("x", file.path(pasta, "dfp_cia_aberta_2024.zip"))
cvm_limpar_cache(2023, pasta = pasta, perguntar = FALSE)
#> 1 arquivo(s) removido(s) (0.0 MB liberados).
cvm_limpar_cache(pasta = pasta, perguntar = FALSE)
#> 1 arquivo(s) removido(s) (0.0 MB liberados).
```
