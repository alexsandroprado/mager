# Extrai uma conta pelo código padronizado da CVM

Para empresas não financeiras, os primeiros níveis do plano de contas
são padronizados pela CVM (mesmo código para todas as companhias), o que
torna a extração por código exata. Principais códigos: `1` Ativo Total,
`1.01` Ativo Circulante, `1.01.01` Caixa e Equivalentes, `1.01.02`
Aplicações Financeiras, `1.01.03` Contas a Receber, `1.01.04` Estoques,
`1.02.03` Imobilizado, `1.02.04` Intangível, `2.01` Passivo Circulante,
`2.01.04` Empréstimos e Financiamentos, `3.01` Receita de Venda, `3.02`
Custo dos Bens e/ou Serviços Vendidos, `3.04.01` Despesas com Vendas,
`3.04.02` Despesas Gerais e Administrativas, `3.11` Lucro/Prejuízo do
Período e `6.01` Caixa Líquido das Atividades Operacionais. Em
instituições financeiras, esses códigos têm outro significado.

## Usage

``` r
cvm_extrair_codigo(df, codigo, exercicio = "ultimo")
```

## Arguments

- df:

  Demonstração lida por
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- codigo:

  Código da conta (texto, ex.: `"1.01.03"`).

- exercicio:

  `"ultimo"` (exercício atual) ou `"penultimo"` (comparativo do ano
  anterior).

## Value

Tibble com `cd_cvm`, `dt_fim_exerc` e `valor`.

## Examples

``` r
# Linhas no formato de cvm_ler_demonstracao() (nos arquivos da CVM,
# ORDEM_EXERC vale "ÚLTIMO" ou "PENÚLTIMO")
bpa <- data.frame(
  cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
  cd_conta = c("1", "1.01", "1.01.03", "1.01.03.01"),
  ds_conta = c("Ativo Total", "Ativo Circulante", "Contas a Receber", "Clientes"),
  vl_conta = c(1000, 400, 150, 150))
cvm_extrair_codigo(bpa, "1.01.03")
#> # A tibble: 1 × 3
#>   cd_cvm dt_fim_exerc valor
#>    <int> <date>       <dbl>
#> 1      1 2023-12-31     150
```
