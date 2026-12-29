# Monta o painel firma-ano a partir da DFP

Baixa (se necessário) e lê as DFPs dos anos pedidos e monta um painel
com uma linha por companhia e ano, com as contas usadas pelos modelos de
accruals, já no formato do layout (ver
[`gr_layout_modelo()`](https://alexsandroprado.github.io/mager/reference/gr_layout_modelo.md)).

## Usage

``` r
cvm_painel(
  anos,
  tipo = c("con_ind", "con", "ind"),
  apenas_categoria_A = TRUE,
  pasta = cvm_pasta_cache(),
  baixar = TRUE,
  valores = c("originais", "reapresentados"),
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

- tipo:

  `"con_ind"` (padrão), `"con"` ou `"ind"`. Ver
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md).

- apenas_categoria_A:

  Se `TRUE` (padrão), mantém só companhias Categoria A.

- pasta:

  Pasta dos arquivos. Padrão:
  [`cvm_pasta_cache()`](https://alexsandroprado.github.io/mager/reference/cvm_pasta_cache.md).

- baixar:

  Se `TRUE`, baixa os arquivos que faltarem e atualiza os desatualizados
  (ver
  [`cvm_baixar_dfp()`](https://alexsandroprado.github.io/mager/reference/cvm_baixar_dfp.md)).

- valores:

  `"originais"` (padrão), valores como publicados na DFP do próprio ano,
  ou `"reapresentados"`, valores do comparativo da DFP do ano seguinte.
  Ver a seção "Valores originais ou reapresentados".

- ativo_minimo:

  Ativo total mínimo, em reais, para a firma-ano entrar no painel
  (padrão: 1000). Abaixo disso, os valores são tratados como simbólicos
  (DFPs de preenchimento). Use `0` para não excluir nenhuma firma-ano
  por esse critério.

## Value

Tibble com uma linha por firma-ano. O atributo `fontes_cvm` lista os
arquivos da CVM usados, com o identificador da versão de cada um (ver
[`cvm_fontes()`](https://alexsandroprado.github.io/mager/reference/cvm_fontes.md)).

## Tratamentos aplicados

- Valores em reais (coluna `ESCALA_MOEDA` aplicada).

- Linhas repetidas nos arquivos da CVM lidas uma só vez (ver
  [`cvm_ler_demonstracao()`](https://alexsandroprado.github.io/mager/reference/cvm_ler_demonstracao.md)).

- Consolidado quando existir, individual caso contrário (`tipo`).

- Uma linha por companhia e ano: quando o arquivo traz dois exercícios
  correntes da mesma companhia (um deles encerrado em data
  intermediária), fica o de encerramento mais recente.

- Exercícios que não cobrem 12 meses (menos de 350 ou mais de 380 dias)
  têm os fluxos (receita, custos, despesas, lucro e CFO) anulados,
  porque não são anuais; o balanço é mantido, pois continua válido como
  saldo de t-1. A duração vem das datas da DRE e precisa ser confirmada
  pelo intervalo entre o balanço do exercício e o comparativo: várias
  companhias informam a data de início errada (1º de dezembro, por
  exemplo) em exercícios anuais.

- `estoques` soma os estoques do circulante (1.01.04) e os do realizável
  a longo prazo (conta "Estoques" do grupo 1.02.01, cujo código passou
  de 1.02.01.04 para 1.02.01.05 em 2018).

- Custos (`custo_vendas`, conta 3.02) e despesas (`despesas_vendas`,
  3.04.01, e `despesas_administrativas`, 3.04.02) mantêm o sinal da DRE
  (negativos);
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md)
  usa o valor absoluto.

- Companhias sem setor no cadastro são excluídas; com
  `apenas_categoria_A = TRUE`, também as que não são Categoria A
  (emissoras só de dívida, muitas delas veículos sem operação própria).

- Firmas-ano com ativo total abaixo de `ativo_minimo` (padrão: R\$
  1.000) são excluídas. Algumas companhias entregam DFPs de
  preenchimento, com valores simbólicos em todas as contas (a GLOBAL
  BRASIL SA, código CVM 19402, informou R\$ 1 de ativo, receita, lucro e
  CFO em 2010 e 2011). Essas linhas passam pelo filtro de receita
  positiva de
  [`gr_preparar()`](https://alexsandroprado.github.io/mager/reference/gr_preparar.md)
  e, como o termo 1/A dos modelos explode, dominam as regressões
  estimadas sem winsorização. Como os anos vizinhos deixam de ser
  consecutivos, a firma-ano seguinte também perde as defasagens.

- `eh_financeira` marca instituições financeiras pelo setor do cadastro
  ou pelo plano de contas da DRE; elas não devem entrar nos modelos da
  família Jones (ver
  [`cvm_painel_financeiras()`](https://alexsandroprado.github.io/mager/reference/cvm_painel_financeiras.md)
  e
  [`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md)).

- `setor` agrupa holdings no setor operacional; o rótulo original fica
  em `setor_cadastro`.

## Valores originais ou reapresentados

Por padrão (`valores = "originais"`), cada firma-ano traz os valores da
DFP do próprio ano, como foram publicados. É a escolha usual em
pesquisas de gerenciamento de resultados, pois são os números que o
mercado conheceu e que refletem as escolhas dos gestores naquela data.
Bases comerciais costumam usar os valores reapresentados, que a
companhia publica como comparativo na DFP do ano seguinte (após correção
de erro, mudança de política contábil, operação descontinuada ou
reclassificação); por isso, alguns valores diferem dos dessas bases.

Com `valores = "reapresentados"`, as contas de cada ano passam a vir do
comparativo (`PENÚLTIMO`) da DFP do ano seguinte, desde que seja o mesmo
exercício e a mesma origem (consolidado ou individual); o comparativo
recebe a correção de escala do documento em que está. Contas sem
comparativo, comparativos sem ativo total positivo (zerados ou em outro
plano de contas) e o último ano de `anos` (que não tem DFP seguinte no
painel) ficam com os valores originais. A coluna `reapresentado` indica
as firmas-ano em que alguma conta mudou. A regra de exercícios com menos
de 12 meses continua valendo.

## Examples

``` r
if (FALSE) { # \dontrun{
painel <- cvm_painel(2014:2025)
# Valores reapresentados (comparativo da DFP seguinte), como em bases
# comerciais
painel_r <- cvm_painel(2014:2025, valores = "reapresentados")
} # }
```
