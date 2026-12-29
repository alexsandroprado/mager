# Baixa as Demonstrações Financeiras Padronizadas (DFP) da CVM

Baixa, do Portal de Dados Abertos da CVM, o arquivo anual compactado da
DFP de cada ano pedido. Cada arquivo traz, em CSV, o Balanço Patrimonial
Ativo (BPA) e Passivo (BPP), a DRE, a DFC pelos métodos direto (DFC_MD)
e indireto (DFC_MI) e as demais demonstrações, nas versões consolidada
(`_con`) e individual (`_ind`).

## Usage

``` r
cvm_baixar_dfp(
  anos,
  pasta = cvm_pasta_cache(),
  sobrescrever = FALSE,
  max_idade_dias = getOption("MAGER.max_idade_dias", 30),
  quiet = TRUE
)
```

## Arguments

- anos:

  Vetor de anos (ex.: `2014:2023`).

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

Vetor nomeado (por ano) com o caminho de cada arquivo, ou `NA` quando o
arquivo não está disponível. Retornado de forma invisível.

## Atualização

A CVM continua atualizando os arquivos depois de publicados (entregas
tardias e reapresentações): os dos últimos cinco anos são regravados
toda semana. Por isso, quando um arquivo já baixado tem mais de
`max_idade_dias` dias, o pacote consulta a data do arquivo no servidor e
baixa de novo só se houver versão mais nova. Se a consulta não for
possível, são baixados de novo os arquivos do ano corrente e dos quatro
anteriores. Se o novo download falhar, a versão já baixada é mantida.
Para mudar o prazo em todas as funções, use
`options(MAGER.max_idade_dias = 60)`; para nunca atualizar, `Inf`.

Cada download bem-sucedido é anotado no arquivo `MAGER_downloads.csv` da
pasta (data e hora, endereço, tamanho e MD5), e os painéis guardam a
lista dos arquivos usados (ver
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)).

## Examples

``` r
if (FALSE) { # \dontrun{
# Cada DFP anual tem de 9 a 14 MB
cvm_baixar_dfp(2022:2023)
} # }
```
