# Pasta onde os arquivos da CVM ficam guardados

Por padrão, os arquivos baixados ficam na pasta de cache do usuário
definida pelo R
([`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)), para
não serem baixados de novo a cada sessão. Para usar outra pasta em todas
as funções, defina `options(MAGER.pasta = "caminho")`; com
`options(MAGER.pasta = tempdir())`, os arquivos ficam numa pasta
temporária, apagada ao fim da sessão.

## Usage

``` r
cvm_pasta_cache()
```

## Value

Caminho da pasta (texto).

## Espaço ocupado

Cada DFP anual compactada tem de 9 a 14 MB (cerca de 140 MB para as DFPs
de 2014 a 2025), e o cadastro de companhias, cerca de 1,5 MB. Arquivos
desatualizados são substituídos pela versão nova, e não acumulados (ver
[`cvm_baixar_dfp()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_dfp.md)).
Para ver o que está guardado, use
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md);
para remover arquivos,
[`cvm_limpar_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_limpar_cache.md).

## Examples

``` r
cvm_pasta_cache()
#> [1] "/home/runner/.cache/R/MAGER"
```
