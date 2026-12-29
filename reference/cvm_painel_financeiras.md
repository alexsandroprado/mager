# Monta o painel de instituições financeiras para o modelo de PCLD

Extrai, pela descrição das contas, a carteira de crédito, a despesa de
provisão para créditos de liquidação duvidosa (PCLD) e o lucro das
instituições financeiras. Os códigos de conta de bancos não são
padronizados entre instituições, por isso a busca é por descrição (ver
[`cvm_extrair_conta()`](https://alexsandroprado.github.io/mager/reference/cvm_extrair_conta.md)).

## Usage

``` r
cvm_painel_financeiras(
  anos,
  firmas = NULL,
  tipo = c("con_ind", "con", "ind"),
  pasta = cvm_pasta_cache(),
  baixar = TRUE,
  ativo_minimo = 1000
)
```

## Arguments

- anos:

  Anos de DFP. O primeiro ano serve só como t-1; para cobrir o período
  T1 a T2 (inclusive no Dechow-Dichev e no McNichols, que usam o CFO de
  t+1), use `(T1 - 1):(T2 + 1)`. O Kang e Sivaramakrishnan, o Paulo e os
  custos de produção de Roychowdhury também exigem t-2: para incluí-los,
  use `(T1 - 2):(T2 + 1)`.

- firmas:

  Códigos CVM das instituições. Se `NULL`, todas as companhias (as que
  não tiverem carteira serão descartadas em
  [`gr_preparar_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_preparar_dllp.md)).

- tipo:

  `"con_ind"` (padrão), `"con"` ou `"ind"`. Ver
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- pasta:

  Pasta dos arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- baixar:

  Se `TRUE`, baixa os arquivos que faltarem e atualiza os desatualizados
  (ver
  [`cvm_baixar_dfp()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_dfp.md)).

- ativo_minimo:

  Ativo total mínimo, em reais, para a firma-ano entrar no painel
  (padrão: 1000). Abaixo disso, os valores são tratados como simbólicos
  (DFPs de preenchimento). Use `0` para não excluir nenhuma firma-ano
  por esse critério.

## Value

Tibble com uma linha por firma-ano.

## Cobertura e aproximações

A carteira é buscada como "Operações de Crédito", "Empréstimos e
Adiantamentos a Clientes", "Empréstimos a Clientes", "Empréstimos e
Recebíveis de Clientes" ou "Carteira de Crédito" (excluídas as contas
redutoras de provisão e os empréstimos a instituições financeiras). Nos
balanços pelo padrão do Banco Central, em que "Operações de Crédito" já
vem líquida e a provisão é conta-filha, a provisão é somada de volta
para obter a carteira bruta. Quando a instituição só divulga a carteira
líquida da provisão, sem a provisão em conta-filha (Banco do Brasil e
Bradesco até 2019, Itaú até 2017), é ela que entra, e a coluna
`carteira_liquida` registra a base; quando a base muda entre dois anos
(Banco do Brasil em 2020), a variação da carteira daquele ano não é
calculada em
[`gr_preparar_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_preparar_dllp.md).
A categoria "Empréstimos e Recebíveis" do IAS 39, que mistura clientes,
instituições financeiras e outros recebíveis, não é usada. A PCLD é
buscada primeiro nas linhas específicas de crédito, no singular ou no
plural ("Provisão para Créditos de Liquidação Duvidosa", "Provisões para
Operações de Crédito", "Perda Esperada com Operações de Crédito",
"Perdas de crédito", "Perdas em Empréstimos a Clientes"), incluindo a
nomenclatura do IFRS 9. Instituições sem linha específica no exercício
entram pela perda agregada com ativos financeiros, que é
predominantemente risco de crédito, mas inclui outros ativos: é uma
aproximação a declarar. Alguns bancos só divulgam o total dos ativos
financeiros ao custo amortizado, sem separar a carteira (Santander de
2019 a 2023 e em 2025, Pine de 2018 a 2020, Itaú em 2018, Bradesco em
2020 e Mercantil do Brasil em 2021), ou usam a categoria do IAS 39
(Banrisul, BRB, ABC Brasil, BTG Pactual e Pine até 2017, Banestes até
2019) e ficam sem carteira nesses anos. A recuperação de créditos
baixados como prejuízo, quando aparece em linha separada (Itaú, Pan, BMG
e ABC Brasil em alguns anos), não é deduzida da PCLD. Quando a linha
final do lucro vem zerada, usa-se o lucro das operações continuadas.
Exercícios que não cobrem 12 meses têm PCLD e lucro anulados, e
firmas-ano com ativo total abaixo de `ativo_minimo` são excluídas, como
em
[`cvm_painel()`](https://alexsandroprado.github.io/mager/reference/cvm_painel.md).
Para estudos sobre bancos, o IF.data do Banco Central é a fonte mais
adequada para carteira e PCLD; esses dados podem ser inseridos no layout
(ver
[`gr_layout_modelo()`](https://alexsandroprado.github.io/mager/reference/gr_layout_modelo.md)).

## Examples

``` r
if (FALSE) { # \dontrun{
p <- cvm_painel(2014:2025)
bancos <- cvm_painel_financeiras(2014:2025, firmas = unique(p$firma[p$eh_financeira]))
} # }
```
