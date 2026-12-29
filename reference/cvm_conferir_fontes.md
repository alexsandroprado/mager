# Confere se os arquivos da CVM são as mesmas versões de uma pesquisa

Compara o MD5 dos arquivos guardados em `pasta` com o registrado em
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md),
por exemplo para replicar os resultados de um trabalho publicado.
Arquivos com MD5 diferente foram atualizados pela CVM depois da pesquisa
original (e podem dar resultados um pouco diferentes).

## Usage

``` r
cvm_conferir_fontes(fontes, pasta = cvm_pasta_cache())
```

## Arguments

- fontes:

  Tabela de
  [`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)
  (também a aba `fontes_cvm` de
  [`gr_exportar_resultados()`](https://alexsandroprado.github.io/mager/reference/gr_exportar_resultados.md),
  lida de volta), ou um painel ou resultado do pacote.

- pasta:

  Pasta dos arquivos a conferir. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

## Value

Tibble com `arquivo`, `md5_registrado`, `md5_atual` e `situacao`
(`"igual"`, `"diferente"` ou `"ausente"`), de forma invisível; um resumo
é mostrado como mensagem.

## Examples

``` r
pasta <- file.path(tempdir(), "fontes_exemplo")
dir.create(pasta, showWarnings = FALSE)
writeLines("x", file.path(pasta, "dfp_cia_aberta_2023.zip"))
fontes <- cvm_fontes(pasta = pasta)
cvm_conferir_fontes(fontes, pasta)
#> 1 de 1 arquivos são as mesmas versões.
# Arquivo atualizado depois do registro
writeLines("y", file.path(pasta, "dfp_cia_aberta_2023.zip"))
cvm_conferir_fontes(fontes, pasta)
#> 0 de 1 arquivos são as mesmas versões; 1 foram atualizados pela CVM (dfp_cia_aberta_2023.zip).
# Com resultados exportados por gr_exportar_resultados():
# fontes <- readxl::read_excel("resultados.xlsx", sheet = "fontes_cvm")
```
