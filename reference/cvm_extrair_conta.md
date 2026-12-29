# Extrai uma conta pela descrição

Usada quando o código não é padronizado (caso das instituições
financeiras). Entre as linhas cuja descrição bate com `padrao`, mantém
só a de nível mais alto da hierarquia (descarta as contas filhas, que
duplicariam o saldo) e, por padrão, descarta linhas com valor zero, que
algumas companhias mantêm no plano enquanto reportam o saldo em outra
linha.

## Uso

``` r
cvm_extrair_conta(
  df,
  padrao,
  excluir = NULL,
  exercicio = "ultimo",
  descartar_zeros = TRUE
)
```

## Argumentos

- df:

  Demonstração lida por
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- padrao:

  Expressão regular aplicada a `ds_conta` (sem diferenciar maiúsculas).

- excluir:

  Expressão regular de descrições a excluir, ou `NULL`.

- exercicio:

  `"ultimo"` (exercício atual) ou `"penultimo"` (comparativo do ano
  anterior).

- descartar_zeros:

  Se `TRUE`, ignora linhas com valor zero.

## Valor

Tibble com `cd_cvm`, `dt_fim_exerc` e `valor`.

## Detalhes

Prefira padrões só com caracteres ASCII, usando `.` no lugar das letras
acentuadas (ex.: `"Opera..es de Cr.dito"`), para que funcionem em
qualquer codificação.

## Exemplos

``` r
dre <- data.frame(
  cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
  cd_conta = c("3.01", "3.01.01", "3.02", "3.02.01"),
  ds_conta = c("Receitas da Intermediacao Financeira", "Operacoes de Credito",
               "Despesas da Intermediacao Financeira",
               "Provisao para Creditos de Liquidacao Duvidosa"),
  vl_conta = c(900, 600, -500, -45))
cvm_extrair_conta(dre, "Provis.o para Cr.ditos")
#> # A tibble: 1 × 3
#>   cd_cvm dt_fim_exerc valor
#>    <int> <date>       <dbl>
#> 1      1 2023-12-31     -45
```
