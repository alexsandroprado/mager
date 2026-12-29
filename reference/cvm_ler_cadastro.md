# Lê o cadastro de companhias abertas

Retorna uma linha por código CVM, com o setor de atividade e a categoria
de registro. Alguns códigos aparecem em mais de uma linha no cadastro
(companhias canceladas e registradas de novo); nesses casos, prioriza-se
a linha com setor preenchido, situação `ATIVO` e situação mais recente.

## Uso

``` r
cvm_ler_cadastro(pasta = cvm_pasta_cache(), baixar = TRUE)
```

## Argumentos

- pasta:

  Pasta onde guardar os arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- baixar:

  Se `TRUE`, baixa o cadastro caso ele não esteja na pasta ou esteja
  desatualizado (ver
  [`cvm_baixar_cadastro()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_cadastro.md)).

## Valor

Tibble com `cd_cvm`, `setor_atividade` e `categ_reg`.

## Detalhes

A categoria e o setor vêm do cadastro atual. Companhias canceladas
continuam disponíveis; filtrar pela situação atual criaria viés de
sobrevivência.

## Exemplos

``` r
# \donttest{
cvm_baixar_cadastro(pasta = tempdir())
if (file.exists(file.path(tempdir(), "cad_cia_aberta.csv"))) {
  cad <- cvm_ler_cadastro(pasta = tempdir(), baixar = FALSE)
  head(cad)
}
#> # A tibble: 6 × 3
#>   cd_cvm setor_atividade         categ_reg  
#>    <int> <chr>                   <chr>      
#> 1     35 Emp. Adm. Participações NA         
#> 2     60 Metalurgia e Siderurgia NA         
#> 3     78 Metalurgia e Siderurgia NA         
#> 4     86 Metalurgia e Siderurgia NA         
#> 5     94 Metalurgia e Siderurgia Categoria A
#> 6    108 Metalurgia e Siderurgia Categoria A
# }
```
