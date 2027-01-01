# Metodologia do pacote MAGER

## 1 INTRODUÇÃO

O gerenciamento de resultados consiste no uso do julgamento gerencial na
elaboração das demonstrações contábeis e na estruturação de transações
com o propósito de alterar os relatórios financeiros, seja para induzir
os usuários a erro quanto ao desempenho econômico da entidade, seja para
influenciar resultados contratuais que dependem dos números contábeis
divulgados (Healy; Wahlen, 1999). Tendo em vista que a intenção do
gestor não é observável, a literatura empírica recorre aos *accruals*
discricionários como proxy do fenômeno, isto é, à parcela dos *accruals*
que não é explicada pelos determinantes econômicos considerados
“normais” em um modelo de expectativa (Jones, 1991; Dechow; Sloan;
Sweeney, 1995). No Brasil, essa abordagem consolidou-se a partir dos
estudos de Martinez (2001) e Paulo (2007), que aplicaram e compararam os
modelos operacionais de detecção às companhias abertas brasileiras; o
segundo propôs, ainda, um modelo próprio, que controla os efeitos do
gerenciamento por meio das decisões operacionais sobre os *accruals*
(seção 6.8).

Este documento descreve os procedimentos metodológicos implementados no
pacote MAGER (Mensuração e Análise do Gerenciamento de Resultados),
desde a coleta das Demonstrações Financeiras Padronizadas (DFP) no
Portal de Dados Abertos da Comissão de Valores Mobiliários (CVM) até a
estimação dos modelos, a inferência estatística e a análise das medidas
obtidas (seção 10). O objetivo é documentar, de forma reprodutível, cada
decisão adotada no tratamento dos dados e na especificação dos modelos,
de modo que o texto possa servir de base para a seção de procedimentos
metodológicos de trabalhos que utilizem o pacote. Nesse sentido,
recomenda-se que o pesquisador informe os parâmetros efetivamente
empregados (período, critérios de amostra e número mínimo de
observações), sobretudo quando diferirem dos valores-padrão aqui
descritos.

## 2 FONTE E COLETA DOS DADOS

Os dados contábeis provêm do conjunto “Companhias Abertas: Documentos:
Formulário de Demonstrações Financeiras Padronizadas (DFP)”,
disponibilizado anualmente pela CVM em arquivos compactados (CVM,
2026a). Cada arquivo reúne, em formato CSV, o Balanço Patrimonial Ativo
(BPA) e Passivo (BPP), a Demonstração do Resultado (DRE) e a
Demonstração dos Fluxos de Caixa pelos métodos direto (DFC_MD) e
indireto (DFC_MI), entre outras demonstrações, nas versões consolidada e
individual. Ademais, o setor de atividade e a categoria de registro de
cada companhia são obtidos do cadastro de companhias abertas (CVM,
2026b). O download e a leitura são realizados pelas funções
[`cvm_baixar_dfp()`](https://alexsandroprado.site/mager/reference/cvm_baixar_dfp.md),
[`cvm_baixar_cadastro()`](https://alexsandroprado.site/mager/reference/cvm_baixar_cadastro.md)
e
[`cvm_ler_demonstracao()`](https://alexsandroprado.site/mager/reference/cvm_ler_demonstracao.md),
e o painel firma-ano é montado por
[`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md).
Tendo em vista que a CVM continua atualizando os arquivos depois de
publicados, em função de entregas tardias e reapresentações (em dezembro
de 2026, os arquivos de 2022 a 2026, este último ainda parcial, haviam
sido regravados na semana anterior, e o cadastro, no próprio dia), o
pacote verifica, para os arquivos baixados há mais de 30 dias, a data da
versão disponível no portal e os baixa novamente quando há versão mais
recente. Recomenda-se, por isso, registrar a data da coleta no trabalho.
Além disso, como as companhias têm até três meses após o encerramento do
exercício para entregar a DFP (CVM, 2022, art. 30), o arquivo do ano
corrente está sempre incompleto, assim como o do ano anterior até abril;
o pacote emite um aviso quando esses anos são solicitados.

Cada arquivo anual traz o exercício corrente (“ÚLTIMO”) e o comparativo
do exercício anterior (“PENÚLTIMO”). O pacote utiliza somente o
exercício corrente de cada arquivo, razão pela qual o primeiro ano
baixado serve apenas como referência para as variáveis defasadas em t-1.
De forma análoga, os modelos de Dechow e Dichev (2002) e McNichols
(2002) requerem o fluxo de caixa operacional de t+1, e o de Kang e
Sivaramakrishnan (1995), por utilizar instrumentos defasados, requer
também os dados de t-2, assim como o de Paulo (2007), o de Dechow *et
al.* (2012) e a equação dos custos de produção de Roychowdhury (2006).
Assim, para cobrir integralmente o período de T1 a T2, recomenda-se
baixar as DFPs de T1 - 1 a T2 + 1, ou de T1 - 2 a T2 + 1 quando se
pretende utilizar esses modelos.

## 3 TRATAMENTO DOS DADOS

### 3.1 Leitura e padronização

Os arquivos da CVM são lidos integralmente como texto e convertidos
coluna a coluna. Esse procedimento é necessário em virtude de o campo de
valores (`VL_CONTA`) utilizar ponto como separador decimal, ao passo que
a leitura com vírgula decimal converteria os códigos de conta em números
(o código “1.01.03” passaria a 10103) e impediria a localização das
contas. Além disso, os valores são convertidos para reais conforme o
campo `ESCALA_MOEDA`, que indica divulgação em milhares (“MIL”) ou em
unidades (“UNIDADE”); na DFP de 2025, dez das 443 companhias com
demonstrações consolidadas adotavam a segunda opção. Ressalta-se,
contudo, que esse campo nem sempre é coerente: algumas companhias
declaram “UNIDADE” com valores em milhares, ou o contrário, em um ou
mais anos, o que divide ou multiplica por mil todas as contas do
documento (por exemplo, a Portuense Ferragens na DFP de 2019 e a Nova
Transportadora do Sudeste de 2017 a 2023). Para identificar esses casos,
compara-se o ativo total de cada documento com o comparativo do
documento do ano seguinte, que repete a mesma data, e com a própria
sequência do ativo: quando ambos indicam um salto de cerca de mil vezes,
prevalece a escala dos documentos declarados em “MIL”, adotada por quase
todas as companhias, e, na falta destes, a mais frequente; em caso de
empate, os valores são anulados. Exige-se a confirmação pela sequência
do ativo porque, em alguns casos, apenas o comparativo é copiado sem
conversão, e os documentos estão corretos. Nas DFPs de 2014 a 2025, 63
firmas-ano de 35 companhias foram corrigidas, 26 delas usadas na amostra
de referência (como ano corrente ou defasagem). Por fim, se o arquivo
contiver mais de uma versão do mesmo documento, em razão de
reapresentação, mantém-se a mais recente; nos arquivos consultados,
contudo, cada documento constava em uma única versão.

Outra forma de reapresentação é mais frequente: ao publicar a DFP de um
ano, a companhia pode alterar o comparativo do ano anterior, em virtude
de correção de erro, mudança de política contábil, operação
descontinuada ou reclassificação de contas. Por padrão, o pacote utiliza
os valores originais, isto é, os publicados na DFP do próprio ano, que
são os números conhecidos pelo mercado naquela data e que refletem as
escolhas dos gestores no momento da divulgação. Bases comerciais
costumam adotar os valores reapresentados, o que explica parte das
diferenças em relação a elas. Com
`cvm_painel(valores = "reapresentados")`, as contas de cada ano passam a
vir do comparativo da DFP do ano seguinte, desde que se refiram ao mesmo
exercício e à mesma origem (consolidado ou individual) e que o
comparativo tenha ativo total positivo; nos demais casos, e no último
ano do painel, mantêm-se os valores originais. Nas DFPs de 2014 a 2025,
1.611 das 5.379 firmas-ano tiveram ao menos uma conta alterada pelo
comparativo seguinte, com maior frequência no fluxo de caixa operacional
(13,3% das firmas-ano), nas despesas administrativas (8,9%), no ativo
total e no custo dos produtos vendidos (7,7% cada) e na receita (6,7%).
Em uma conferência com os valores do Yahoo Finance para 52 grandes
companhias, a proporção de valores com diferença de até 0,5% passou de
94,6%, com os valores originais, para 97,8%, com os reapresentados.

Os arquivos da CVM também contêm linhas repetidas. Nas DFPs de 2018 a
2025, exceto a de 2020, de 2 a 20 companhias por ano (11 em 2022 e 20 em
2023) tiveram linhas, em geral a demonstração inteira, gravadas mais de
uma vez no mesmo arquivo, o que, sem tratamento, duplicaria a receita, o
lucro, o ativo e o fluxo de caixa dessas companhias. Dessa forma, (i)
linhas idênticas são consideradas uma única vez; (ii) quando o mesmo
exercício consta de dois documentos, com datas de referência distintas,
prevalece o mais recente; (iii) quando o mesmo exercício aparece com
duas datas de início, prevalece o período mais longo; e (iv) quando a
mesma conta apresenta valores divergentes no mesmo documento, sem
indicação de qual é o correto, a conta é tratada como ausente, situação
que alcançou até seis companhias por ano no período.

### 3.2 Demonstrações consolidadas e individuais

Companhias sem controladas não elaboram demonstrações consolidadas e,
por isso, constam apenas dos arquivos individuais. Na DFP de 2025, por
exemplo, 222 companhias com plano de contas comercial divulgaram somente
demonstrações individuais. Dessa forma, o pacote adota, por padrão, as
demonstrações consolidadas quando disponíveis e as individuais nos
demais casos, com decisão única por companhia e data de encerramento,
aplicada a todas as demonstrações. Considera-se disponível o balanço
consolidado com algum valor diferente de zero, uma vez que algumas
companhias entregam o consolidado zerado (dez casos entre 2022 e 2025),
situação em que prevalece o individual. A decisão conjunta evita que se
combinem bases distintas da mesma companhia, o que ocorreria, por
exemplo, nas entidades que apresentam a DFC consolidada pelo método
direto e a individual pelo método indireto, caso em que o fluxo de caixa
operacional seria computado duas vezes.

A origem de cada observação (“con” ou “ind”) é registrada, e as
variáveis defasadas somente são calculadas quando t e t-1 provêm da
mesma base. Essa restrição evita que a variação da receita, por exemplo,
compare a receita individual de um exercício com a consolidada do
seguinte, situação verificada em 2 a 14 companhias da amostra por ano
entre 2015 e 2025, sobretudo em função de aquisições de controladas.

### 3.3 Extração das contas

Para as empresas não financeiras, os primeiros níveis do plano de contas
da DFP são padronizados pela CVM, o que permite extrair cada conta pelo
seu código, conforme o Quadro 1. Ressalta-se que o plano de contas é
hierárquico (a conta 1.01.03 é a soma das contas 1.01.03.01 e
1.01.03.02), de modo que a extração por código evita a dupla contagem
que ocorreria com a soma de contas identificadas pela descrição. A única
exceção é o estoque do realizável a longo prazo, cujo código mudou em
2018 e que, por isso, é localizado pela descrição, restrita às contas de
nível 4 do grupo 1.02.01 (nota do Quadro 1).

**Quadro 1 - Contas da DFP utilizadas pelos modelos**

| Variável | Conta | Código |
|----|----|----|
| `ativo_total` | Ativo Total | 1 |
| `ativo_circulante` | Ativo Circulante | 1.01 |
| `caixa` | Caixa e Equivalentes de Caixa | 1.01.01 |
| `aplicacoes_cp` | Aplicações Financeiras | 1.01.02 |
| `contas_receber` | Contas a Receber | 1.01.03 |
| `estoques` | Estoques (circulante e realizável a longo prazo) | 1.01.04 e 1.02.01.04 ou 1.02.01.05^(a) |
| `imobilizado` | Imobilizado | 1.02.03 |
| `intangivel` | Intangível | 1.02.04 |
| `passivo_circulante` | Passivo Circulante | 2.01 |
| `emprestimos_cp` | Empréstimos e Financiamentos | 2.01.04 |
| `receita` | Receita de Venda de Bens e/ou Serviços | 3.01 |
| `custo_vendas` | Custo dos Bens e/ou Serviços Vendidos | 3.02 |
| `despesas_vendas` | Despesas com Vendas | 3.04.01 |
| `despesas_administrativas` | Despesas Gerais e Administrativas | 3.04.02 |
| `lucro_liquido` | Lucro/Prejuízo do Período | 3.11 |
| `cfo` | Caixa Líquido das Atividades Operacionais | 6.01 |

Fonte: elaborado pelo autor (2026).

Nota: ^(a) o estoque do realizável a longo prazo, relevante nas
incorporadoras, passou do código 1.02.01.04 para o 1.02.01.05 em 2018, e
algumas companhias mantiveram o plano anterior; por isso, ele é
localizado pela descrição (“Estoques”) entre as contas do grupo 1.02.01.

Os custos e as despesas mantêm o sinal da DRE (negativo) no painel e
entram nos modelos em valor absoluto. Estoques, intangível e despesas
vazios em todos os anos de uma companhia são tratados como zero, pois
indicam que a companhia não possui a conta (como os estoques em empresas
de serviços); vazios apenas em parte dos anos, são tratados como
ausentes.

### 3.4 Exercícios irregulares

Algumas companhias apresentam, no mesmo arquivo anual, dois exercícios
correntes com datas de encerramento distintas, um deles encerrado em
data intermediária (por exemplo, de janeiro a março e de janeiro a
dezembro de 2023), situação observada em até cinco companhias por ano no
período. Nesses casos, mantém-se uma única observação por firma-ano,
correspondente ao encerramento mais recente.

Além disso, os exercícios que não cobrem 12 meses (menos de 350 ou mais
de 380 dias) têm os fluxos do exercício (receita, custos, despesas,
lucro e fluxo de caixa operacional) anulados, uma vez que não
correspondem a um período anual. A duração é obtida das datas da DRE,
mas várias companhias informam a data de início de forma incorreta em
exercícios anuais (por exemplo, 1º de dezembro em vez de 1º de janeiro),
embora a receita tenha a magnitude anual. Por esse motivo, o exercício
somente é tratado como não anual quando o intervalo entre o balanço do
exercício e o balanço comparativo do mesmo documento também difere de 12
meses, ou quando não há balanço comparativo, o que resultou em até oito
casos por ano. O balanço desses exercícios é preservado, pois continua
válido como saldo de t-1 para o exercício seguinte. O mesmo tratamento é
aplicado às instituições financeiras. Por fim, 15 companhias da
Categoria A, como São Martinho, Raízen, Camil e BrasilAgro, encerram o
exercício social fora de dezembro (em geral, em março ou junho); elas
entram com o ano de encerramento do exercício e são agrupadas com as
demais no mesmo setor e ano, somando 73 observações de 11 companhias na
amostra de referência.

### 3.5 Instituições financeiras

Bancos, seguradoras e demais instituições financeiras adotam planos de
contas próprios, nos quais os códigos do Quadro 1 assumem outro
significado (o código 1.02.03, por exemplo, deixa de representar o
imobilizado). Por esse motivo, essas entidades são identificadas (i)
pelo setor de atividade informado no cadastro ou (ii) pelo plano de
contas efetivamente utilizado na DRE, cuja conta 3.01 passa a designar
receitas da intermediação financeira ou das atividades seguradoras. O
segundo critério mostrou-se necessário porque companhias como a Sul 116
Participações (e, na Categoria B, fora do painel padrão, a XP
Investimentos) utilizam o plano de contas de instituição financeira,
embora constem do cadastro como empresas de participação. As
instituições financeiras são excluídas dos modelos da família Jones e
analisadas por modelo específico (seção 6.12).

## 4 DEFINIÇÃO DA AMOSTRA

A amostra dos modelos de *accruals* é composta pelas observações
firma-ano que atendem, simultaneamente, aos seguintes critérios: (i)
companhia registrada na Categoria A, isto é, autorizada a negociar
ações; (ii) companhia não financeira; (iii) setor de atividade informado
no cadastro; (iv) ativo total de, no mínimo, R\$ 1.000 (argumento
`ativo_minimo` de
[`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md));
(v) receita positiva em t e em t-1; (vi) dados de t-1 disponíveis no
exercício imediatamente anterior e na mesma base de consolidação; e
(vii) grupo de estimação com, no mínimo, dez observações completas (30
no modelo de Paulo, seção 6.8). As variáveis contínuas são winsorizadas
a 1% em cada cauda.

O critério (iv) exclui as DFPs de preenchimento, entregues com valores
simbólicos. A GLOBAL BRASIL SA (código CVM 19402), por exemplo, informou
R\$ 1 de ativo total, receita, lucro e fluxo de caixa operacional em
2010 e 2011; como a receita é positiva, a observação de 2011 atendia aos
demais critérios, e o termo \\1/A\_{t-1}\\, com o ativo em R\$ milhões,
valia 1.000.000, contra a média de 0,008 nas demais firmas-ano de 2011 a
2015. Com a winsorização, o efeito sobre as estimativas é pequeno, mas,
em regressões sem winsorização, essa única observação passava a dominar
o ajuste (seção 9.3). Nas DFPs de 2010 a 2021, o critério exclui dez
firmas-ano de companhias da Categoria A com setor informado, das quais
apenas as duas da companhia citada tinham receita positiva; nas de 2014
a 2025, o critério exclui quatro firmas-ano, nenhuma delas presente na
amostra de estimação da seção 8, cujos resultados permanecem
inalterados.

Os critérios (i) e (v) mostraram-se determinantes para a qualidade das
estimativas. Em teste com as DFPs de 2019 a 2023, sem esses critérios,
ingressavam na amostra emissoras exclusivamente de dívida, sociedades de
propósito específico, companhias inativas e entidades
recém-reestruturadas cujo ativo em t-1 era próximo de zero. Nessa
configuração, o percentil de 1% dos *accruals* totais escalonados
atingia -12,7 vezes o ativo, a winsorização deixava de conter os valores
extremos e o coeficiente da variação da receita no modelo de Jones
(1991) tornava-se negativo (-0,995), em sentido oposto ao previsto pela
teoria. Com a aplicação dos critérios, o coeficiente passa a 0,102, os
sinais retornam ao esperado e os *accruals* passam a concentrar-se no
intervalo de -1 a 1. Ressalta-se que a categoria e o setor são obtidos
do cadastro vigente, sem filtragem pela situação atual da companhia, o
que introduziria viés de sobrevivência.

Quanto aos grupos de estimação, o cadastro da CVM distingue as empresas
de participação (“Emp. Adm. Part. - Energia Elétrica”) das operadoras do
mesmo setor (“Energia Elétrica”). Como os modelos são estimados por
setor-ano, essa fragmentação produz grupos com menos de dez observações:
com os dados de 2014 a 2025, os 46 rótulos setoriais deixariam sem
estimativa 33% das observações. Assim, as empresas de participação são
agrupadas ao setor operacional correspondente, exceto as classificadas
como “Sem Setor Principal”, que permanecem como grupo próprio, o que
resulta em 26 grupos e reduz a perda a 15%. O rótulo original é
preservado na variável `setor_cadastro`.

## 5 MENSURAÇÃO DOS ACCRUALS

### 5.1 Accruals totais

Os *accruals* totais são calculados pela abordagem do fluxo de caixa,
menos sujeita aos erros de mensuração da abordagem do balanço em
períodos com fusões, aquisições e operações descontinuadas (Hribar;
Collins, 2002):

\\TA\_{it} = LL\_{it} - CFO\_{it} \qquad (1)\\

em que \\TA\_{it}\\ representa os *accruals* totais da firma \\i\\ no
ano \\t\\, \\LL\_{it}\\ o lucro líquido e \\CFO\_{it}\\ o fluxo de caixa
operacional. O lucro líquido corresponde à conta 3.11 da DRE, que inclui
o resultado de operações descontinuadas (conta 3.10). Hribar e Collins
(2002) utilizam o lucro antes de itens extraordinários e de operações
descontinuadas, com o fluxo de caixa ajustado da mesma forma; como a DFC
padronizada não tem conta própria para os fluxos de caixa dessas
operações, excluí-las apenas do lucro tornaria as duas medidas
inconsistentes. Na amostra de referência, 335 das 3.789 observações têm
resultado de operações descontinuadas diferente de zero, e em 31 ele
supera 5% do ativo de t-1. Nos modelos da família Jones, as variáveis de
fluxo e o imobilizado são divididos pelo ativo total de t-1,
procedimento adotado desde Jones (1991) para mitigar a
heterocedasticidade associada ao porte. O termo \\1/A\_{i,t-1}\\ é
calculado com o ativo em milhões de reais (ou em milhões da unidade
adotada, quando os dados são inseridos pelo layout), o que evita
problemas numéricos na estimação por variáveis instrumentais e altera
apenas a escala do respectivo coeficiente, sem efeito sobre os resíduos;
como as demais variáveis contínuas, o termo é winsorizado, uma vez que
poucas firmas de ativo muito pequeno dominariam o coeficiente.

### 5.2 Accruals de capital de giro

Os modelos de Dechow e Dichev (2002) e McNichols (2002) são definidos
para os *accruals* de capital de giro, que se convertem em caixa no
prazo de até um ano, e não para os *accruals* totais. Estes são
calculados pela abordagem do balanço, conforme Francis *et al.* (2005):

\\\Delta WC\_{it} = (\Delta AC\_{it} - \Delta CxAp\_{it}) - (\Delta
PC\_{it} - \Delta EmpCP\_{it}) \qquad (2)\\

em que \\\Delta AC\\ representa a variação do ativo circulante, \\\Delta
CxAp\\ a variação do caixa e equivalentes somados às aplicações
financeiras de curto prazo, \\\Delta PC\\ a variação do passivo
circulante e \\\Delta EmpCP\\ a variação dos empréstimos e
financiamentos de curto prazo. As aplicações financeiras são tratadas
como caixa, em consonância com a variável de caixa da abordagem do
balanço, que abrange os investimentos de curto prazo. No mercado
brasileiro, essa distinção é relevante: na DFP de 2025, entre as 400
companhias não financeiras da Categoria A, as aplicações financeiras de
curto prazo equivaliam, em termos agregados, a 54% do caixa (mediana de
3,7% por companhia) e o superavam em 102 companhias. Nesses modelos,
todas as variáveis são divididas pelo ativo total médio de t.

## 6 MODELOS DE ACCRUALS DISCRICIONÁRIOS

### 6.1 Jones (1991)

No modelo de Jones (1991), os *accruals* normais são explicados pela
variação da receita, que reflete o nível de atividade, e pelo
imobilizado, que gera a despesa de depreciação:

\\\frac{TA\_{it}}{A\_{i,t-1}} = \alpha_0 + \alpha_1
\frac{1}{A\_{i,t-1}} + \alpha_2 \frac{\Delta REV\_{it}}{A\_{i,t-1}} +
\alpha_3 \frac{PPE\_{it}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (3)\\

em que \\\Delta REV\_{it}\\ representa a variação da receita e
\\PPE\_{it}\\ o imobilizado. O resíduo \\\varepsilon\_{it}\\ corresponde
ao *accrual* discricionário (`da_jones`). Espera-se \\\alpha_2 \> 0\\ e
\\\alpha_3 \< 0\\. A especificação original não contém intercepto; o
pacote o inclui por padrão, em conformidade com Kothari, Leone e Wasley
(2005), e oferece a forma original pelo argumento `intercepto = FALSE`.

### 6.2 Jones Modificado (Dechow; Sloan; Sweeney, 1995)

Dechow, Sloan e Sweeney (1995) argumentam que as vendas a prazo são mais
suscetíveis à manipulação do que as vendas à vista. Assim, os
coeficientes são estimados pela equação (3), e o valor ajustado é
recalculado com a variação da receita deduzida da variação das contas a
receber:

\\\widehat{NDA}\_{it} = \hat\alpha_0 + \hat\alpha_1
\frac{1}{A\_{i,t-1}} + \hat\alpha_2 \frac{\Delta REV\_{it} - \Delta
REC\_{it}}{A\_{i,t-1}} + \hat\alpha_3 \frac{PPE\_{it}}{A\_{i,t-1}}
\qquad (4)\\

de modo que o *accrual* discricionário (`da_jones_mod`) é a diferença
entre \\TA\_{it}/A\_{i,t-1}\\ e \\\widehat{NDA}\_{it}\\.

### 6.3 Kothari, Leone e Wasley (2005)

O desempenho operacional correlaciona-se com os *accruals* por razões
econômicas, e não discricionárias, o que leva os modelos anteriores a
rejeitar com frequência excessiva a hipótese de ausência de
gerenciamento em amostras com desempenho atípico. Por esse motivo,
Kothari, Leone e Wasley (2005) propõem controlar o retorno sobre o ativo
(ROA):

\\\frac{TA\_{it}}{A\_{i,t-1}} = \beta_0 + \beta_1 \frac{1}{A\_{i,t-1}} +
\beta_2 \frac{\Delta REV\_{it}}{A\_{i,t-1}} + \beta_3
\frac{PPE\_{it}}{A\_{i,t-1}} + \beta_4 ROA\_{it} + \varepsilon\_{it}
\qquad (5)\\

O resíduo é o *accrual* discricionário (`da_kothari`). Ressalta-se que,
como \\TA\_{it} = LL\_{it} - CFO\_{it}\\, o \\ROA\_{it}\\ contém o lucro
que compõe a variável dependente, inclusive a sua parcela
discricionária, de modo que parte do ganho de poder explicativo é
mecânica e o modelo pode absorver parte do gerenciamento. Por esse
motivo, o pacote oferece também o ROA de t-1
(`gr_kothari(dados, roa = "t-1")`), que evita esse componente ao custo
de controlar pior o desempenho corrente.

Kothari, Leone e Wasley (2005) propõem, ainda, uma alternativa à
inclusão do ROA na regressão: o pareamento por desempenho, em que se
subtrai do *accrual* discricionário de cada firma-ano o de outra firma
do mesmo setor e ano com o ROA mais próximo:

\\DA^{P}\_{it} = DA\_{it} - DA\_{jt}, \quad j = \arg\min\_{k \ne i}
\left\| ROA\_{it} - ROA\_{kt} \right\| \qquad (6)\\

O pareamento não impõe forma linear à relação entre desempenho e
*accruals* e remove o componente comum às duas firmas, ao custo de
acumular os erros de estimação de ambas, razão pela qual a medida tende
a ser mais ruidosa. No pacote, a função
[`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md)
aplica a Equação (6) a qualquer medida (por padrão, ao Jones
Modificado), com o ROA de t ou de t-1 (argumento `roa`), com reposição
e, em caso de empate, escolhendo a firma de menor ROA;
[`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
inclui o Jones Modificado pareado pelo ROA de t (`da_pareado`).
Diferentemente dos resíduos, a média da medida pareada não é nula por
construção em cada setor-ano.

### 6.4 Kang e Sivaramakrishnan (1995)

Nos modelos anteriores, a receita e o imobilizado entram como
regressores contemporâneos, embora possam ser afetados pelo próprio
gerenciamento, o que caracteriza endogeneidade e torna viesado o
estimador de mínimos quadrados ordinários. Kang e Sivaramakrishnan
(1995) propõem, então, a estimação por variáveis instrumentais. No
pacote, adota-se uma versão simplificada, em que as contas a receber
previstas são dadas por

\\\widehat{REC}\_{it} = REV\_{it} \times
\frac{REC\_{i,t-1}}{REV\_{i,t-1}} \qquad (7)\\

e o modelo

\\\frac{TA\_{it}}{A\_{i,t-1}} = \gamma_0 + \gamma_1
\frac{1}{A\_{i,t-1}} + \gamma_2 \frac{\widehat{REC}\_{it}}{A\_{i,t-1}} +
\gamma_3 \frac{PPE\_{it}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (8)\\

é estimado por mínimos quadrados em dois estágios, com os regressores
instrumentalizados por seus próprios valores em t-1. O resíduo é o
*accrual* discricionário (`da_ks_iv`). O modelo original contempla,
adicionalmente, despesas e depreciação previstas e utiliza saldos de
*accruals* como variável dependente.

Como o modelo tem dois regressores endógenos e dois instrumentos, cada
regressor precisa de variação exógena própria. A estatística F de
primeiro estágio de cada regressor, cujo valor inferior a 10 é o
critério usual para instrumentos fracos (Staiger; Stock, 1997), indica
se os instrumentos explicam cada regressor, mas não se os explicam
separadamente: quando os valores previstos dos dois regressores variam
em conjunto, ambas as estatísticas podem ser elevadas sem que os
coeficientes sejam identificados. Por esse motivo, o pacote exige,
adicionalmente, que a estatística de Cragg e Donald (1993),
correspondente ao menor autovalor da versão matricial do F de primeiro
estágio, atinja 7,03, valor crítico de Stock e Yogo (2005) para uma
distorção máxima de 10% no tamanho de um teste de Wald a 5%, com dois
regressores endógenos e dois instrumentos. Os grupos que não atendem a
ambos os critérios recebem valor ausente, e as estatísticas F
condicionais de Sanderson e Windmeijer (2016), que indicam qual
regressor está fracamente identificado, são reportadas para diagnóstico.

Com os dados da CVM de 2014 a 2025, 42 dos 128 grupos setor-ano com
observações suficientes apresentaram F inferior a 10 em algum regressor
e produziriam resíduos de até 1,33 vez o ativo. Outros 8 grupos, com F
individual entre 10,5 e 388,5, apresentaram estatística de Cragg-Donald
entre 1,87 e 6,71. Em Energia Elétrica em 2022, por exemplo, o F
individual foi de 17,2 para as contas a receber previstas e de 272,4
para o imobilizado, mas os F condicionais de Sanderson e Windmeijer
(2016), que descontam a variação prevista comum aos dois regressores,
foram de 9,7 e 13,1, muito inferiores aos individuais. Restaram 78
grupos, cujo maior resíduo foi de 0,84. Além disso, como o instrumento
de \\\widehat{REC}\_{it}\\ depende das contas a receber e da receita de
t-2, o modelo começa um ano depois dos demais (em 2016, e não em 2015,
com as DFPs de 2014 a 2025). Em consequência, o modelo cobre uma parcela
menor da amostra e é mais adequado como teste de robustez.

### 6.5 Dechow e Dichev (2002)

O modelo de Dechow e Dichev (2002) relaciona os *accruals* de capital de
giro aos fluxos de caixa operacionais passado, presente e futuro:

\\\frac{\Delta WC\_{it}}{\bar A\_{it}} = \delta_0 + \delta_1
\frac{CFO\_{i,t-1}}{\bar A\_{it}} + \delta_2 \frac{CFO\_{it}}{\bar
A\_{it}} + \delta_3 \frac{CFO\_{i,t+1}}{\bar A\_{it}} +
\varepsilon\_{it} \qquad (9)\\

em que \\\bar A\_{it}\\ representa o ativo total médio de t. Espera-se
\\\delta_1 \> 0\\, \\\delta_2 \< 0\\ e \\\delta_3 \> 0\\. A qualidade
dos *accruals* da firma \\i\\ é medida pelo desvio-padrão dos resíduos
ao longo do tempo:

\\AQ_i = \sigma(\hat\varepsilon\_{it}) \qquad (10)\\

de modo que valores maiores indicam pior qualidade. Dechow e Dichev
(2002) estimam a Equação (9) por firma, em séries temporais de, no
mínimo, oito anos, ao passo que Francis *et al.* (2005) a estimam,
acrescida dos regressores de McNichols (2002), em *cross-section* por
setor e ano e calculam \\AQ\\ como o desvio-padrão dos resíduos em
janelas móveis de cinco anos. Nenhuma das duas especificações se ajusta
bem às companhias abertas brasileiras: as séries por firma são curtas, e
muitos grupos setor-ano têm menos de dez firmas. Por esse motivo, o
pacote estima o modelo, por padrão, por setor, com os anos empilhados, e
calcula a medida para firmas com, no mínimo, três resíduos
([`gr_qualidade_accruals()`](https://alexsandroprado.site/mager/reference/gr_qualidade_accruals.md)).
Com os dados da CVM de 2014 a 2025, essa escolha produz resíduos para
3.269 das 3.272 firmas-ano elegíveis e \\AQ\\ para 419 firmas, contra
2.715 firmas-ano e 361 firmas na estimação por setor e ano. A
especificação de Francis *et al.* (2005) pode ser reproduzida com
`gr_mcnichols(grupos = c("setor", "ano"))` e
`gr_qualidade_accruals(janela = 5, coluna = "da_mcnichols")`, que
fornece uma medida por firma-ano, e é recomendável como teste de
robustez.

### 6.6 McNichols (2002)

McNichols (2002) combina o modelo de Dechow e Dichev (2002) com os
regressores de Jones (1991), sob o argumento de que as duas abordagens
são complementares:

\\\frac{\Delta WC\_{it}}{\bar A\_{it}} = \lambda_0 + \lambda_1
\frac{CFO\_{i,t-1}}{\bar A\_{it}} + \lambda_2 \frac{CFO\_{it}}{\bar
A\_{it}} + \lambda_3 \frac{CFO\_{i,t+1}}{\bar A\_{it}} + \lambda_4
\frac{\Delta REV\_{it}}{\bar A\_{it}} + \lambda_5 \frac{PPE\_{it}}{\bar
A\_{it}} + \varepsilon\_{it} \qquad (11)\\

O resíduo é o *accrual* discricionário (`da_mcnichols`). Por medir
*accruals* de capital de giro, seus resultados não são diretamente
comparáveis aos dos modelos de *accruals* totais.

### 6.7 Atividades reais anormais (Roychowdhury, 2006)

Além dos *accruals*, os gestores podem alterar o resultado por meio de
decisões operacionais, como a concessão de descontos e de condições de
crédito que antecipam vendas, a produção acima da demanda para diluir os
custos fixos e o corte de despesas discricionárias (Roychowdhury, 2006).
Essas práticas afetam o fluxo de caixa e não são captadas pelos modelos
de *accruals* discricionários. Para identificá-las, Roychowdhury (2006)
estima os níveis normais dos custos de produção, das despesas
discricionárias e do fluxo de caixa operacional em função da receita:

\\\frac{PROD\_{it}}{A\_{i,t-1}} = \kappa_0 + \kappa_1
\frac{1}{A\_{i,t-1}} + \kappa_2 \frac{S\_{it}}{A\_{i,t-1}} + \kappa_3
\frac{\Delta S\_{it}}{A\_{i,t-1}} + \kappa_4 \frac{\Delta
S\_{i,t-1}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (12)\\

\\\frac{DESP\_{it}}{A\_{i,t-1}} = \mu_0 + \mu_1 \frac{1}{A\_{i,t-1}} +
\mu_2 \frac{S\_{i,t-1}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (13)\\

\\\frac{CFO\_{it}}{A\_{i,t-1}} = \nu_0 + \nu_1 \frac{1}{A\_{i,t-1}} +
\nu_2 \frac{S\_{it}}{A\_{i,t-1}} + \nu_3 \frac{\Delta
S\_{it}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (14)\\

em que \\S\\ representa a receita líquida, \\PROD\\ os custos de
produção, isto é, o custo dos bens e serviços vendidos acrescido da
variação dos estoques (circulantes e de longo prazo), e \\DESP\\ as
despesas com vendas, gerais e administrativas. Os resíduos correspondem
à produção anormal (`ab_prod`), às despesas anormais (`ab_desp`) e ao
fluxo de caixa operacional anormal (`ab_cfo`). Em conformidade com Paulo
e Mota (2019), o pacote calcula também a medida agregada \\REM\_{it} =
Ab\\Prod\_{it} - Ab\\Desp\_{it}\\ (`rem`), cujos valores maiores indicam
decisões operacionais que elevam o resultado. O fluxo de caixa anormal
não integra essa medida, uma vez que as práticas descritas o afetam em
sentidos opostos: os descontos e a superprodução o reduzem, ao passo que
o corte de despesas o eleva, combinação também adotada por Zang (2012).
O pacote oferece, ainda, duas medidas agregadas que incluem o fluxo de
caixa: (i) \\REM^{CD}\_{it} = -Ab\\CFO\_{it} - Ab\\Desp\_{it}\\
(`rem_cfo_desp`), utilizada em estudos que seguem Cohen e Zarowin
(2010), que não soma a produção e o caixa e, assim, não conta duas vezes
a superprodução, que eleva os custos e reduz o caixa; e (ii) a soma dos
três componentes padronizados (média zero e desvio-padrão unitário nas
firmas-ano com os três resíduos), \\REM^{Z}\_{it} = z(-Ab\\CFO\_{it}) +
z(Ab\\Prod\_{it}) + z(-Ab\\Desp\_{it})\\ (`rem_padronizado`), como em
Cohen, Dey e Lys (2008) e Cohen e Zarowin (2010). Em todas as medidas,
valores maiores indicam decisões operacionais que elevam o resultado; a
última, contudo, é expressa em desvios-padrão, e não em proporção do
ativo, e depende da amostra utilizada na padronização. As equações são
estimadas por setor-ano, como em Roychowdhury (2006), que exige,
contudo, no mínimo 15 observações por grupo; o pacote mantém o mínimo de
dez adotado nos demais modelos. Ressalta-se, ainda, que a DFP não
divulga separadamente as despesas com pesquisa e desenvolvimento e com
propaganda, incluídas por Roychowdhury (2006) nas despesas
discricionárias, e que os custos de produção abrangem os custos dos
serviços prestados.

### 6.8 Paulo (2007)

Paulo (2007) propôs um modelo que acrescenta aos regressores da família
Jones variáveis associadas a problemas apontados na literatura: a
correlação entre os *accruals*, o fluxo de caixa operacional e o
resultado contábil, o conservadorismo, a reversão dos *accruals* e o
efeito do gerenciamento por meio das decisões operacionais sobre os
*accruals* totais (Paulo; Mota, 2019). O modelo original utiliza o ativo
diferido, extinto com a adoção das normas internacionais de
contabilidade; Mota (2018) o substitui pelo intangível, e Paulo e Mota
(2019), pela soma do intangível com o ativo diferido. Como o plano de
contas padronizado das DFPs não tem grupo de ativo diferido no período
analisado, as duas adaptações coincidem, e o modelo é dado por

\\\begin{aligned} \frac{TA\_{it}}{A\_{i,t-1}} = {} & \phi_0 + \phi_1
R\_{it} + \phi_2 PPE\_{it} + \phi_3 Int\_{it} + \phi_4 E\_{it} + \phi_5
E\_{it}^2 + \phi_6 \Delta E\_{i,t-1} + \phi_7 D\Delta E\_{i,t-1} \\ & +
\phi_8 \Delta E\_{i,t-1} \times D\Delta E\_{i,t-1} + \phi_9
CFO\_{i,t-1} + \phi\_{10} TA\_{i,t-1} + \gamma_1 Ab\\Prod\_{it} +
\gamma_2 Ab\\Desp\_{it} + \varepsilon\_{it} \qquad (15) \end{aligned}\\

em que \\R\\ representa a receita líquida, \\PPE\\ o imobilizado,
\\Int\\ o intangível e \\E\\ o lucro líquido, todos divididos pelo ativo
total de t-1, de modo que \\E\_{it}\\ corresponde ao ROA e
\\E\_{it}^2\\, ao seu quadrado; \\\Delta E\_{i,t-1}\\ a variação do
lucro de t-2 para t-1, \\CFO\_{i,t-1}\\ o fluxo de caixa operacional de
t-1 e \\TA\_{i,t-1}\\ os *accruals* totais de t-1, divididos pelo ativo
total de t-2; \\D\Delta E\_{i,t-1}\\ uma variável binária igual a 1
quando \\\Delta E\_{i,t-1} \< 0\\ e a 0 nos demais casos; e \\Ab\\Prod\\
e \\Ab\\Desp\\ os resíduos das equações (12) e (13). O resíduo
corresponde ao *accrual* discricionário (`da_paulo`).

Duas diferenças em relação à especificação original devem ser
observadas. Em primeiro lugar, os *accruals* totais são obtidos pela
abordagem do fluxo de caixa (Equação 1), como nos demais modelos do
pacote, ao passo que Paulo (2007) emprega a abordagem do balanço, com a
variação do capital de giro deduzida da depreciação e da amortização.
Consequentemente, o lucro de t, que integra os regressores, compõe a
variável dependente, e parte do ajuste é mecânica, como no modelo de
Kothari, Leone e Wasley (2005) com o ROA de t (seção 6.3). Em segundo
lugar, Mota (2018, p. 57) e Paulo e Mota (2019, p. 223) dividem a
variação do lucro de t-1 pelo ativo total “no início do ano t-2”; o
pacote adota o ativo do fim de t-2, mesmo denominador do fluxo de caixa
e dos *accruals* de t-1.

Quanto à estimação, Mota (2018) emprega, tanto no modelo de Paulo (2007)
quanto nas equações de Roychowdhury (2006), regressões por país e setor,
com os anos empilhados (*pooling of independent cross sections*), e
mantém apenas os setores com ao menos dez observações e teste F
significativo ao nível de 5% (Mota, 2018, p. 74). O pacote segue esse
agrupamento, mas não aplica o filtro do teste F: os resíduos de
Roychowdhury (2006) que entram como regressores são estimados por setor,
com no mínimo dez observações, e não por setor-ano como na seção 6.7, e
o modelo de Paulo (2007), que tem 12 regressores, também é estimado por
setor, mas com no mínimo 30 observações por grupo (argumento
`n_min_paulo`), uma vez que, com 13 parâmetros, grupos menores teriam
poucos graus de liberdade. Em qualquer modelo, grupos sem graus de
liberdade, cujo ajuste seria exato, recebem valor ausente, e não resíduo
nulo. Além disso, como \\\Delta E\_{i,t-1}\\, \\CFO\_{i,t-1}\\ e
\\TA\_{i,t-1}\\ requerem dados de t-2, o modelo começa um ano depois dos
demais, como o de Kang e Sivaramakrishnan (1995).

### 6.9 Modelos com fluxo de caixa operacional

Os modelos da família Jones não controlam a relação entre os *accruals*
e o fluxo de caixa operacional, que é negativa em virtude da função dos
*accruals* de suavizar as oscilações do caixa entre os períodos (Dechow,
1994). Consequentemente, firmas com fluxo de caixa extremo tendem a
apresentar *accruals* discricionários extremos, o que se confirma nos
testes de especificação da seção 8. Nesse sentido, Kasznik (1999)
acrescenta ao Jones Modificado a variação do fluxo de caixa operacional:

\\\frac{TA\_{it}}{A\_{i,t-1}} = \omega_0 + \omega_1
\frac{1}{A\_{i,t-1}} + \omega_2 \frac{\Delta REV\_{it} - \Delta
REC\_{it}}{A\_{i,t-1}} + \omega_3 \frac{PPE\_{it}}{A\_{i,t-1}} +
\omega_4 \frac{\Delta CFO\_{it}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad
(16)\\

em que, diferentemente da Equação (4), a variação das contas a receber é
deduzida da variação da receita na própria regressão, como em Kasznik
(1999). Espera-se \\\omega_4 \< 0\\, e o resíduo corresponde ao
*accrual* discricionário (`da_kasznik`).

Pae (2005), por sua vez, incorpora ao modelo de Jones o fluxo de caixa
operacional de t e de t-1 e os *accruals* totais de t-1:

\\\frac{TA\_{it}}{A\_{i,t-1}} = \pi_0 + \pi_1 \frac{1}{A\_{i,t-1}} +
\pi_2 \frac{\Delta REV\_{it}}{A\_{i,t-1}} + \pi_3
\frac{PPE\_{it}}{A\_{i,t-1}} + \pi_4 \frac{CFO\_{it}}{A\_{i,t-1}} +
\pi_5 \frac{CFO\_{i,t-1}}{A\_{i,t-1}} + \pi_6
\frac{TA\_{i,t-1}}{A\_{i,t-1}} + \varepsilon\_{it} \qquad (17)\\

com todas as variáveis divididas pelo ativo total de t-1. Espera-se
\\\pi_4 \< 0\\; \\\pi_5 \> 0\\, uma vez que *accruals* negativos de t-1
convertem-se em caixa em t; e \\\pi_6 \< 0\\, em virtude da reversão dos
*accruals*. Pae (2005) constata que os fluxos de caixa elevam o poder
explicativo e preditivo do modelo de Jones, ao passo que os *accruals*
de t-1 pouco acrescentam. O resíduo corresponde ao *accrual*
discricionário (`da_pae`). Ressalta-se que, como os *accruals* totais
correspondem ao lucro menos o fluxo de caixa, a inclusão do CFO de t
torna os resíduos ortogonais a essa variável em cada grupo de estimação.

Ball e Shivakumar (2006), por fim, argumentam que a relação entre os
*accruals* e o fluxo de caixa não é linear, em virtude do
conservadorismo condicional: as perdas econômicas são reconhecidas
tempestivamente, em grande parte por meio de *accruals*, como o
*impairment* e as provisões, ao passo que os ganhos são reconhecidos
quando realizados. Os autores propõem, assim, a versão por partes do
modelo de Jones:

\\\begin{aligned} \frac{TA\_{it}}{A\_{i,t-1}} = {} & \psi_0 + \psi_1
\frac{1}{A\_{i,t-1}} + \psi_2 \frac{\Delta REV\_{it}}{A\_{i,t-1}} +
\psi_3 \frac{PPE\_{it}}{A\_{i,t-1}} + \psi_4
\frac{CFO\_{it}}{A\_{i,t-1}} \\ & + \psi_5 DCFO\_{it} + \psi_6
DCFO\_{it} \times \frac{CFO\_{it}}{A\_{i,t-1}} + \varepsilon\_{it}
\qquad (18) \end{aligned}\\

em que \\DCFO\_{it}\\ é uma variável binária igual a 1 quando o fluxo de
caixa operacional de t é negativo e a 0 nos demais casos. Como o
reconhecimento tempestivo das perdas torna a relação menos negativa
quando o caixa indica perda, espera-se \\\psi_4 \< 0\\ e \\\psi_6 \>
0\\. O resíduo corresponde ao *accrual* discricionário
(`da_ball_shivakumar`). Os autores testam outras medidas de ganhos e
perdas, como a variação do fluxo de caixa e os retornos das ações; o
pacote adota o sinal do fluxo de caixa de t, a forma mais comum nas
aplicações. Os três modelos são estimados por setor-ano, como os da
família Jones.

### 6.10 Reversão dos *accruals* (Dechow *et al.*, 2012)

Dechow *et al.* (2012) partem da propriedade de que todo gerenciamento
por *accruals* em um período reverte-se em outro e propõem incorporar
essa reversão aos testes. Na literatura brasileira, a proposta é
aplicada como o Jones Modificado acrescido dos *accruals* totais de t-1
(Dias *et al.*, 2023):

\\\frac{TA\_{it}}{A\_{i,t-1}} = \eta_0 + \eta_1 \frac{1}{A\_{i,t-1}} +
\eta_2 \frac{\Delta REV\_{it} - \Delta REC\_{it}}{A\_{i,t-1}} + \eta_3
\frac{PPE\_{it}}{A\_{i,t-1}} + \eta_4 \frac{TA\_{i,t-1}}{A\_{i,t-2}} +
\varepsilon\_{it} \qquad (19)\\

cujo resíduo corresponde ao *accrual* discricionário (`da_dhks`). Como o
termo defasado requer dados de t-2, o modelo começa um ano depois dos
demais, como os de Kang e Sivaramakrishnan (1995) e de Paulo (2007).

O teste proposto pelos autores, contudo, não se baseia nos resíduos, mas
na regressão dos *accruals* totais em variáveis binárias do ano em que
se supõe o gerenciamento e dos anos seguintes, com os regressores de um
modelo da família Jones:

\\\frac{TA\_{it}}{A\_{i,t-1}} = a + b \\ PART\_{it} + c \\
PART^{R1}\_{it} + d \\ PART^{R2}\_{it} + \sum_k \lambda_k X\_{kit} +
\varepsilon\_{it} \qquad (20)\\

em que \\PART\_{it}\\ é igual a 1 nas firmas-ano em que o pesquisador
supõe gerenciamento (por exemplo, o ano anterior a uma emissão de
ações), \\PART^{R1}\_{it}\\ e \\PART^{R2}\_{it}\\ são iguais a 1 no
primeiro e no segundo ano seguintes e \\X\_{kit}\\ são os regressores do
modelo escolhido. Se os *accruals* foram inflados no ano do evento,
espera-se \\b \> 0\\ e \\c, d \< 0\\, de modo que a hipótese nula \\b -
(c + d) = 0\\ é testada contra a alternativa \\b - (c + d) \> 0\\. A
vantagem do teste reside no fato de que as variáveis omitidas
correlacionadas com \\PART\\ tendem a afetar os *accruals* no mesmo
sentido no ano do evento e nos seguintes, ao passo que o gerenciamento
os afeta em sentidos opostos, o que, segundo Dechow *et al.* (2012),
aumenta o poder e reduz o erro de especificação. A função
[`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md)
estima a Equação (20) na amostra agrupada, com os regressores de Jones,
Jones Modificado ou Kothari, efeitos fixos de setor e de ano e
erros-padrão agrupados por firma, e exclui as firmas-ano dos primeiros
anos da amostra, para os quais não se sabe se houve evento nos anos
anteriores.

### 6.11 Suavização de resultados (Leuz; Nanda; Wysocki, 2003)

Leuz, Nanda e Wysocki (2003) propõem medidas de gerenciamento que não
dependem de um modelo de expectativa dos *accruals*, calculadas
originalmente por país. As duas primeiras captam a suavização dos
resultados:

\\EM1_i =
\frac{\sigma(LL\_{it}/A\_{i,t-1})}{\sigma(CFO\_{it}/A\_{i,t-1})} \qquad
(21)\\

\\EM2 = \rho_S\left(\frac{\Delta TA\_{it}}{A\_{i,t-1}}, \frac{\Delta
CFO\_{it}}{A\_{i,t-1}}\right) \qquad (22)\\

em que \\\sigma\\ representa o desvio-padrão da série de cada firma e
\\\rho_S\\ a correlação de Spearman. Valores menores de \\EM1\\ indicam
lucros mais suaves que o caixa, e valores mais negativos de \\EM2\\, que
os *accruals* compensam as oscilações do caixa. As duas outras captam a
discricionariedade na divulgação dos resultados:

\\EM3 = \text{mediana}\left(\frac{\|TA\_{it}\|}{\|CFO\_{it}\|}\right)
\qquad (23)\\

\\EM4 = \frac{n(0 \le LL\_{it}/A\_{i,t-1} \le 0{,}01)}{n(-0{,}01 \le
LL\_{it}/A\_{i,t-1} \< 0)} \qquad (24)\\

isto é, a magnitude dos *accruals* em relação à do fluxo de caixa e a
razão entre pequenos lucros e pequenos prejuízos. No artigo, \\EM1\\
corresponde à mediana das razões de cada firma do país, \\EM2\\ à
correlação no conjunto das firmas-ano e \\EM3\\ à mediana das razões de
cada firma-ano, e as quatro medidas são combinadas em uma medida
agregada, a média das posições de cada país, com \\EM1\\ e \\EM2\\
multiplicadas por -1, de modo que valores maiores indicam mais
gerenciamento. A função
[`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md)
calcula \\EM1\\, \\EM2\\ e \\EM3\\ por firma, com todos os anos ou em
janelas móveis (argumento `janela`), para uso como variável em pesquisas
no nível da firma, e as quatro medidas e a agregada por grupo
(`nivel = "grupo"`), como no artigo, com setores, por exemplo, no lugar
dos países. Por exigirem a série temporal da firma, as medidas por firma
requerem, por padrão, no mínimo cinco anos (`n_min_anos`). Ressalta-se,
ainda, que o pacote utiliza o lucro líquido, e não o lucro operacional,
e os *accruals* e o fluxo de caixa da demonstração dos fluxos de caixa,
e não do balanço, de modo que os *accruals* incluem a depreciação e os
itens não operacionais.

### 6.12 Provisão discricionária em instituições financeiras

Nas instituições financeiras, a principal conta sujeita ao julgamento
gerencial é a provisão para créditos de liquidação duvidosa (PCLD). Com
base em Beatty, Ke e Petroni (2002) e Kanagaretnam, Lobo e Mathieu
(2003), estima-se

\\\frac{PCLD\_{it}}{C\_{i,t-1}} = \theta_0 + \theta_1 \frac{\Delta
C\_{it}}{C\_{i,t-1}} + \theta_2 \frac{LAP\_{it}}{C\_{i,t-1}} + \sum_t
\tau_t + \varepsilon\_{it} \qquad (25)\\

em que \\C\\ representa a carteira de crédito, \\LAP\\ o lucro antes da
PCLD e \\\tau_t\\ efeitos fixos de ano, que controlam choques
macroeconômicos e mudanças de regime contábil comuns a todas as
instituições. Ressalta-se, contudo, que o modelo de perda esperada
entrou em vigor em datas distintas: em 2018, nas demonstrações
elaboradas em IFRS (IFRS 9; IASB, 2014), e somente em 2025, nas
elaboradas segundo as normas do Banco Central, com a Resolução CMN nº
4.966 (Brasil, 2021). Como a amostra reúne os dois padrões (algumas
instituições, como o Banese e a Mercantil Financeira, continuaram a
reportar “Provisões para Operações de Crédito” ou “Provisão para
Créditos de Liquidação Duvidosa” depois de 2018), os efeitos de ano não
absorvem integralmente essa mudança, que, nas demonstrações segundo as
normas do Banco Central, ocorre no último ano da amostra de referência
(2025). O resíduo corresponde à provisão discricionária (`dllp`);
resíduos positivos indicam provisionamento acima do esperado, e um
coeficiente \\\theta_2\\ positivo constitui indício de suavização de
resultados.

Como os códigos de conta das instituições financeiras não são
padronizados, a carteira, a PCLD e o lucro são identificados pela
descrição das contas, incluindo a nomenclatura do IFRS 9 (“Perda
Esperada”). Para a PCLD, utilizam-se as linhas específicas de crédito e,
somente na ausência destas, a perda agregada com ativos financeiros, que
é predominantemente associada ao risco de crédito. Quanto ao lucro,
utiliza-se a linha final do período e, quando esta é entregue zerada, o
lucro das operações continuadas (caso do Banco Alfa e da Financeira Alfa
em 2021 e 2022). Quanto à carteira, nos balanços elaborados pelo padrão
do Banco Central, em que a conta “Operações de Crédito” já vem líquida e
a provisão aparece como conta-filha, a provisão é somada de volta para
obter a carteira bruta, o que ocorre em 72 bancos-ano de dez
instituições (como Banco da Amazônia, Banco do Nordeste, Banese e Paraná
Banco). A PCLD segue o sinal da DRE, com a despesa registrada como valor
negativo. Além disso, exige-se carteira de, no mínimo, 5% do ativo em t
e em t-1, uma vez que a captura de uma linha residual em lugar da
carteira produziria denominador próximo de zero. A especificação
original inclui créditos em atraso e baixas para prejuízo, informações
ausentes da DFP; para estudos centrados em bancos, recomenda-se obter
carteira e PCLD no IF.data do Banco Central e inseri-las pelo layout do
pacote.

O Quadro 2 sintetiza os modelos implementados.

**Quadro 2 - Síntese dos modelos implementados**

| Modelo | Variável dependente | Regressores | Grupo de estimação | Função |
|----|----|----|----|----|
| Jones (1991) | \\TA/A\_{t-1}\\ | \\1/A\_{t-1}\\, \\\Delta REV\\, \\PPE\\ | setor-ano | [`gr_jones()`](https://alexsandroprado.site/mager/reference/gr_jones.md) |
| Dechow, Sloan e Sweeney (1995) | \\TA/A\_{t-1}\\ | idem, com \\\Delta REV - \Delta REC\\ no ajuste | setor-ano | [`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md) |
| Kothari, Leone e Wasley (2005) | \\TA/A\_{t-1}\\ | Jones e \\ROA\\ | setor-ano | [`gr_kothari()`](https://alexsandroprado.site/mager/reference/gr_kothari.md) |
| Kothari, Leone e Wasley (2005), pareamento | \\DA\\ de qualquer modelo | firma do mesmo setor-ano com o \\ROA\\ mais próximo | setor-ano | [`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md) |
| Kang e Sivaramakrishnan (1995) | \\TA/A\_{t-1}\\ | \\1/A\_{t-1}\\, \\\widehat{REC}\\, \\PPE\\ (2SLS) | setor-ano | [`gr_kang_siva()`](https://alexsandroprado.site/mager/reference/gr_kang_siva.md) |
| Kasznik (1999) | \\TA/A\_{t-1}\\ | \\1/A\_{t-1}\\, \\\Delta REV - \Delta REC\\, \\PPE\\, \\\Delta CFO\\ | setor-ano | [`gr_kasznik()`](https://alexsandroprado.site/mager/reference/gr_kasznik.md) |
| Pae (2005) | \\TA/A\_{t-1}\\ | Jones, \\CFO_t\\, \\CFO\_{t-1}\\, \\TA\_{t-1}\\ | setor-ano | [`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md) |
| Ball e Shivakumar (2006) | \\TA/A\_{t-1}\\ | Jones, \\CFO\\, \\DCFO\\, \\DCFO \times CFO\\ | setor-ano | [`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md) |
| Dechow *et al.* (2012) | \\TA/A\_{t-1}\\ | \\1/A\_{t-1}\\, \\\Delta REV - \Delta REC\\, \\PPE\\, \\TA\_{t-1}\\ | setor-ano | [`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md) |
| Dechow *et al.* (2012), teste de reversão | \\TA/A\_{t-1}\\ | \\PART\\, \\PART^{R1}\\, \\PART^{R2}\\ e regressores de Jones | amostra agrupada | [`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md) |
| Dechow e Dichev (2002) | \\\Delta WC/\bar A\\ | \\CFO\_{t-1}\\, \\CFO_t\\, \\CFO\_{t+1}\\ | setor | [`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md) |
| McNichols (2002) | \\\Delta WC/\bar A\\ | Dechow e Dichev, \\\Delta REV\\, \\PPE\\ | setor | [`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md) |
| Roychowdhury (2006) | \\PROD\\, \\DESP\\ e \\CFO\\ sobre \\A\_{t-1}\\ | \\1/A\_{t-1}\\ e receita (nível, variação e defasagens); medidas agregadas \\REM\\, \\REM^{CD}\\ e \\REM^{Z}\\ | setor-ano | [`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md) |
| Paulo (2007) | \\TA/A\_{t-1}\\ | \\R\\, \\PPE\\, \\Int\\, \\E\\, \\E^2\\, \\\Delta E\_{t-1}\\, \\D\Delta E\_{t-1}\\, interação, \\CFO\_{t-1}\\, \\TA\_{t-1}\\, \\Ab\\Prod\\, \\Ab\\Desp\\ | setor | [`gr_paulo()`](https://alexsandroprado.site/mager/reference/gr_paulo.md) |
| Leuz, Nanda e Wysocki (2003) | \\EM1\\ a \\EM4\\ | desvios-padrão, correlação e medianas (sem regressão) | firma ou grupo | [`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md) |
| Beatty, Ke e Petroni (2002) | \\PCLD/C\_{t-1}\\ | \\\Delta C\\, \\LAP\\, ano | amostra agrupada | [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md) |

Fonte: elaborado pelo autor (2026).

## 7 ESTIMAÇÃO E INFERÊNCIA

Os *accruals* discricionários são obtidos por regressões *cross-section*
estimadas por setor-ano nos modelos da família Jones, inclusive nos que
controlam o fluxo de caixa e a reversão dos *accruals* (seções 6.9 e
6.10), e nas equações de Roychowdhury (2006), sob o pressuposto de que
firmas do mesmo setor e ano compartilham a mesma tecnologia de geração
de *accruals* (DeFond; Jiambalvo, 1994), e por setor, com os anos
empilhados, nos modelos de Dechow e Dichev (2002), McNichols (2002) e
Paulo (2007). Grupos com menos de dez observações completas (30 no
modelo de Paulo) recebem valor ausente, e cada resíduo é associado à
respectiva firma-ano mesmo quando há observações incompletas no grupo.

Para fins de apresentação dos coeficientes, o pacote estima,
adicionalmente, versões agrupadas (*pooled*) de nove modelos, com
efeitos fixos de setor e de ano
([`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md),
que, com o argumento `modelos`, apresenta apenas os escolhidos). Como a
mesma companhia aparece em vários anos, os resíduos são correlacionados
dentro da firma, e os erros-padrão convencionais de mínimos quadrados
subestimam a incerteza das estimativas (Petersen, 2009). Por esse
motivo, os erros-padrão são agrupados por firma, com a mesma correção
para amostras pequenas em todos os modelos, inclusive no de variáveis
instrumentais: o fator \\G/(G-1) \cdot (N-1)/(N-K)\\, em que \\G\\ é o
número de firmas, \\N\\ o de observações e \\K\\ o de parâmetros
(Cameron; Miller, 2015); com os dados da CVM, os erros agrupados dos
coeficientes da variação da receita e do imobilizado no modelo de Jones
foram, respectivamente, 1,6 e 2,5 vezes maiores que os convencionais. No
modelo de PCLD, os erros são agrupados por instituição; com cerca de 25
instituições, a significância deve ser interpretada com cautela (seção
8). Ressalta-se que essas versões agrupadas servem apenas para relatório
e diagnóstico, e os *accruals* discricionários utilizados nas análises
são os das regressões por grupo.

O pacote permite, ainda, avaliar a especificação e o poder dos modelos
([`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md)),
com o desenho de Dechow, Sloan e Sweeney (1995) na versão de Kothari,
Leone e Wasley (2005) para modelos estimados em *cross-section*. No
teste de especificação, sorteiam-se 250 amostras de 100 firmas-ano,
aleatórias ou extraídas dos quartis inferior e superior de ROA,
crescimento da receita, fluxo de caixa operacional e tamanho (ativo de
t-1), formados em cada ano, e verifica-se, por teste t unicaudal ao
nível de 5%, se a média dos *accruals* discricionários de cada amostra é
nula. Como as amostras não contêm manipulação, um modelo bem
especificado rejeita a hipótese nula em cerca de 5% delas. No teste de
poder, soma-se aos *accruals* totais das firmas-ano sorteadas, antes da
estimação dos modelos, uma manipulação artificial de 1%, 2%, 4% e 10% do
ativo de t-1, e mede-se a frequência com que ela é detectada. Seguindo
Kothari, Leone e Wasley (2005), metade da manipulação é tratada como
vendas a prazo e somada à variação da receita e das contas a receber;
além disso, como a manipulação eleva o lucro, o ROA de t recebe o mesmo
acréscimo, ao passo que o fluxo de caixa operacional permanece
inalterado, uma vez que a manipulação se dá por *accruals*. No Jones
Modificado pareado, o par de cada firma é escolhido depois da
manipulação, com o ROA já alterado. Os modelos são comparados na mesma
base, composta pelas firmas-ano com *accruals* discricionários em todos
eles. Não integram a comparação o modelo de Kang e Sivaramakrishnan
(1995), em virtude da cobertura reduzida, nem o de McNichols (2002),
cuja variável dependente são os *accruals* de capital de giro.

## 8 RESULTADOS DE REFERÊNCIA COM DADOS DA CVM

A Tabela 1 apresenta os coeficientes dos modelos agrupados estimados com
as DFPs de 2014 a 2025, baixadas em dezembro de 2026, com os
parâmetros-padrão do pacote, e a Tabela 2, os do modelo de Paulo (2007).
A amostra compreende 492 companhias e 3.789 observações firma-ano entre
2015 e 2025, distribuídas em 26 grupos setoriais; o modelo de McNichols,
que requer o fluxo de caixa de t+1, cobre de 2015 a 2024, e os de Kang e
Sivaramakrishnan, de Paulo e de Dechow *et al.* (2012), que requerem
dados de t-2, de 2016 a 2025. Os resultados são apresentados para fins
de validação e reprodutibilidade, podendo variar ligeiramente em razão
de reapresentações e atualizações das bases da CVM.

**Tabela 1 - Coeficientes dos modelos agrupados, DFP de 2014 a 2025**

| Variável | Jones | Kothari *et al.* | Kang e Sivaramakrishnan | McNichols |
|----|----|----|----|----|
| Intercepto | -0,077\*\*\* (0,022) | -0,088\*\*\* (0,017) | -0,065\*\*\* (0,021) | -0,005 (0,010) |
| \\1/A\_{t-1}\\ | -0,505 (0,499) | 1,221 (0,826) | 0,060 (0,481) |  |
| \\\Delta REV\\ | 0,145\*\*\* (0,022) | -0,009 (0,017) |  | 0,135\*\*\* (0,015) |
| \\PPE\\ | -0,056\* (0,029) | -0,021 (0,020) | -0,013 (0,029) | -0,011 (0,009) |
| \\ROA\\ |  | 0,701\*\*\* (0,041) |  |  |
| \\\widehat{REC}\\ |  |  | 0,249\*\*\* (0,070) |  |
| \\CFO\_{t-1}\\ |  |  |  | 0,248\*\*\* (0,037) |
| \\CFO_t\\ |  |  |  | -0,400\*\*\* (0,042) |
| \\CFO\_{t+1}\\ |  |  |  | 0,169\*\*\* (0,034) |
| Observações | 3.789 | 3.789 | 3.258 | 3.272 |
| R² | 0,078 | 0,522 | 0,057 | 0,163 |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: erros-padrão agrupados por firma entre parênteses; efeitos fixos
de setor e de ano omitidos; nos modelos da família Jones e de Kang e
Sivaramakrishnan, as variáveis são divididas pelo ativo de t-1; no de
McNichols, pelo ativo médio de t. \*\*\* p \< 0,01; \*\* p \< 0,05; \* p
\< 0,10.

Conforme a Tabela 1, os coeficientes do modelo de Jones apresentam os
sinais previstos, com relação positiva entre a variação da receita e os
*accruals* (0,145) e negativa com o imobilizado (-0,056). No modelo de
Kothari, Leone e Wasley (2005), o ROA concentra o poder explicativo
(0,701), e o R² eleva-se de 0,078 para 0,522. Parte desse aumento,
contudo, é mecânica, uma vez que o ROA do próprio ano contém o lucro que
compõe os *accruals* totais (seção 6.3), razão pela qual o ganho não
deve ser lido apenas como efeito do desempenho operacional. No modelo de
McNichols, os coeficientes dos fluxos de caixa operacionais de t-1
(0,248), t (-0,400) e t+1 (0,169) apresentam os sinais previstos por
Dechow e Dichev (2002): positivos em t-1 e t+1 e negativo em t. Em
termos de cobertura, os *accruals* discricionários dos modelos de Jones,
Jones Modificado e Kothari foram estimados para 3.208 observações, os de
McNichols para 3.269 e os de Kang e Sivaramakrishnan para 1.814, e a
qualidade dos *accruals* foi obtida para 419 companhias. O termo
\\1/A\_{t-1}\\ não se mostrou significativo em nenhum modelo.
Ressalta-se que esse termo é sensível a erros de escala: sem a correção
descrita na seção 3.1 e sem a winsorização, poucas firmas-ano com ativo
subestimado em mil vezes o tornariam significativo.

**Tabela 2 - Coeficientes do modelo de Paulo (2007) agrupado, DFP de
2014 a 2025**

| Variável                                    | Paulo (2007)         |
|---------------------------------------------|----------------------|
| Intercepto                                  | -0,008 (0,012)       |
| \\R\\                                       | -0,019\*\* (0,008)   |
| \\PPE\\                                     | -0,003 (0,014)       |
| \\Int\\                                     | -0,050\*\*\* (0,012) |
| \\E\\                                       | 0,876\*\*\* (0,030)  |
| \\E^2\\                                     | 0,077 (0,108)        |
| \\\Delta E\_{t-1}\\                         | 0,017 (0,034)        |
| \\D\Delta E\_{t-1}\\                        | -0,003 (0,004)       |
| \\\Delta E\_{t-1} \times D\Delta E\_{t-1}\\ | 0,005 (0,046)        |
| \\CFO\_{t-1}\\                              | -0,487\*\*\* (0,050) |
| \\TA\_{t-1}\\                               | -0,032 (0,034)       |
| \\Ab\\Prod\\                                | 0,167\*\*\* (0,060)  |
| \\Ab\\Desp\\                                | 0,123\* (0,069)      |
| Observações                                 | 3.270                |
| R²                                          | 0,634                |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: erros-padrão agrupados por firma entre parênteses; efeitos fixos
de setor e de ano omitidos; variáveis de t divididas pelo ativo de t-1 e
de t-1, pelo ativo de t-2; \\Ab\\Prod\\ e \\Ab\\Desp\\ estimados por
setor. \*\*\* p \< 0,01; \*\* p \< 0,05; \* p \< 0,10.

Conforme a Tabela 2, o lucro do exercício concentra o poder explicativo
do modelo de Paulo (2007) (0,876), o que reflete, em parte, o componente
mecânico decorrente da abordagem do fluxo de caixa (seção 6.8), e o
fluxo de caixa operacional de t-1 apresenta coeficiente negativo
(-0,487). Os resíduos de Roychowdhury (2006) relacionam-se positivamente
com os *accruals* totais, de forma significativa ao nível de 1% para a
produção anormal (0,167) e de 10% para as despesas anormais (0,123), ao
passo que as variáveis associadas ao conservadorismo (variação do lucro
de t-1, indicadora de variação negativa e interação) não se mostraram
significativas. Na mesma amostra de 3.270 observações, o R² passa de
0,074 no modelo de Jones e de 0,531 no de Kothari, Leone e Wasley (2005)
para 0,634. Os *accruals* discricionários do modelo de Paulo foram
estimados para 3.202 observações de 21 grupos setoriais, entre 2016 e
2025; as dos cinco setores com menos de 30 observações completas (Bolsas
de Valores, Bebidas e Fumo, Embalagens, Extração Mineral e Gráficas e
Editoras, este último sem resíduos de Roychowdhury por ter menos de dez
observações) ficaram sem estimativa. Esses *accruals* apresentam
correlação de 0,451 com os do modelo de Jones e de 0,634 com os do
modelo de Kothari, Leone e Wasley (2005), e são praticamente não
correlacionados com a medida \\REM\\ da seção 6.7, estimada por
setor-ano (0,004); com o \\REM\\ obtido por setor, cujos componentes
integram os regressores do modelo, a correlação é nula por construção.
Quanto às atividades reais, a produção anormal e o \\REM\\ foram obtidos
para 2.715 observações, entre 2016 e 2025, e as despesas e o fluxo de
caixa anormais, para 3.208, entre 2015 e 2025; a correlação entre a
produção e as despesas anormais foi de -0,445.

A Tabela 3 apresenta os coeficientes dos modelos agrupados que controlam
o fluxo de caixa operacional e a reversão dos *accruals* (seções 6.9 e
6.10), estimados na mesma amostra.

**Tabela 3 - Coeficientes dos modelos com fluxo de caixa e reversão dos
*accruals*, DFP de 2014 a 2025**

| Variável | Kasznik (1999) | Pae (2005) | Ball e Shivakumar (2006) | Dechow *et al.* (2012) |
|----|----|----|----|----|
| Intercepto | -0,072\*\*\* (0,021) | -0,028\*\* (0,012) | -0,031\* (0,018) | -0,018 (0,017) |
| \\1/A\_{t-1}\\ | -0,836\* (0,480) | -0,199 (0,291) | -1,482\*\*\* (0,537) | 0,255 (0,374) |
| \\\Delta REV\\ |  | 0,157\*\*\* (0,020) | 0,177\*\*\* (0,021) |  |
| \\\Delta REV - \Delta REC\\ | 0,164\*\*\* (0,022) |  |  | 0,105\*\*\* (0,025) |
| \\PPE\\ | -0,059\*\* (0,028) | -0,040\*\*\* (0,014) | -0,058\*\* (0,027) | -0,014 (0,021) |
| \\CFO_t\\ |  | -0,876\*\*\* (0,040) | -0,441\*\*\* (0,067) |  |
| \\\Delta CFO\\ | -0,546\*\*\* (0,039) |  |  |  |
| \\CFO\_{t-1}\\ |  | 0,651\*\*\* (0,063) |  |  |
| \\TA\_{t-1}\\ |  | 0,443\*\*\* (0,052) |  | 0,360\*\*\* (0,055) |
| \\DCFO\\ |  |  | -0,010 (0,012) |  |
| \\DCFO \times CFO_t\\ |  |  | -0,558\*\*\* (0,124) |  |
| Observações | 3.789 | 3.788 | 3.789 | 3.278 |
| R² | 0,172 | 0,430 | 0,247 | 0,184 |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: erros-padrão agrupados por firma entre parênteses; efeitos fixos
de setor e de ano omitidos; variáveis divididas pelo ativo de t-1,
inclusive o \\CFO\_{t-1}\\ e o \\TA\_{t-1}\\ do modelo de Pae (2005); no
de Dechow *et al.* (2012), o \\TA\_{t-1}\\ é dividido pelo ativo de t-2.
\*\*\* p \< 0,01; \*\* p \< 0,05; \* p \< 0,10.

Conforme a Tabela 3, a variação do fluxo de caixa operacional, no modelo
de Kasznik (1999) (-0,546), e o fluxo de caixa de t, nos de Pae (2005)
(-0,876) e de Ball e Shivakumar (2006) (-0,441), apresentam coeficientes
negativos e significativos ao nível de 1%, em consonância com Dechow
(1994), e elevam o R² de 0,078, no modelo de Jones, para 0,172, 0,430 e
0,247, respectivamente. No modelo de Pae (2005), o fluxo de caixa de t-1
apresenta o sinal positivo previsto (0,651), mas os *accruals* de t-1
têm coeficiente positivo (0,443), e não negativo, resultado que se
repete no modelo de Dechow *et al.* (2012) (0,360) e que pode ser
explicado pela persistência dos *accruals* não circulantes, como a
depreciação, que integram os *accruals* totais e se repetem de um ano
para o outro, preponderando sobre a reversão dos *accruals* de capital
de giro. No modelo de Ball e Shivakumar (2006), por sua vez, a interação
entre a variável binária de fluxo de caixa negativo e o fluxo de caixa
apresenta coeficiente negativo (-0,558), contrário ao previsto pelos
autores: nas firmas-ano com fluxo de caixa negativo (20,8% da amostra),
os *accruals* compensam o caixa com mais intensidade (inclinação de
-0,999, contra -0,441), o que pode refletir o investimento em capital de
giro de firmas em crescimento, e não o reconhecimento tempestivo de
perdas. Em suma, o controle do fluxo de caixa reduz a magnitude dos
*accruals* discricionários: a média do valor absoluto passa de 0,086, no
Jones Modificado, para 0,075 no modelo de Kasznik (1999), 0,063 no de
Ball e Shivakumar (2006) e 0,050 no de Pae (2005), o menor entre os
modelos do pacote.

Os *accruals* discricionários dos modelos de Kasznik (1999) e de Ball e
Shivakumar (2006) foram estimados para as mesmas 3.208 observações dos
modelos da família Jones, os de Pae (2005), para 3.207, e os de Dechow
*et al.* (2012), que requerem dados de t-2, para 2.719, entre 2016 e
2025. Na base comum de 2.714 observações, as correlações com o Jones
Modificado foram de 0,888 (Kasznik), 0,798 (Ball e Shivakumar), 0,824
(Dechow *et al.*) e 0,621 (Pae), e as correlações com o modelo de
Kothari, Leone e Wasley (2005) situaram-se entre 0,248 (Pae) e 0,574
(Dechow *et al.*), o que indica que os modelos com fluxo de caixa e os
com desempenho captam componentes distintos dos *accruals*. O Jones
Modificado pareado pelo ROA, por sua vez, foi obtido para as mesmas
3.208 observações, com diferença mediana de ROA de 0,005 entre a firma e
o par, média com sinal próxima de zero (-0,001) e média do valor
absoluto de 0,103, superior à do Jones Modificado, uma vez que a
diferença acumula os erros de estimação das duas firmas; sua correlação
com o Jones Modificado foi de 0,652. Quanto às medidas agregadas de
atividades reais, \\REM^{CD}\\ foi obtida para 3.208 observações e
\\REM^{Z}\\, para 2.715, com correlações de 0,712 e 0,886,
respectivamente, com \\REM\\.

No modelo de PCLD, estimado com 180 observações de 25 instituições
financeiras entre 2015 e 2025, o coeficiente do lucro antes da PCLD foi
positivo (0,185; erro-padrão de 0,100), mas significativo apenas ao
nível de 10% (p = 0,065), o que sugere indícios fracos de suavização de
resultados por meio da provisão. Ressalta-se que, com 25 agrupamentos, a
inferência baseada na distribuição t com G - 1 graus de liberdade,
recomendada para poucos agrupamentos (Cameron; Miller, 2015), eleva o
p-valor para 0,075, razão pela qual o resultado deve ser interpretado
com cautela.

As Tabelas 4 e 5 apresentam os testes de especificação e de poder
descritos na seção 7, obtidos com
`gr_testar_modelos(painel, semente = 2026)` em base comum de 2.714
firmas-ano, com cerca de 680 firmas-ano em cada quartil. Em cada tabela,
o Painel A reúne os modelos da família Jones e os que controlam o
desempenho, e o Painel B, os que controlam o fluxo de caixa, a reversão
dos *accruals* e as atividades reais.

**Tabela 4 - Teste de especificação: porcentagem das 250 amostras que
rejeitam a hipótese de *accruals* discricionários nulos**

Painel A - Família Jones e controle do desempenho

| Amostra | Jones | Jones Modificado | Jones Modificado pareado | Kothari (ROA de t) | Kothari (ROA de t-1) |
|----|----|----|----|----|----|
| Aleatória | 4 / 3 | 6 / 3 | 3 / 7 | 5 / 6 | 4 / 4 |
| ROA: quartil inferior | 0 / 100 | 0 / 100 | 0 / 30 | 2 / 5 | 0 / 99 |
| ROA: quartil superior | 98 / 0 | 100 / 0 | 8 / 3 | 0 / 28 | 82 / 0 |
| Crescimento: quartil inferior | 2 / 5 | 1 / 9 | 8 / 1 | 6 / 5 | 2 / 6 |
| Crescimento: quartil superior | 6 / 2 | 17 / 0 | 0 / 11 | 1 / 7 | 10 / 0 |
| CFO: quartil inferior | 72 / 0 | 73 / 0 | 98 / 0 | 100 / 0 | 96 / 0 |
| CFO: quartil superior | 0 / 99 | 0 / 99 | 0 / 100 | 0 / 100 | 0 / 100 |
| Tamanho: quartil inferior | 4 / 6 | 4 / 5 | 8 / 1 | 5 / 4 | 5 / 3 |
| Tamanho: quartil superior | 2 / 6 | 2 / 5 | 2 / 10 | 2 / 6 | 2 / 6 |

Painel B - Fluxo de caixa, reversão dos *accruals* e atividades reais

| Amostra | Kasznik | Pae | Ball e Shivakumar | Dechow *et al.* (2012) | Paulo |
|----|----|----|----|----|----|
| Aleatória | 4 / 4 | 5 / 3 | 5 / 3 | 6 / 2 | 3 / 2 |
| ROA: quartil inferior | 0 / 100 | 0 / 100 | 0 / 100 | 0 / 100 | 2 / 10 |
| ROA: quartil superior | 100 / 0 | 100 / 0 | 100 / 0 | 100 / 0 | 1 / 11 |
| Crescimento: quartil inferior | 0 / 17 | 2 / 7 | 2 / 7 | 0 / 18 | 2 / 4 |
| Crescimento: quartil superior | 20 / 0 | 11 / 0 | 6 / 1 | 34 / 0 | 6 / 2 |
| CFO: quartil inferior | 28 / 0 | 9 / 3 | 2 / 6 | 74 / 0 | 100 / 0 |
| CFO: quartil superior | 0 / 60 | 6 / 2 | 4 / 3 | 0 / 96 | 0 / 100 |
| Tamanho: quartil inferior | 3 / 6 | 4 / 2 | 1 / 8 | 6 / 2 | 9 / 2 |
| Tamanho: quartil superior | 6 / 3 | 4 / 2 | 20 / 0 | 3 / 4 | 2 / 3 |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: em cada célula, a porcentagem de rejeição contra a alternativa de
*accruals* discricionários positivos e, depois da barra, negativos
(teste t unicaudal a 5%; amostras de 100 firmas-ano, sem manipulação).

**Tabela 5 - Teste de poder: porcentagem das 250 amostras em que a
manipulação induzida é detectada**

Painel A - Família Jones e controle do desempenho

| Manipulação (% do ativo de t-1) | Jones | Jones Modificado | Jones Modificado pareado | Kothari (ROA de t) | Kothari (ROA de t-1) |
|----|----|----|----|----|----|
| 1% | 14 | 18 | 4 | 8 | 18 |
| 2% | 27 | 38 | 9 | 13 | 36 |
| 4% | 71 | 79 | 36 | 33 | 81 |
| 10% | 100 | 100 | 94 | 85 | 100 |

Painel B - Fluxo de caixa, reversão dos *accruals* e atividades reais

| Manipulação (% do ativo de t-1) | Kasznik | Pae | Ball e Shivakumar | Dechow *et al.* (2012) | Paulo |
|----|----|----|----|----|----|
| 1% | 14 | 23 | 20 | 20 | 7 |
| 2% | 38 | 47 | 34 | 43 | 10 |
| 4% | 77 | 90 | 70 | 85 | 31 |
| 10% | 100 | 100 | 100 | 100 | 85 |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: teste t unicaudal a 5% (alternativa de *accruals* discricionários
positivos); amostras aleatórias de 100 firmas-ano.

Conforme a Tabela 4, todos os modelos apresentam-se bem especificados em
amostras aleatórias, com taxas de rejeição próximas de 5%; com 250
amostras, taxas de até cerca de 8% situam-se na margem de erro da
simulação. Nas amostras de desempenho extremo, contudo, os modelos de
Jones, Jones Modificado e Kothari com o ROA de t-1, assim como os que
controlam o fluxo de caixa e a reversão dos *accruals* (Painel B, exceto
o de Paulo), rejeitam a hipótese nula em praticamente todas as amostras
(de 82% a 100%), o que revela que confundem desempenho com
gerenciamento, em consonância com Kothari, Leone e Wasley (2005). O
controle do desempenho corrente reduz essas taxas a valores entre 0% e
11% nos modelos de Kothari com o ROA de t e de Paulo, com exceção da
alternativa de *accruals* negativos no quartil superior de ROA do
primeiro (28%), e o pareamento por desempenho as reduz a valores entre
0% e 8%, salvo a alternativa negativa no quartil inferior (30%).

Nas amostras de fluxo de caixa operacional extremo, observa-se o padrão
oposto. Os modelos da família Jones e os que controlam o desempenho
mostram-se mal especificados (de 72% a 100%), uma vez que os *accruals*
totais correspondem ao lucro menos o fluxo de caixa, ao passo que os
modelos de Pae (2005) e de Ball e Shivakumar (2006), que incluem o fluxo
de caixa de t, rejeitam a hipótese nula em, no máximo, 9% das amostras,
e o de Kasznik (1999), que inclui apenas a sua variação, reduz as taxas
para 28% e 60%. Infere-se, assim, que nenhum modelo é bem especificado
simultaneamente nos dois tipos de amostra: como \\TA\_{it} = LL\_{it} -
CFO\_{it}\\, controlar o fluxo de caixa deixa nos resíduos a variação do
lucro, e controlar o lucro deixa a do fluxo de caixa. O modelo de Dechow
*et al.* (2012), por sua vez, comporta-se como o Jones Modificado nas
amostras de desempenho e de fluxo de caixa e rejeita a hipótese nula com
mais frequência nas de crescimento elevado (34%).

Por outro lado, conforme a Tabela 5, os modelos que controlam o
desempenho do próprio ano detectam a manipulação com menor frequência
(31% e 33% para manipulação de 4% do ativo, contra 79% no Jones
Modificado), pois o acréscimo ao lucro decorrente da manipulação eleva o
ROA de t, e parte dela passa a ser tratada como normal; no pareamento, a
detecção é de 36%, pois a manipulação também altera o par escolhido, e a
diferença entre duas firmas acumula os erros de ambas. Os modelos que
controlam o fluxo de caixa, em contrapartida, apresentam poder
semelhante ao do Jones Modificado nos casos de Kasznik (1999) e de Ball
e Shivakumar (2006) (77% e 70% para manipulação de 4%) e superior no de
Pae (2005) (90%), uma vez que a manipulação por *accruals* não altera o
fluxo de caixa, e o controle dessa variável reduz o ruído dos resíduos
sem absorver a manipulação; o mesmo ocorre com o modelo de Dechow *et
al.* (2012) (85%). Em suma, observa-se um *trade-off* entre
especificação e poder, semelhante ao documentado por Kothari, Leone e
Wasley (2005), e entre o controle do desempenho e o do fluxo de caixa,
razão pela qual se recomenda reportar resultados com modelos dos dois
grupos (por exemplo, Kothari com o ROA de t e Pae) e controlar o ROA e o
fluxo de caixa operacional nas regressões em que os *accruals*
discricionários são utilizados. As duas tabelas podem ser visualizadas
em gráficos com `gr_grafico(tst, "especificacao")` e `gr_grafico(tst)`,
respectivamente.

## 9 COMPARAÇÃO COM RESULTADOS PUBLICADOS

Com o objetivo de verificar se as variáveis e as medidas produzidas pelo
pacote são compatíveis com as da literatura, replicaram-se, com as DFPs
de 2010 a 2021, os procedimentos de três estudos brasileiros recentes:
(i) Viana e Lourenço (2022), que estimam o modelo de Kothari, Leone e
Wasley (2005) por indústria e ano; (ii) Dias *et al.* (2023), que
estimam o mesmo modelo com o ROA de t-1 e efeitos fixos de firma; e
(iii) Medeiros *et al.* (2019), que estimam as equações de Roychowdhury
(2006) ano a ano. Em cada caso, reproduziram-se o período, a
especificação e o tratamento de valores extremos descritos pelos
autores, com as variáveis calculadas pelo pacote. Cabe ressaltar que os
três estudos utilizam bases comerciais (Compustat, Economatica e
Bloomberg, respectivamente), que diferem da CVM na cobertura das
companhias e, em alguns casos, na definição das contas, razão pela qual
não se espera igualdade exata. O script da comparação, com a lista dos
arquivos da CVM utilizados, baixados em dezembro de 2026, está em
`data-raw/validacao-artigos.R`, no repositório do pacote.

### 9.1 Kothari, Leone e Wasley (2005) por indústria e ano

Viana e Lourenço (2022) estimam o modelo de Jones Modificado acrescido
do ROA de t para cada indústria, definida pelas divisões do SIC, e ano
com, no mínimo, 15 observações, em uma amostra de 1.387 firmas-ano de
2011 a 2018, com as variáveis contínuas winsorizadas a 1% e 99%.
Conforme a Tabela 6, com os parâmetros-padrão do pacote, que estimam o
modelo por setor da CVM e ano, o valor absoluto dos *accruals*
discricionários é cerca de 22% menor que o publicado (média de 0,0507,
contra 0,0653). Quando o modelo é estimado com um único grupo por ano,
mais próximo das quatro divisões amplas do SIC presentes na amostra dos
autores, a distribuição praticamente coincide com a do artigo (média de
0,0652 e mediana de 0,0464, contra 0,0653 e 0,0471). Infere-se,
portanto, que a diferença decorre do agrupamento: grupos mais homogêneos
absorvem parte da variação dos *accruals* e reduzem os resíduos, o que
deve ser considerado na comparação de níveis de *accruals*
discricionários entre estudos.

**Tabela 6 - Valor absoluto dos *accruals* discricionários do modelo de
Kothari, Leone e Wasley (2005), 2011 a 2018**

| Estatística | Viana e Lourenço (2022) | MAGER, por setor e ano | MAGER, por ano |
|----|----|----|----|
| Observações | 1.387 | 1.906 | 2.440 |
| Média | 0,0653 | 0,0507 | 0,0652 |
| Mediana | 0,0471 | 0,0368 | 0,0464 |
| Primeiro quartil | 0,0222 | 0,0174 | 0,0207 |
| Terceiro quartil | 0,0861 | 0,0695 | 0,0857 |
| Desvio padrão | 0,0626 | 0,0479 | 0,0687 |

Fonte: elaborada pelo autor (2026), com dados da CVM e de Viana e
Lourenço (2022, Tabela 3).

As variáveis de controle, calculadas na amostra-padrão e winsorizadas da
mesma forma, apresentam medianas próximas às publicadas: tamanho, medido
pelo logaritmo do ativo em US\$ milhões convertido pela PTAX do fim de
cada ano (6,521, contra 6,545), endividamento (0,618, contra 0,605),
crescimento da receita (0,067, contra 0,075) e EBIT sobre o ativo
(0,057, contra 0,059); a proporção de firmas-ano com prejuízo é de
34,5%, contra 31,7%. A maior diferença ocorre no giro do ativo (0,545,
contra 0,654), o que pode ser explicado pela cobertura da Compustat,
concentrada em companhias maiores.

### 9.2 Kothari, Leone e Wasley (2005) com efeitos fixos de firma

Dias *et al.* (2023) estimam o modelo com o ROA de t-1 e efeitos fixos
de firma em um painel balanceado de 207 companhias não financeiras de
2012 a 2021 (2.070 observações), com dados da Economatica e sem
winsorização declarada. Com os dados da CVM, 204 companhias apresentam
as variáveis nos dez anos (2.040 observações). Conforme a Tabela 7, o
coeficiente da variação da receita ajustada é próximo do publicado
(0,105 e 0,118, contra 0,084), o do imobilizado não é significativo em
nenhum dos casos, e o R² situa-se na mesma faixa (0,287 e 0,379, contra
0,259). O ROA de t-1, por sua vez, muda de sinal sem winsorização
(-0,130) e aproxima-se do publicado com winsorização (0,171, contra
0,120), o que revela a influência dos valores extremos: os dados da CVM
incluem companhias pequenas e em dificuldade financeira ausentes da
amostra do artigo, com endividamento máximo de 70,4 (contra 9,5) e menor
ativo de R\$ 2,1 milhões (contra cerca de R\$ 15 milhões, implícito no
mínimo de 9,625 do logaritmo do ativo em R\$ mil).

**Tabela 7 - Modelo de Kothari, Leone e Wasley (2005) com ROA de t-1 e
efeitos fixos de firma, painel balanceado de 2012 a 2021**

| Variável | Dias *et al.* (2023) | MAGER, sem winsorização | MAGER, winsorizado a 1% |
|----|----|----|----|
| Intercepto | -0,077 (0,030) | -0,048 (0,043) | -0,029 (0,016) |
| \\1/A\_{t-1}\\ | 5,832 (2,438)\\^a\\ | 16,278 (12,504) | -1,506 (2,827) |
| \\\Delta REV - \Delta REC\\ | 0,084 (0,033) | 0,105 (0,036) | 0,118 (0,030) |
| \\PPE\\ | 0,034 (0,098) | 0,069 (0,152) | 0,060 (0,054) |
| \\ROA\_{t-1}\\ | 0,120 (0,070) | -0,130 (0,045) | 0,171 (0,059) |
| Observações | 2.070 | 2.040 | 2.040 |
| R² | 0,259 | 0,287 | 0,379 |
| \|DA\|: média (desvio padrão) | 0,075 (0,133) | 0,101 (0,380) | 0,068 (0,080) |

Fonte: elaborada pelo autor (2026), com dados da CVM e de Dias *et al.*
(2023, Tabelas 4 e 5). Nota: erros-padrão entre parênteses (no pacote,
agrupados por firma, com a correção HC1); R² da regressão com
indicadoras de firma. \\^a\\ O artigo informa 5.832,36 (2.437,53), com o
ativo em R\$ mil; no pacote, o ativo do termo \\1/A\_{t-1}\\ é medido em
R\$ milhões.

As estatísticas descritivas da amostra balanceada também são próximas às
do artigo: logaritmo do ativo em R\$ mil de 14,71 em média (contra
14,87), com o mesmo máximo (20,711), fluxo de caixa operacional sobre o
ativo de 0,066 (contra 0,058) e ROA de -0,010 (contra -0,000). Em suma,
os resultados do artigo situam-se entre as versões com e sem
winsorização, o que é compatível com uma amostra com menos valores
extremos. Ressalta-se, ainda, que a tabela de resultados do artigo
identifica a variável como ROA de t, ao passo que a equação especifica
t-1; com o ROA de t, o R² obtido com os dados do pacote sobe para 0,720
e o coeficiente para 0,703, distantes dos publicados, o que indica que
os autores utilizaram o ROA de t-1.

### 9.3 Atividades reais anormais (Roychowdhury, 2006) ano a ano

Medeiros *et al.* (2019) estimam as equações de Roychowdhury (2006) ano
a ano, de 2010 a 2015, com dados da Bloomberg e sem winsorização
declarada, e reportam a média dos coeficientes anuais. O fluxo de caixa
operacional dos autores não provém da DFC, mas do lucro operacional
deduzido dos *accruals*. No pacote, reproduziu-se a estimação ano a ano
sem winsorização; as equações do fluxo de caixa e das despesas cobrem de
2011 a 2015, e a dos custos de produção, que exige a receita de t-2, de
2012 a 2015, pois as DFPs abertas começam em 2010.

**Tabela 8 - Equações de Roychowdhury (2006) estimadas ano a ano, médias
dos coeficientes anuais, 2010 a 2015**

| Item | Medeiros *et al.* (2019) | MAGER |
|----|----|----|
| Produção: \\REV_t\\ | 0,831 | 0,827 |
| Produção: \\\Delta REV_t\\ | -0,104 | -0,070 |
| Produção: \\\Delta REV\_{t-1}\\ | -0,020 | 0,002 |
| Produção: intercepto | -0,078 | -0,064 |
| Produção: R² médio | 0,919 | 0,923 |
| Despesas: \\REV\_{t-1}\\ | 0,139 | 0,166 |
| Despesas: intercepto | 0,060 | 0,032 |
| Despesas: R² médio | 0,218 | 0,426 |
| Fluxo de caixa: \\REV_t\\ | 0,020 | 0,006 |
| Fluxo de caixa: intercepto | 0,060 | 0,065 |
| Fluxo de caixa: R² médio | 0,350 | 0,062 |
| Produção anormal: Q1; mediana; Q3 | -0,051; 0,019; 0,072 | -0,050; 0,021; 0,076 |
| Fluxo de caixa anormal: Q1; mediana; Q3 | -0,058; -0,004; 0,054 | -0,064; -0,011; 0,045 |
| Despesas anormais: Q1; mediana; Q3 | -0,077; -0,038; 0,004 | -0,061; -0,027; 0,031 |
| \\REV_t\\: média (desvio padrão) | 0,751 (0,644) | 0,731 (0,639) |
| \\REV\_{t-1}\\: média (desvio padrão) | 0,677 (0,571) | 0,681 (0,595) |
| \\\Delta REV_t\\: média (desvio padrão) | 0,040 (0,289) | 0,050 (0,328) |
| Logaritmo do ativo: média; mediana | 7,392; 7,52 | 7,349; 7,482 |
| Imobilizado sobre o ativo: média; mediana | 0,279; 0,234 | 0,278; 0,224 |
| Dívida sobre o ativo: mediana | 0,289 | 0,296 |
| Observações (fluxo de caixa; produção; despesas) | 1.590; 1.500; 1.590 | 1.538; 1.168; 1.538 |

Fonte: elaborada pelo autor (2026), com dados da CVM e de Medeiros *et
al.* (2019, Tabelas 1, 3 e 5). Nota: variáveis divididas pelo ativo
total de t-1; logaritmo do ativo em R\$ milhões no pacote.

Conforme a Tabela 8, a equação dos custos de produção é praticamente
idêntica à do artigo, tanto nos coeficientes da receita (0,827, contra
0,831) quanto no R² médio (0,923, contra 0,919), e os quartis da
produção anormal coincidem. As médias dos regressores e as variáveis de
controle (tamanho, imobilizado e dívida) também são próximas às
publicadas. Por outro lado, o R² médio da equação do fluxo de caixa é
menor no pacote (0,062, contra 0,350), o que pode ser explicado pela
definição da variável: o fluxo obtido do lucro operacional deduzido dos
*accruals* carrega a relação mecânica entre lucro e receita, ao passo
que o pacote utiliza o fluxo de caixa operacional da DFC. Na equação das
despesas discricionárias, os coeficientes têm o mesmo sinal e magnitude
semelhante, mas o R² médio do pacote é maior (0,426, contra 0,218),
diferença que pode decorrer da composição das despesas na Bloomberg, não
detalhada pelos autores. A comparação também evidenciou a DFP de
preenchimento descrita na seção 4: mantida na amostra
(`cvm_painel(2010:2021, ativo_minimo = 0)`), essa única observação
elevava o R² médio da equação do fluxo de caixa de 0,062 para 0,094.

Em linhas gerais, onde as definições coincidem, as variáveis e as
medidas do pacote reproduzem de perto os resultados publicados, e as
diferenças remanescentes decorrem de escolhas de método (agrupamento da
estimação, winsorização e definição do fluxo de caixa) e da cobertura
das bases comerciais, e não de erros de cálculo.

## 10 ANÁLISE DAS MEDIDAS

### 10.1 Descontinuidade na distribuição dos lucros

Os modelos das seções anteriores mensuram o gerenciamento a partir dos
*accruals* e das atividades operacionais. Uma abordagem alternativa,
proposta por Burgstahler e Dichev (1997), examina a distribuição dos
lucros: se os gestores evitam divulgar pequenos prejuízos, espera-se
observar menos firmas-ano logo abaixo de zero e mais firmas-ano logo
acima do que em uma distribuição suave. A função
[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md)
divide o lucro líquido sobre o ativo total de t-1 em intervalos de mesma
largura (0,01 por padrão), com um limite em zero, e compara a frequência
de cada intervalo com a média das frequências dos dois vizinhos, por
meio da diferença padronizada:

\\z_i = \frac{n_i - (n\_{i-1} + n\_{i+1})/2}{\sqrt{N p_i (1 - p_i) +
\frac{1}{4} N (p\_{i-1} + p\_{i+1})(1 - p\_{i-1} - p\_{i+1})}}\\

em que \\n_i\\ é o número de observações do intervalo \\i\\, \\N\\ é o
total de observações e \\p_i = n_i/N\\. O teste é unicaudal: espera-se
diferença negativa no intervalo logo abaixo de zero e positiva no logo
acima. O mesmo procedimento aplica-se à variação do lucro
(`variavel = "dlucro_esc"`), para verificar se as firmas evitam divulgar
quedas do lucro. Tendo em vista que o resultado depende da largura dos
intervalos, a função repete o teste com metade, uma vez e meia e o dobro
da largura e, com `largura = NULL`, adota a regra de Degeorge, Patel e
Zeckhauser (1999), isto é, \\2 \\ IQR \\ N^{-1/3}\\, em que \\IQR\\ é o
intervalo interquartil.

A Tabela 9 apresenta os resultados com os dados da CVM, para a mesma
amostra da seção 8.

**Tabela 9 - Teste de descontinuidade em torno de zero, DFP de 2014 a
2025**

| Variável                    | Intervalo    | Observado | Esperado | z     | p-valor |
|-----------------------------|--------------|-----------|----------|-------|---------|
| Lucro líquido / Ativo(t-1)  | De -0,01 a 0 | 124       | 162,0    | -2,73 | 0,003   |
| Lucro líquido / Ativo(t-1)  | De 0 a 0,01  | 216       | 173,0    | 2,56  | 0,005   |
| ΔLucro líquido / Ativo(t-1) | De -0,01 a 0 | 327       | 331,0    | -0,19 | 0,424   |
| ΔLucro líquido / Ativo(t-1) | De 0 a 0,01  | 393       | 330,5    | 2,83  | 0,002   |

Fonte: elaborada pelo autor (2026), com dados da CVM.

Nota: 3.789 observações para o lucro e 3.788 para a variação do lucro;
p-valores unicaudais.

Constata-se que o número de firmas-ano passa de 124 no intervalo logo
abaixo de zero para 216 no logo acima, com diferenças significativas a
1% nos dois lados, o que sugere que as companhias evitam divulgar
pequenos prejuízos, em consonância com Burgstahler e Dichev (1997). O
resultado mantém-se significativo a 1% nas demais larguras testadas
(0,005, 0,015 e 0,02). Quanto à variação do lucro, os indícios são mais
fracos: há excesso de pequenos aumentos, mas não escassez de pequenas
quedas, e, como o pico dessa distribuição está próximo de zero, a
frequência esperada pela média dos vizinhos é menos confiável.

Ressalta-se que a descontinuidade é compatível com o gerenciamento de
resultados, mas não o comprova, visto que a escolha do deflator e a
seleção da amostra também podem produzi-la (Durtschi; Easton, 2005).
Além disso, o teste supõe observações independentes, ao passo que a
mesma companhia aparece em vários anos, os testes dos dois intervalos
não são independentes entre si e a fórmula da variância ignora a
covariância entre intervalos vizinhos.

### 10.2 Estatísticas descritivas e comparação de grupos

A função
[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
apresenta as estatísticas descritivas das medidas e as correlações de
Pearson e de Spearman entre elas, no total ou por setor, ano ou outra
coluna do painel. Como os *accruals* discricionários são resíduos de
regressões por grupo, sua média é nula em cada grupo de estimação, por
construção (exceto na medida pareada da seção 6.3); por essa razão, para
comparar setores ou anos, recomenda-se a média do valor absoluto, que
mede a magnitude do gerenciamento em qualquer direção. Quando a coluna
define dois grupos, a função testa a diferença de médias, tanto da
medida com sinal quanto do valor absoluto, com erros-padrão agrupados
por firma e graus de liberdade iguais ao número de firmas menos um. A
comparação não controla outras características das companhias, de modo
que não permite, por si só, atribuir a diferença ao grupo.

Os gráficos das medidas são obtidos com
[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md):
o histograma do teste de descontinuidade, a evolução anual, a comparação
entre grupos, o perfil de uma companhia em relação aos quartis do seu
setor, a qualidade dos *accruals* por companhia ou grupo (`"aq_dd"`) e
os testes de especificação e de poder da seção 8. Cada gráfico traz uma
nota com os parâmetros de interpretação: (i) no teste de
descontinuidade, os valores críticos (z de 1,64 a 5% e de 2,33 a 1%, em
módulo) e a conclusão; (ii) nas médias do valor absoluto, a conversão
para porcentagem do deflator e a média do período; (iii) no perfil da
companhia, a direção do efeito da medida sobre o lucro e o número de
anos fora dos quartis do setor; (iv) na qualidade dos *accruals*, a
mediana das companhias e a posição da companhia escolhida; e (v) nos
testes dos modelos, a referência usual de 80% de detecção e a faixa em
que a taxa de rejeição de um modelo bem especificado fica em 95% dos
casos, obtida pela distribuição binomial (de 2,4% a 8,0% com 250
amostras a 5%). Ressalta-se que não há um valor dos *accruals*
discricionários a partir do qual se conclua que houve gerenciamento,
razão pela qual a leitura é sempre comparativa.

### 10.3 Suavização dos resultados e reversão dos *accruals*

As medidas de Leuz, Nanda e Wysocki (2003) (seção 6.11) complementam os
modelos de *accruals* discricionários por não dependerem de um modelo de
expectativa. Com os dados da CVM de 2014 a 2025, as medidas por firma
foram obtidas para 386 companhias com, no mínimo, cinco anos. A mediana
de \\EM1\\ foi de 1,049, com 47,1% das companhias com lucro menos
volátil que o fluxo de caixa (\\EM1 \< 1\\), e a de \\EM2\\, de -0,682,
com correlação negativa entre a variação dos *accruals* e a do caixa em
90,1% das companhias. No conjunto da amostra, calculadas como no artigo
para um país, as medidas foram de 1,049 (\\EM1\\), -0,599 (\\EM2\\),
0,856 (\\EM3\\) e 1,742 (\\EM4\\), esta última correspondente às 216
firmas-ano com pequenos lucros e às 124 com pequenos prejuízos da Tabela
9. Como as medidas foram concebidas para comparar países, sua leitura
também é comparativa: por grupo
(`gr_suavizacao(res, nivel = "grupo", grupos = "setor")`), a medida
agregada ordena os setores, e, por firma, as medidas podem ser
utilizadas como variáveis em regressões.

O teste de reversão de Dechow *et al.* (2012) (seção 6.10) permite, por
sua vez, verificar se os *accruals* das firmas-ano de interesse revertem
nos anos seguintes, como ocorreria se tivessem sido gerenciados. A
título de ilustração, tomando como evento as firmas-ano com pequenos
lucros (lucro líquido entre 0 e 1% do ativo de t-1), que, segundo a
Tabela 9, são mais numerosas que o esperado,
[`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md)
indica, em 3.188 observações de 474 companhias, com 171 eventos,
*accruals* 0,8 ponto percentual do ativo maiores no ano do evento,
diferença não significativa (\\b = 0{,}0081\\; erro-padrão de 0,0083), e
ausência de reversão nos dois anos seguintes (\\c = 0{,}0085\\ e \\d =
-0{,}0036\\), de modo que a hipótese \\b - (c + d) = 0\\ não é rejeitada
(p-valor unicaudal de 0,407). Infere-se, assim, que não há indícios de
que o excesso de pequenos lucros decorra, em média, de *accruals*
inflados que revertem, o que é compatível com o uso de outras formas de
gerenciamento, como as atividades reais, ou com explicações que não
envolvem gerenciamento (Durtschi; Easton, 2005). Ressalta-se que a
escolha do evento é do pesquisador e que o teste tem maior poder quando
o evento é definido por um incentivo externo aos *accruals*, como uma
emissão de ações.

## 11 LIMITAÇÕES

Os procedimentos descritos apresentam limitações que devem ser
consideradas na interpretação dos resultados. Em primeiro lugar, a DFP
divulga o imobilizado líquido, ao passo que Jones (1991) utiliza o
imobilizado bruto. Em segundo lugar, o setor e a categoria de registro
refletem o cadastro vigente, e não a classificação de cada ano. Além
disso, a versão do modelo de Kang e Sivaramakrishnan (1995) é
simplificada e, em virtude do critério de instrumentos fracos e da
exigência de dados de t-2, cobre parte menor da amostra. Quanto às
instituições financeiras, a DFP não contém créditos em atraso nem baixas
para prejuízo, e a identificação das contas por descrição depende da
nomenclatura de cada instituição. Em 37 bancos-ano do painel de 2014 a
2025 há PCLD, mas não há carteira de crédito identificável no balanço
padronizado. Em 12 deles, a instituição divulgava apenas o total dos
ativos financeiros ao custo amortizado (Santander, de 2019 a 2023 e em
2025; Pine, de 2018 a 2020; Itaú, em 2018; Bradesco, em 2020; e
Mercantil do Brasil, em 2021). Nos outros 25 (Banrisul, BRB, ABC Brasil,
BTG Pactual e Pine até 2017 e Banestes até 2019), utilizava a categoria
“Empréstimos e Recebíveis” do IAS 39 (IASB, 2003), que não é aproveitada
por reunir operações com clientes, com instituições financeiras e outros
recebíveis. O Banco do Brasil e o Bradesco, até 2019, e o Itaú, até
2017, entram com a carteira líquida da provisão, única divulgada no
balanço padronizado nesses anos, sem a provisão em conta-filha; quando a
base muda entre dois anos, como no Banco do Brasil em 2020, a variação
da carteira não é calculada, e a observação sai da amostra. A PCLD, por
sua vez, não é homogênea quanto à recuperação de créditos baixados como
prejuízo: na amostra de estimação, em 18 bancos-ano (21 no painel), a
recuperação aparece em linha separada e não é deduzida (Itaú de 2015 a
2017, Pan de 2015 a 2018, BMG de 2018 a 2025 e ABC Brasil de 2021 a
2023), ao passo que o ABC Brasil, até 2020, informa a perda já líquida
das recuperações. Ademais, o lucro antes da PCLD corresponde ao lucro
líquido, depois dos tributos, acrescido da despesa de provisão, e não ao
lucro antes dos tributos e da provisão, como na literatura, o que pode
afetar a magnitude do coeficiente \\\theta_2\\. A amostra de bancos
também reúne demonstrações em IFRS e segundo as normas do Banco Central,
que adotaram o modelo de perda esperada em datas distintas (seção 6.12).
No modelo de Paulo (2007), os *accruals* totais são obtidos pela
abordagem do fluxo de caixa, e não pela do balanço, e o intangível
substitui o ativo diferido (seção 6.8); nas equações de Roychowdhury
(2006), as despesas discricionárias não incluem pesquisa e
desenvolvimento nem propaganda. Além disso, em 37 observações da
amostra, o custo dos bens e serviços vendidos (3 casos) ou as despesas
com vendas ou administrativas (34 casos) aparecem com sinal positivo,
contrário ao da DRE, seja por erro de sinal (como o custo da Vale em
2022), seja por reversões ou receitas classificadas nessas linhas; o uso
do valor absoluto corrige o primeiro caso, mas não o segundo. Quanto às
medidas de Leuz, Nanda e Wysocki (2003), o pacote utiliza o lucro
líquido e os *accruals* da demonstração dos fluxos de caixa, e não o
lucro operacional e os *accruals* do balanço, e as medidas por firma
baseiam-se em séries de, no máximo, 11 anos. O modelo de Dechow *et al.*
(2012) segue a forma aplicada na literatura brasileira, com os
*accruals* de t-1 como regressor; o teste dos autores
([`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md))
depende da definição do evento pelo pesquisador. Por fim, cabe lembrar
que todos os modelos de *accruals* discricionários estão sujeitos a
erros de especificação, de modo que os resíduos combinam gerenciamento e
erros de mensuração dos *accruals* normais (Dechow; Sloan; Sweeney,
1995), o que recomenda o uso de mais de um modelo como teste de
robustez.

## 12 REPRODUÇÃO

Com os dados da CVM, o fluxo completo é o seguinte:

``` r

library(MAGER)

painel <- cvm_painel(2014:2025)          # resultados de referência da seção 8
res <- gr_estimar_todos(painel)          # todos os modelos de accruals
res$da                                   # accruals discricionários e atividades reais
res$aq                                   # qualidade dos accruals por firma
res$suavizacao                           # suavização (Leuz et al., 2003) por firma
gr_tabela(res, "tabela_modelos.docx")    # tabela com erros agrupados por firma
gr_tabela(res, modelos = c("Kasznik (1999)", "Pae (2005)",
                           "Ball e Shivakumar (2006)", "Dechow et al. (2012)"))
tst <- gr_testar_modelos(painel, semente = 2026)  # especificação e poder (seção 8)

bancos <- cvm_painel_financeiras(2014:2025,
                                 firmas = unique(painel$firma[painel$eh_financeira]))
dllp <- gr_dllp(bancos)

d <- gr_descontinuidade(res)             # salto em torno de zero (seção 10)
gr_grafico(d)
gr_suavizacao(res, nivel = "grupo", grupos = "setor")  # Leuz et al. por setor
p <- res$dados
p$evento <- p$roa >= 0 & p$roa <= 0.01   # pequenos lucros
gr_teste_reversao(p, "evento")           # reversão dos accruals (seção 10.3)
gr_descritiva(res)                       # descritivas e correlações
gr_grafico(res, "da_kothari", por = "setor")
gr_grafico(res, "aq_dd", por = "setor")  # qualidade dos accruals
gr_grafico(tst)                          # poder dos modelos
gr_grafico(tst, "especificacao")         # rejeições sem manipulação
```

Como a CVM continua atualizando os arquivos depois de publicados, com
entregas tardias e reapresentações (as DFPs dos últimos cinco anos são
regravadas toda semana), a mesma chamada, feita em datas diferentes,
pode produzir resultados ligeiramente distintos. Para que a pesquisa
possa ser reproduzida, o pacote anota cada download na pasta dos
arquivos e associa a cada painel e resultado a lista dos arquivos
utilizados, com a data do download e o código MD5 que identifica a
versão de cada arquivo
([`cvm_fontes()`](https://alexsandroprado.site/mager/reference/cvm_fontes.md)).
Essa lista é gravada na aba `fontes_cvm` de
[`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
e na planilha de
[`cvm_exportar_layout()`](https://alexsandroprado.site/mager/reference/cvm_exportar_layout.md).
Recomenda-se, assim, (i) informar no trabalho a data de download dos
dados; (ii) guardar a tabela de fontes e uma cópia da pasta dos arquivos
([`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md));
e (iii) durante o projeto, impedir a atualização automática dos arquivos
com `options(MAGER.max_idade_dias = Inf)`. Quem for replicar o estudo
pode verificar, com
[`cvm_conferir_fontes()`](https://alexsandroprado.site/mager/reference/cvm_conferir_fontes.md),
se dispõe exatamente das mesmas versões dos arquivos:

``` r

options(MAGER.max_idade_dias = Inf)      # não atualiza os arquivos já baixados
cvm_fontes(res)                          # arquivos, datas de download e MD5
gr_exportar_resultados(res, "resultados.xlsx")   # inclui a aba fontes_cvm

fontes <- readxl::read_excel("resultados.xlsx", sheet = "fontes_cvm")
cvm_conferir_fontes(fontes)              # mesmas versões dos arquivos?
```

Com dados de outras fontes, utiliza-se o layout de planilha:

``` r

gr_layout_modelo("meus_dados.xlsx")      # gera a planilha a preencher
res <- gr_layout_estimar("meus_dados.xlsx", arquivo_saida = "resultados.xlsx")
```

O exemplo a seguir utiliza os dados simulados do pacote e pode ser
executado sem acesso à internet:

``` r

library(MAGER)
res <- gr_estimar_todos(gr_dados_exemplo())
res
#> Resultado de gr_estimar_todos()
#> Observações preparadas: 1200 | firmas: 120 | anos: 2015-2024 
#> 
#> Observações com accrual discricionário estimado:
#>           da_jones       da_jones_mod         da_pareado         da_kothari 
#>               1200               1200               1200               1200 
#>           da_ks_iv         da_kasznik             da_pae da_ball_shivakumar 
#>               1080               1200               1200               1200 
#>            da_dhks       da_mcnichols           da_paulo         residuo_dd 
#>               1080               1080               1080               1080 
#> 
#> Kang-Sivaramakrishnan: 36 de 36 grupos aceitos no teste de instrumentos fracos (ver $diagnostico_ks).
#> 
#> Atividades reais anormais (Roychowdhury): 1080 firmas-ano com ab_prod e ab_desp
#> 
#> Firmas com qualidade dos accruals (Dechow-Dichev): 120 
#> Firmas com medidas de suavização (Leuz et al., 2003): 120 
#> Use gr_tabela() para a tabela dos modelos e $da para os accruals.
head(res$da)
#> # A tibble: 6 × 21
#>   firma   ano setor    da_jones da_jones_mod da_pareado da_kothari da_ks_iv
#>   <int> <int> <chr>       <dbl>        <dbl>      <dbl>      <dbl>    <dbl>
#> 1     1  2015 Setor A -0.0144      -0.0123      0.0106    0.00507  NA      
#> 2     1  2016 Setor A  0.00661      0.00988     0.0162    0.0330    0.0209 
#> 3     1  2017 Setor A -0.0338      -0.0362     -0.0455   -0.0365   -0.0469 
#> 4     1  2018 Setor A  0.0153       0.0148      0.0945    0.0196   -0.00489
#> 5     1  2019 Setor A -0.000240    -0.000803    0.00950   0.000939 -0.0151 
#> 6     1  2020 Setor A -0.0206      -0.0271     -0.0151   -0.00415  -0.0410 
#> # ℹ 13 more variables: da_kasznik <dbl>, da_pae <dbl>,
#> #   da_ball_shivakumar <dbl>, da_dhks <dbl>, da_mcnichols <dbl>,
#> #   da_paulo <dbl>, residuo_dd <dbl>, ab_prod <dbl>, ab_desp <dbl>,
#> #   ab_cfo <dbl>, rem <dbl>, rem_cfo_desp <dbl>, rem_padronizado <dbl>
gr_descontinuidade(res)
#> Teste de descontinuidade (Burgstahler e Dichev, 1997)
#> Variável: roa | corte: 0 | largura dos intervalos: 0,01
#> 
#>        intervalo observado esperado     z     p
#>  abaixo do corte        21     26,5 -0,95 0,170
#>   acima do corte        33     33,5 -0,07 0,529
#> 
#> Firmas-ano: 1.200 
#> Indício esperado: z negativo abaixo e positivo acima do corte (p-valores unicaudais).
#> Outras larguras em $sensibilidade; histograma com gr_grafico().
gr_descritiva(res, c("da_jones", "da_kothari", "da_kasznik", "da_pae", "rem"))
#> Estatísticas descritivas
#> 
#>    variavel    n media    dp    min     q1 mediana    q3   max media_abs
#>    da_jones 1200 0,000 0,026 -0,085 -0,018   0,001 0,017 0,071     0,021
#>  da_kothari 1200 0,000 0,023 -0,066 -0,015   0,000 0,015 0,064     0,018
#>  da_kasznik 1200 0,000 0,028 -0,084 -0,018   0,000 0,018 0,094     0,022
#>      da_pae 1200 0,000 0,023 -0,075 -0,016   0,000 0,015 0,074     0,018
#>         rem 1080 0,000 0,070 -0,225 -0,046  -0,001 0,042 0,222     0,055
#> 
#> Correlações (Pearson abaixo da diagonal; Spearman acima):
#>            da_jones da_kothari da_kasznik da_pae  rem
#> da_jones          1       0,87       0,94   0,88 0,04
#> da_kothari     0,87          1       0,77   0,72 0,02
#> da_kasznik     0,95       0,78          1   0,90 0,03
#> da_pae         0,89       0,73       0,90      1 0,03
#> rem            0,01       0,02       0,01   0,01    1
```

As Figuras 1 e 2 ilustram os gráficos do pacote com esses dados
simulados, sem interpretação econômica:

``` r

gr_grafico(gr_descontinuidade(res))
```

![Figura 1 - Descontinuidade na distribuição dos lucros (dados
simulados)](metodologia_files/figure-html/unnamed-chunk-6-1.png)

Figura 1 - Descontinuidade na distribuição dos lucros (dados simulados)

``` r

gr_grafico(res, "da_kothari", firma = 1)
```

![Figura 2 - Accruals discricionários de uma firma e do seu setor (dados
simulados)](metodologia_files/figure-html/unnamed-chunk-7-1.png)

Figura 2 - Accruals discricionários de uma firma e do seu setor (dados
simulados)

## REFERÊNCIAS

BALL, R.; SHIVAKUMAR, L. The role of accruals in asymmetrically timely
gain and loss recognition. **Journal of Accounting Research**, v. 44,
n. 2, p. 207-242, 2006. DOI: 10.1111/j.1475-679X.2006.00198.x.

BEATTY, A. L.; KE, B.; PETRONI, K. R. Earnings management to avoid
earnings declines across publicly and privately held banks. **The
Accounting Review**, v. 77, n. 3, p. 547-570, 2002.

BRASIL. Conselho Monetário Nacional. Resolução CMN nº 4.966, de 25 de
novembro de 2021. Dispõe sobre os conceitos e os critérios contábeis
aplicáveis a instrumentos financeiros, bem como para a designação e o
reconhecimento das relações de proteção (contabilidade de *hedge*) pelas
instituições financeiras e demais instituições autorizadas a funcionar
pelo Banco Central do Brasil. Brasília, DF: CMN, 2021. Disponível em:
<https://www.normasbrasil.com.br/norma/resolucao-4966-2021_423489.html>.
Acesso em: 5 dez. 2026.

BURGSTAHLER, D.; DICHEV, I. Earnings management to avoid earnings
decreases and losses. **Journal of Accounting and Economics**, v. 24,
n. 1, p. 99-126, 1997.

CAMERON, A. C.; MILLER, D. L. A practitioner’s guide to cluster-robust
inference. **Journal of Human Resources**, v. 50, n. 2, p. 317-372,
2015.

COHEN, D. A.; DEY, A.; LYS, T. Z. Real and accrual-based earnings
management in the pre- and post-Sarbanes-Oxley periods. **The Accounting
Review**, v. 83, n. 3, p. 757-787, 2008. DOI:
10.2308/accr.2008.83.3.757.

COHEN, D. A.; ZAROWIN, P. Accrual-based and real earnings management
activities around seasoned equity offerings. **Journal of Accounting and
Economics**, v. 50, n. 1, p. 2-19, 2010. DOI:
10.1016/j.jacceco.2010.01.002.

CRAGG, J. G.; DONALD, S. G. Testing identifiability and specification in
instrumental variable models. **Econometric Theory**, v. 9, n. 2,
p. 222-240, 1993.

CVM. COMISSÃO DE VALORES MOBILIÁRIOS. Resolução CVM nº 80, de 29 de
março de 2022. Dispõe sobre o registro e a prestação de informações
periódicas e eventuais dos emissores de valores mobiliários admitidos à
negociação em mercados regulamentados de valores mobiliários. Rio de
Janeiro: CVM, 2022. Disponível em:
<https://conteudo.cvm.gov.br/cvm_institucional/export/sites/cvm/legislacao/resolucoes/anexos/001/resol080consolid.pdf>.
Acesso em: 5 dez. 2026.

CVM. COMISSÃO DE VALORES MOBILIÁRIOS. **Cias Abertas**: Documentos:
Formulário de Demonstrações Financeiras Padronizadas (DFP). Rio de
Janeiro: CVM, 2026a. Disponível em:
<https://dados.cvm.gov.br/dataset/cia_aberta-doc-dfp>. Acesso em: 5 dez.
2026.

CVM. COMISSÃO DE VALORES MOBILIÁRIOS. **Cias Abertas**: Informação
Cadastral. Rio de Janeiro: CVM, 2026b. Disponível em:
<https://dados.cvm.gov.br/dataset/cia_aberta-cad>. Acesso em: 3 dez.
2026.

DECHOW, P. M. Accounting earnings and cash flows as measures of firm
performance: the role of accounting accruals. **Journal of Accounting
and Economics**, v. 18, n. 1, p. 3-42, 1994.

DECHOW, P. M.; DICHEV, I. D. The quality of accruals and earnings: the
role of accrual estimation errors. **The Accounting Review**, v. 77,
supplement, p. 35-59, 2002.

DECHOW, P. M. *et al.* Detecting earnings management: a new approach.
**Journal of Accounting Research**, v. 50, n. 2, p. 275-334, 2012. DOI:
10.1111/j.1475-679X.2012.00449.x.

DECHOW, P. M.; SLOAN, R. G.; SWEENEY, A. P. Detecting earnings
management. **The Accounting Review**, v. 70, n. 2, p. 193-225, 1995.

DEFOND, M. L.; JIAMBALVO, J. Debt covenant violation and manipulation of
accruals. **Journal of Accounting and Economics**, v. 17, n. 1-2,
p. 145-176, 1994.

DEGEORGE, F.; PATEL, J.; ZECKHAUSER, R. Earnings management to exceed
thresholds. **The Journal of Business**, v. 72, n. 1, p. 1-33, 1999.

DIAS, A. L. *et al.* Efeitos do CPC 47 no gerenciamento de resultados
das empresas listadas na B3. **Revista Ambiente Contábil**, v. 15, n. 1,
p. 154-179, 2023. DOI: 10.21680/2176-9036.2023v15n1ID27956.

DURTSCHI, C.; EASTON, P. Earnings management? The shapes of the
frequency distributions of earnings metrics are not evidence ipso facto.
**Journal of Accounting Research**, v. 43, n. 4, p. 557-592, 2005.

FRANCIS, J. *et al.* The market pricing of accruals quality. **Journal
of Accounting and Economics**, v. 39, n. 2, p. 295-327, 2005.

HEALY, P. M.; WAHLEN, J. M. A review of the earnings management
literature and its implications for standard setting. **Accounting
Horizons**, v. 13, n. 4, p. 365-383, 1999.

HRIBAR, P.; COLLINS, D. W. Errors in estimating accruals: implications
for empirical research. **Journal of Accounting Research**, v. 40, n. 1,
p. 105-134, 2002.

IASB. INTERNATIONAL ACCOUNTING STANDARDS BOARD. **IAS 39**: financial
instruments: recognition and measurement. London: IASB, 2003.

IASB. INTERNATIONAL ACCOUNTING STANDARDS BOARD. **IFRS 9**: financial
instruments. London: IFRS Foundation, 2014.

JONES, J. J. Earnings management during import relief investigations.
**Journal of Accounting Research**, v. 29, n. 2, p. 193-228, 1991.

KANAGARETNAM, K.; LOBO, G. J.; MATHIEU, R. Managerial incentives for
income smoothing through bank loan loss provisions. **Review of
Quantitative Finance and Accounting**, v. 20, n. 1, p. 63-80, 2003.

KANG, S.-H.; SIVARAMAKRISHNAN, K. Issues in testing earnings management
and an instrumental variable approach. **Journal of Accounting
Research**, v. 33, n. 2, p. 353-367, 1995.

KASZNIK, R. On the association between voluntary disclosure and earnings
management. **Journal of Accounting Research**, v. 37, n. 1, p. 57-81,
1999. DOI: 10.2307/2491396.

KOTHARI, S. P.; LEONE, A. J.; WASLEY, C. E. Performance matched
discretionary accrual measures. **Journal of Accounting and Economics**,
v. 39, n. 1, p. 163-197, 2005.

LEUZ, C.; NANDA, D.; WYSOCKI, P. D. Earnings management and investor
protection: an international comparison. **Journal of Financial
Economics**, v. 69, n. 3, p. 505-527, 2003. DOI:
10.1016/S0304-405X(03)00121-1.

MARTINEZ, A. L. **“Gerenciamento” dos resultados contábeis**: estudo
empírico das companhias abertas brasileiras. 2001. Tese (Doutorado em
Controladoria e Contabilidade) - Faculdade de Economia, Administração e
Contabilidade, Universidade de São Paulo, São Paulo, 2001.

MCNICHOLS, M. F. Discussion of the quality of accruals and earnings: the
role of accrual estimation errors. **The Accounting Review**, v. 77,
supplement, p. 61-69, 2002.

MEDEIROS, J. T. *et al.* Previsão de analistas e as estratégias de
gerenciamento de resultados utilizadas para evitar surpresa nos lucros.
**Revista Universo Contábil**, v. 15, n. 1, p. 49-64, 2019. DOI:
10.4270/ruc.2019103.

MOTA, R. H. G. **A influência dos ciclos econômicos no gerenciamento de
resultados contábeis**. 2018. Tese (Doutorado em Ciências Contábeis) -
Programa Multi-Institucional e Inter-Regional de Pós-Graduação em
Ciências Contábeis, Universidade de Brasília, Universidade Federal da
Paraíba e Universidade Federal do Rio Grande do Norte, Natal, 2018.

PAE, J. Expected accrual models: the impact of operating cash flows and
reversals of accruals. **Review of Quantitative Finance and
Accounting**, v. 24, n. 1, p. 5-22, 2005. DOI:
10.1007/s11156-005-5324-7.

PAULO, E. **Manipulação das informações contábeis**: uma análise teórica
e empírica sobre os modelos operacionais de detecção de gerenciamento de
resultados. 2007. Tese (Doutorado em Controladoria e Contabilidade) -
Faculdade de Economia, Administração e Contabilidade, Universidade de
São Paulo, São Paulo, 2007.

PAULO, E.; MOTA, R. H. G. Ciclos econômicos e estratégias de
gerenciamento de resultados contábeis: um estudo nas companhias abertas
brasileiras. **Revista Contabilidade & Finanças**, v. 30, n. 80,
p. 216-233, 2019. DOI: 10.1590/1808-057x201806870.

PETERSEN, M. A. Estimating standard errors in finance panel data sets:
comparing approaches. **The Review of Financial Studies**, v. 22, n. 1,
p. 435-480, 2009.

ROYCHOWDHURY, S. Earnings management through real activities
manipulation. **Journal of Accounting and Economics**, v. 42, n. 3,
p. 335-370, 2006. DOI: 10.1016/j.jacceco.2006.01.002.

SANDERSON, E.; WINDMEIJER, F. A weak instrument F-test in linear IV
models with multiple endogenous variables. **Journal of Econometrics**,
v. 190, n. 2, p. 212-221, 2016.

STAIGER, D.; STOCK, J. H. Instrumental variables regression with weak
instruments. **Econometrica**, v. 65, n. 3, p. 557-586, 1997.

STOCK, J. H.; YOGO, M. Testing for weak instruments in linear IV
regression. In: ANDREWS, D. W. K.; STOCK, J. H. (ed.). **Identification
and inference for econometric models**: essays in honor of Thomas
Rothenberg. Cambridge: Cambridge University Press, 2005. p. 80-108.

VIANA, D. B. C.; LOURENÇO, I. Earnings management of Brazilian firms in
the IFRS era: the role of economic and institutional factors.
**Contaduría y Administración**, v. 67, n. 1, p. 176-213, 2022. DOI:
10.22201/fca.24488410e.2022.2599.

ZANG, A. Y. Evidence on the trade-off between real activities
manipulation and accrual-based earnings management. **The Accounting
Review**, v. 87, n. 2, p. 675-703, 2012. DOI: 10.2308/accr-10196.
