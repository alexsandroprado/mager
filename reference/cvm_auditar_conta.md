# Mostra as linhas que uma busca por descrição captura

Ferramenta de auditoria: para uma companhia, lista todas as linhas cuja
descrição bate com `padrao` (e não bate com `excluir`) e informa quais
seriam mantidas por
[`cvm_extrair_conta()`](https://alexsandroprado.github.io/mager/reference/cvm_extrair_conta.md)
com os mesmos `padrao` e `excluir`, e o valor resultante. Útil para
conferir uma amostra antes de confiar nos números. Observe que
[`cvm_painel_financeiras()`](https://alexsandroprado.github.io/mager/reference/cvm_painel_financeiras.md)
usa padrões próprios (por exemplo, exclui empréstimos a instituições
financeiras da carteira e dá prioridade às linhas específicas de crédito
na PCLD); para reproduzir a carteira do painel, informe em `excluir` as
linhas que começam com provisão ou perda e os empréstimos a instituições
financeiras (por exemplo, `excluir = "^Provis|^Perda|Institui..es"`).

## Usage

``` r
cvm_auditar_conta(df, cd_cvm, padrao, excluir = NULL, exercicio = "ultimo")
```

## Arguments

- df:

  Demonstração lida por
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- cd_cvm:

  Código CVM da companhia.

- padrao:

  Expressão regular aplicada a `ds_conta` (sem diferenciar maiúsculas).

- excluir:

  Expressão regular de descrições a excluir, ou `NULL`.

- exercicio:

  `"ultimo"` (exercício atual) ou `"penultimo"` (comparativo do ano
  anterior).

## Value

Tibble da classe `cvm_auditoria` com as linhas encontradas (`cd_cvm`,
`dt_fim_exerc`, `cd_conta`, `ds_conta` e `vl_conta`). Ao ser impresso,
mostra também as contas que
[`cvm_extrair_conta()`](https://alexsandroprado.github.io/mager/reference/cvm_extrair_conta.md)
manteria e o valor resultante (atributos `mantidas` e `valor`).

## Examples

``` r
bpa <- data.frame(
  cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
  cd_conta = c("1.02.03", "1.02.03.01", "1.02.03.02"),
  ds_conta = c("Operacoes de Credito", "Emprestimos a Clientes",
               "Emprestimos a Instituicoes Financeiras"),
  vl_conta = c(590, 500, 90))
cvm_auditar_conta(bpa, 1, "Empr.stimos")
#> # A tibble: 2 × 5
#>   cd_cvm dt_fim_exerc cd_conta   ds_conta                               vl_conta
#>    <int> <date>       <chr>      <chr>                                     <dbl>
#> 1      1 2023-12-31   1.02.03.01 Emprestimos a Clientes                      500
#> 2      1 2023-12-31   1.02.03.02 Emprestimos a Instituicoes Financeiras       90
#> 
#> Contas mantidas por cvm_extrair_conta(): 1.02.03.01, 1.02.03.02 
#> Valor extraído: 590 
cvm_auditar_conta(bpa, 1, "Empr.stimos", excluir = "Institui")
#> # A tibble: 1 × 5
#>   cd_cvm dt_fim_exerc cd_conta   ds_conta               vl_conta
#>    <int> <date>       <chr>      <chr>                     <dbl>
#> 1      1 2023-12-31   1.02.03.01 Emprestimos a Clientes      500
#> 
#> Contas mantidas por cvm_extrair_conta(): 1.02.03.01 
#> Valor extraído: 500 
```
