# Prepara as variáveis dos modelos de accruals

Recebe um painel firma-ano com as contas em valores (o formato de
[`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
ou do layout de
[`gr_layout_modelo()`](https://alexsandroprado.site/mager/reference/gr_layout_modelo.md))
e calcula as variáveis de todos os modelos.

## Uso

``` r
gr_preparar(
  dados,
  exigir_receita_positiva = TRUE,
  winsorizar = 0.01,
  excluir_financeiras = TRUE
)
```

## Argumentos

- dados:

  Painel firma-ano. Colunas obrigatórias: `firma`, `ano`, `setor`,
  `ativo_total`, `contas_receber`, `imobilizado`, `receita`,
  `lucro_liquido`, `cfo`. Para Dechow-Dichev e McNichols também:
  `ativo_circulante`, `caixa`, `passivo_circulante`, `emprestimos_cp` e,
  se houver, `aplicacoes_cp` (ausente é tratado como zero). Para
  Roychowdhury e Paulo também: `estoques` (circulante e longo prazo),
  `custo_vendas` e ao menos uma de `despesas_vendas` e
  `despesas_administrativas` (a ausente vale zero); para Paulo, também
  `intangivel`. Opcionais: `fonte`, `eh_financeira`.

- exigir_receita_positiva:

  Se `TRUE` (padrão), mantém só firmas-ano com receita positiva em t e
  t-1. Os modelos da família Jones explicam os accruals pela receita;
  firmas inativas ou pré-operacionais geram razões extremas e não têm
  "accruals normais" a modelar.

- winsorizar:

  Proporção para winsorização em cada cauda (padrão 0,01); use 0 para
  não winsorizar.

- excluir_financeiras:

  Se `TRUE` e houver a coluna `eh_financeira`, exclui as instituições
  financeiras.

## Valor

Tibble com as variáveis dos modelos.

## Variáveis calculadas

Accruals totais pela abordagem do fluxo de caixa (Hribar e Collins,
2002): `ta = lucro_liquido - cfo`. Variáveis de fluxo são divididas pelo
ativo total de t-1 (Jones, 1991), para reduzir a heterocedasticidade
ligada ao porte: `ta_esc`, `drec_esc` (ΔReceita), `dcr_esc` (ΔContas a
Receber), `ppe_esc` (Imobilizado), `cfo_esc` e `roa`. O termo `inv_at1`
é 1/Ativo(t-1) com o ativo em milhões da unidade dos dados (R\$ milhões
com os dados da CVM, que estão em reais), para evitar problemas
numéricos; a unidade só reescala o coeficiente desse termo e não altera
os resíduos.

A variação do lucro sobre o ativo de t-1 (`dlucro_esc`) não entra nos
modelos: serve para
[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md).

Para Dechow-Dichev e McNichols, os accruals de capital de giro são
calculados pela abordagem do balanço, como em Francis et al. (2005): ΔWC
= (ΔAtivo Circulante - ΔCaixa e Aplicações) - (ΔPassivo Circulante -
ΔEmpréstimos CP). As aplicações financeiras de curto prazo entram como
caixa, pois a variável de caixa dessa abordagem abrange os investimentos
de curto prazo. Todas as variáveis desses modelos (`wca_dd`,
`cfo_tm1_dd`, `cfo_t_dd`, `cfo_tp1_dd`, `drec_dd`, `ppe_dd`) são
divididas pelo ativo médio de t.

Para Roychowdhury (2006) e Paulo (2007), divididas pelo ativo total de
t-1: receita (`rec_esc`), receita de t-1 (`rec_t1_esc`), variação da
receita de t-2 para t-1 (`drec_t1_esc`), intangível (`int_esc`), custos
de produção (`prod_esc`, custo dos produtos vendidos mais a variação dos
estoques), despesas com vendas, gerais e administrativas (`desp_esc`) e
o quadrado do ROA (`roa2`). As variáveis defasadas do modelo de Paulo
são divididas pelo ativo total de t-2: variação do lucro de t-2 para t-1
(`dlucro_t1`), CFO de t-1 (`cfo_t1_esc`) e accruals totais de t-1
(`ta_t1_esc`); `d_dlucro_t1` vale 1 quando `dlucro_t1` é negativo, e
`dlucro_x_d` é o produto das duas; o quadrado do ROA é o quadrado do
lucro dividido pelo ativo de t-1. Custos e despesas entram em valor
absoluto (vale o sinal da DRE ou valores positivos). Estoques,
intangível e despesas vazios em todos os anos de uma firma são tratados
como zero (a firma não tem a conta); vazios só em parte dos anos, como
ausentes.

Para os modelos de Kasznik (1999), Pae (2005), Ball e Shivakumar (2006)
e Dechow et al. (2012), divididas pelo ativo total de t-1: variação da
receita menos variação das contas a receber (`drec_dcr_esc`), variação
do CFO (`dcfo_esc`), CFO de t-1 (`cfo_tm1_esc`) e accruals totais de t-1
(`ta_tm1_esc`); `d_cfo_neg` vale 1 quando o CFO de t é negativo, e
`cfo_x_dneg` é o produto de `cfo_esc` por `d_cfo_neg`. No modelo de
Dechow et al. (2012), os accruals de t-1 são divididos pelo ativo de t-2
(`ta_t1_esc`), como no modelo de Paulo. As medidas de suavização de
Leuz, Nanda e Wysocki (2003) usam a variação dos accruals totais sobre o
ativo de t-1 (`dta_esc`).

Defasagens só são aceitas entre anos consecutivos e, se houver a coluna
`fonte`, entre demonstrações da mesma origem (consolidado ou
individual).

## Referências

Hribar, P., & Collins, D. W. (2002). Errors in estimating accruals:
Implications for empirical research. *Journal of Accounting Research*,
40(1), 105-134.

Roychowdhury, S. (2006). Earnings management through real activities
manipulation. *Journal of Accounting and Economics*, 42(3), 335-370.

## Exemplos

``` r
dados <- gr_dados_exemplo()
prep <- gr_preparar(dados)
```
