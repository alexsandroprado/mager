# Modelo de Dechow, Hutton, Kim e Sloan (2012)

Acrescenta os accruals totais de t-1 ao modelo de Jones Modificado e
estima, por grupo (por padrão, setor-ano), \$\$TA\_{it}/A\_{i,t-1} =
a_0 + a_1 (1/A\_{i,t-1}) + a_2 (\Delta REV\_{it} - \Delta
REC\_{it})/A\_{i,t-1} + a_3 PPE\_{it}/A\_{i,t-1} + a_4
TA\_{i,t-1}/A\_{i,t-2} + e\_{it}\$\$ O resíduo é o accrual
discricionário (`da_dhks`).

## Uso

``` r
gr_dechow_reversao(
  dados,
  grupos = c("setor", "ano"),
  n_min = 10,
  intercepto = TRUE
)
```

## Argumentos

- dados:

  Painel preparado por
  [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md).

- grupos:

  Colunas que definem os grupos de estimação.

- n_min:

  Número mínimo de observações completas por grupo.

- intercepto:

  Se `TRUE`, inclui intercepto.

## Valor

Tibble com `firma`, `ano`, `setor` e `da_dhks`.

## Detalhes

Dechow et al. (2012) partem da propriedade de que todo gerenciamento por
accruals num período se reverte em outro. Os accruals de t-1 captam a
reversão "normal" dos accruals do ano anterior, que, de outra forma,
seria tratada como discricionária. Na literatura brasileira, a proposta
é aplicada como o Jones Modificado acrescido dos accruals de t-1 (por
exemplo, Dias *et al.*, 2023), especificação implementada aqui, com a
variação da receita menos a das contas a receber na própria regressão.

O teste de reversão que os autores propõem, com indicadoras do ano em
que se supõe o gerenciamento e dos anos seguintes, está em
[`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md).

## Referências

Dechow, P. M., Hutton, A. P., Kim, J. H., & Sloan, R. G. (2012).
Detecting earnings management: A new approach. *Journal of Accounting
Research*, 50(2), 275-334.

Dias, A. L., Anjos, L. G. S., Costa, T. A., & Marques, J. A. V. C.
(2023). Efeitos do CPC 47 no gerenciamento de resultados das empresas
listadas na B3. *Revista Ambiente Contábil*, 15(1), 154-179.

## Exemplos

``` r
prep <- gr_preparar(gr_dados_exemplo())
head(gr_dechow_reversao(prep))
#> # A tibble: 6 × 4
#>   firma   ano setor   da_dhks
#>   <int> <int> <chr>     <dbl>
#> 1     1  2015 Setor A      NA
#> 2     5  2015 Setor A      NA
#> 3     9  2015 Setor A      NA
#> 4    13  2015 Setor A      NA
#> 5    17  2015 Setor A      NA
#> 6    21  2015 Setor A      NA
```
