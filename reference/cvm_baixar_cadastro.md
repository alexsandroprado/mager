# Baixa o cadastro de companhias abertas da CVM

O cadastro traz, entre outros campos, o setor de atividade
(`SETOR_ATIV`) e a categoria de registro (`CATEG_REG`) de cada
companhia. Como inclui companhias novas ao longo do tempo, é baixado de
novo quando tem mais de `max_idade_dias` dias (companhias ausentes do
cadastro ficam sem setor e são excluídas da amostra).

## Usage

``` r
cvm_baixar_cadastro(
  pasta = cvm_pasta_cache(),
  sobrescrever = FALSE,
  max_idade_dias = getOption("MAGER.max_idade_dias", 30),
  quiet = TRUE
)
```

## Arguments

- pasta:

  Pasta onde guardar os arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- sobrescrever:

  Se `TRUE`, baixa de novo todos os arquivos pedidos.

- max_idade_dias:

  Idade, em dias, a partir da qual um arquivo já baixado é conferido no
  site da CVM e, se houver versão mais nova, baixado de novo (vale para
  todos os anos; ver a seção Atualização).

- quiet:

  Se `TRUE`, não mostra a barra de progresso do download.

## Value

Caminho do arquivo (invisível), ou `NA` se não estiver disponível.

## Examples

``` r
# \donttest{
# Numa pasta temporária (o arquivo tem cerca de 1,5 MB)
cvm_baixar_cadastro(pasta = tempdir())
#> Baixando cadastro de companhias...
# }
```
