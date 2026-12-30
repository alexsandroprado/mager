# MAGER

MAGER é a sigla de **M**ensuração e **A**nálise do **Ge**renciamento de
**R**esultados, com dados abertos da CVM.

Em fase experimental: funções e argumentos ainda podem mudar entre
versões.

Site do pacote, com a ajuda de todas as funções e a metodologia:
<https://alexsandroprado.site/mager/>. Problemas e sugestões podem ser
registrados nas
[issues](https://github.com/alexsandroprado/mager/issues) do
repositório.

O pacote baixa e organiza as Demonstrações Financeiras Padronizadas
(DFP) do Portal de Dados Abertos da CVM e estima os principais modelos
de accruals discricionários da literatura. Também testa o salto da
distribuição dos lucros em torno de zero e traz estatísticas
descritivas, comparações entre grupos e gráficos das medidas, além de um
layout de planilha para estimar todos os modelos com dados de outras
fontes (Economatica, Refinitiv, IF.data) ou para conferir e completar os
dados da CVM antes da estimação.

| Modelo | Função | Referência |
|----|----|----|
| Jones | [`gr_jones()`](https://alexsandroprado.site/mager/reference/gr_jones.md) | Jones (1991) |
| Jones Modificado | [`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md) | Dechow, Sloan e Sweeney (1995) |
| Desempenho (ROA) | [`gr_kothari()`](https://alexsandroprado.site/mager/reference/gr_kothari.md) | Kothari, Leone e Wasley (2005) |
| Pareamento pelo desempenho | [`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md) | Kothari, Leone e Wasley (2005) |
| Variáveis instrumentais | [`gr_kang_siva()`](https://alexsandroprado.site/mager/reference/gr_kang_siva.md) | Kang e Sivaramakrishnan (1995) |
| Jones Modificado com variação do CFO | [`gr_kasznik()`](https://alexsandroprado.site/mager/reference/gr_kasznik.md) | Kasznik (1999) |
| Jones com CFO e accruals defasados | [`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md) | Pae (2005) |
| Reconhecimento assimétrico de perdas | [`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md) | Ball e Shivakumar (2006) |
| Reversão dos accruals | [`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md), [`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md) | Dechow, Hutton, Kim e Sloan (2012) |
| Qualidade dos accruals | [`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md), [`gr_qualidade_accruals()`](https://alexsandroprado.site/mager/reference/gr_qualidade_accruals.md) | Dechow e Dichev (2002) |
| DD com regressores de Jones | [`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md) | McNichols (2002) |
| Atividades reais anormais e medidas agregadas | [`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md) | Roychowdhury (2006); Cohen, Dey e Lys (2008); Cohen e Zarowin (2010); Zang (2012) |
| Accruals com controle das atividades reais | [`gr_paulo()`](https://alexsandroprado.site/mager/reference/gr_paulo.md) | Paulo (2007) |
| Suavização e discricionariedade | [`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md) | Leuz, Nanda e Wysocki (2003) |
| PCLD discricionária (bancos) | [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md) | Beatty, Ke e Petroni (2002) |

## Instalação

Pelo GitHub (instala também as dependências e a vinheta de metodologia):

``` r

# install.packages("remotes")
remotes::install_github("alexsandroprado/mager", build_vignettes = TRUE)
```

A vinheta exige os pacotes `knitr` e `rmarkdown` e o pandoc, que
acompanha o RStudio e o Positron; sem eles, use
`build_vignettes = FALSE`.

A partir do arquivo do pacote (`.tar.gz`), instale primeiro as
dependências do CRAN (a instalação de um arquivo local não as instala
sozinha) e depois o pacote:

``` r

install.packages(c("AER", "dplyr", "purrr", "readr", "readxl", "rlang", "sandwich",
                   "stringr", "tibble", "withr", "writexl"))
install.packages("MAGER_0.1.0.tar.gz", repos = NULL, type = "source")
```

Alternativamente, `remotes::install_local("MAGER_0.1.0.tar.gz")` instala
as dependências e o pacote de uma vez. Para gerar tabelas, instale
também `modelsummary` (e `duckdb` e `DBI`, se quiser gravar em DuckDB).

## Uso 1: dados da CVM

``` r

library(MAGER)

# Estudo de 2015 a 2024: 2014 serve só como t-1 e 2025 fornece o CFO de t+1
# do McNichols e do Dechow-Dichev (os demais modelos também são estimados
# para 2025; filtre os anos do estudo). As exceções são o Kang e
# Sivaramakrishnan, o Paulo, o Dechow et al. (2012) e os custos de produção
# de Roychowdhury, que exigem t-2: eles começam em 2016 (para cobrir 2015,
# comece o painel em 2013).
painel <- cvm_painel(2014:2025)

res <- gr_estimar_todos(painel)   # todos os modelos de accruals
res                               # resumo da cobertura
res$da                            # accruals discricionários e atividades reais anormais
res$aq                            # qualidade dos accruals por firma
res$suavizacao                    # suavização (Leuz et al., 2003) por firma
gr_qualidade_accruals(res$da, janela = 5)  # por firma-ano, em janelas de 5 anos
gr_tabela(res)                    # tabela com erros-padrão agrupados por firma
gr_tabela(res, "tabela.docx")     # ou em Word, HTML, LaTeX...
gr_tabela(res, modelos = c("Kasznik (1999)", "Pae (2005)"))  # só alguns modelos

# Testes de especificação e de poder dos modelos (pouco mais de uma hora)
tst <- gr_testar_modelos(painel, semente = 2026)
tst
gr_exportar_resultados(tst, "testes_modelos.xlsx")

# Instituições financeiras: provisão discricionária para PCLD
bancos <- cvm_painel_financeiras(2014:2025, firmas = unique(painel$firma[painel$eh_financeira]))
dllp <- gr_dllp(bancos)

# Gravar painéis e resultados num banco DuckDB (requer duckdb e DBI)
gr_salvar_duckdb("gerenciamento.duckdb", painel = painel, resultado = res, bancos = dllp)
```

Os arquivos baixados ficam em
[`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md)
(cerca de 140 MB para as DFPs de 2014 a 2025). Para usar outra pasta,
defina `options(MAGER.pasta = "minha/pasta")`; para apagar os arquivos,
use
[`cvm_limpar_cache()`](https://alexsandroprado.site/mager/reference/cvm_limpar_cache.md).
A CVM continua atualizando os arquivos depois de publicados (entregas
tardias e reapresentações): as DFPs dos últimos cinco anos são
regravadas toda semana e o cadastro, todo dia. Por isso, quando um
arquivo baixado tem mais de 30 dias, o pacote consulta a data do arquivo
no site da CVM e baixa de novo só se houver versão mais nova; se o
download falhar, a versão anterior é mantida. O prazo é ajustável com
`options(MAGER.max_idade_dias = 60)`. Como a DFP é entregue em até três
meses após o fim do exercício, o arquivo do ano corrente (e o do ano
anterior, até abril) está incompleto; o pacote avisa quando esses anos
são pedidos.

### Análise dos resultados

``` r

# Há menos pequenos prejuízos e mais pequenos lucros do que o esperado?
d <- gr_descontinuidade(res)                 # Burgstahler e Dichev (1997)
d
gr_descontinuidade(res, "dlucro_esc")        # quedas do lucro, em vez de prejuízos

# Há accruals inflados que revertem nos anos seguintes? (Dechow et al., 2012)
p <- res$dados
p$evento <- p$roa >= 0 & p$roa <= 0.01       # firmas-ano de interesse
gr_teste_reversao(p, "evento")

# Suavização por setor, como Leuz, Nanda e Wysocki (2003) fazem por país
gr_suavizacao(res, nivel = "grupo", grupos = "setor")

# Descritivas, correlações e comparações
gr_descritiva(res)
gr_descritiva(res, "da_kothari", por = "setor")

# Gráficos (requerem o ggplot2)
gr_grafico(d)                                          # histograma
gr_grafico(res, c("da_jones", "da_kothari", "da_paulo"))  # evolução por ano
gr_grafico(res, "da_kothari", por = "setor")           # comparação dos setores
gr_grafico(res, "da_kothari", firma = 9512)            # uma firma e o seu setor
gr_grafico(res, "aq_dd", firma = 9512)                 # qualidade dos accruals

# Qual modelo usar? Especificação e poder (o teste completo leva pouco mais de 1 h)
tst <- gr_testar_modelos(painel, semente = 2026)
gr_grafico(tst)                                        # curva de poder
gr_grafico(tst, "especificacao")                       # rejeições sem manipulação
```

![Histograma do lucro líquido sobre o ativo de t-1 nas companhias
abertas brasileiras, de 2015 a 2025: 124 firmas-ano logo abaixo de zero
e 216 logo acima](reference/figures/descontinuidade.png)

Cada gráfico traz uma nota com os parâmetros de interpretação (valores
críticos do teste, direção do efeito sobre o lucro, comparação com a
média ou com o setor); para retirá-la, use `interpretar = FALSE`.

Para comparar grupos que não vêm no painel, como os segmentos de
listagem da B3, junte a coluna ao painel antes de
[`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
e use-a em `por`; com dois grupos,
[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
testa também a diferença de médias.

### Reprodutibilidade

Como os arquivos da CVM mudam com o tempo, a mesma chamada feita em
datas diferentes pode dar resultados um pouco diferentes. O pacote
registra, para cada painel e resultado, os arquivos usados, a data do
download e o MD5 que identifica a versão de cada um:

``` r

cvm_fontes(res)                      # arquivos, datas e MD5 usados no resultado
gr_exportar_resultados(res, "resultados.xlsx")  # inclui a aba fontes_cvm
options(MAGER.max_idade_dias = Inf)  # durante o projeto, não atualiza os arquivos

# Quem for replicar confere se tem as mesmas versões dos arquivos
fontes <- readxl::read_excel("resultados.xlsx", sheet = "fontes_cvm")
cvm_conferir_fontes(fontes)
```

Para publicar, informe a data de download e guarde a tabela de
[`cvm_fontes()`](https://alexsandroprado.site/mager/reference/cvm_fontes.md)
e uma cópia da pasta
[`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md).

### Comparação com a literatura

A seção 9 da metodologia
([`gr_metodologia()`](https://alexsandroprado.site/mager/reference/gr_metodologia.md))
compara os resultados do pacote com os de três artigos publicados,
replicando o período, a especificação e o tratamento de valores extremos
de cada um: Viana e Lourenço (2022), Kothari por indústria e ano; Dias
et al. (2023), Kothari com efeitos fixos de firma; e Medeiros et
al. (2019), Roychowdhury ano a ano. Onde as definições coincidem, os
números são praticamente os mesmos; as diferenças vêm do agrupamento da
estimação, da winsorização, da definição do fluxo de caixa e da
cobertura das bases comerciais. O script está em
[`data-raw/validacao-artigos.R`](https://github.com/alexsandroprado/mager/blob/main/data-raw/validacao-artigos.R).

## Uso 2: layout de planilha

``` r

# Gera a planilha a preencher (abas instrucoes, empresas, bancos, dicionario)
gr_layout_modelo("meus_dados.xlsx")

# ... preencha no Excel uma linha por empresa e ano ...

res <- gr_layout_estimar("meus_dados.xlsx", arquivo_saida = "resultados.xlsx")
```

A aba `dicionario` descreve cada coluna e indica a conta correspondente
da DFP. Para ver um exemplo preenchido, use
`gr_layout_modelo("exemplo.xlsx", exemplo = TRUE)`.

Também é possível exportar os dados da CVM no formato do layout,
conferir ou completar a planilha (por exemplo, com carteira e PCLD de
bancos obtidas no IF.data) e então estimar:

``` r

cvm_exportar_layout(2014:2025, "dados_cvm.xlsx")
res <- gr_layout_estimar("dados_cvm.xlsx", arquivo_saida = "resultados.xlsx")
```

## Como citar

No R, `citation("MAGER")` mostra a referência e a entrada BibTeX. Pela
ABNT NBR 6023:2018:

> PRADO, A. **MAGER**: Mensuração e Análise do Gerenciamento de
> Resultados. Versão 0.1.0. \[*S. l.*: *s. n.*\], 2026. Pacote do R.
> Disponível em: <https://github.com/alexsandroprado/mager>. Acesso em:
> dia mês. ano.

Citação no texto: Prado (2026) ou (Prado, 2026). Cite também os
trabalhos originais dos modelos utilizados, listados na metodologia. No
GitHub, o botão “Cite this repository” traz a referência em APA e
BibTeX.

## Metodologia

O pacote inclui um documento de metodologia (vinheta) com a fonte e o
tratamento dos dados, os critérios de amostra, as equações de todos os
modelos, a estratégia de estimação e inferência, resultados de
referência com os dados da CVM, as limitações e as referências pela
ABNT. O texto pode servir de base para a seção de procedimentos
metodológicos dos trabalhos.

``` r

vignette("metodologia", package = "MAGER")   # abre no navegador
gr_metodologia()                                  # o mesmo
gr_metodologia("metodologia.docx")                # versão editável em Word
```

## Tratamentos aplicados aos dados da CVM

- Valores convertidos para reais (coluna `ESCALA_MOEDA`) e lidos com
  ponto decimal; quando a escala declarada vem trocada (milhares
  marcados como unidades, ou o contrário), o erro de fator 1.000 é
  identificado pelo comparativo do ano seguinte e corrigido.
- Linhas repetidas nos arquivos da CVM (até 20 companhias por ano entre
  2018 e
  2025. lidas uma só vez; contas com valores divergentes no mesmo
        documento tratadas como ausentes.
- Valores originais, como publicados na DFP do próprio ano (padrão), ou
  reapresentados, tomados do comparativo da DFP do ano seguinte
  (`cvm_painel(valores = "reapresentados")`), como fazem as bases
  comerciais.
- Consolidado quando existir, individual caso contrário, com decisão
  única por companhia e data; variações não são calculadas quando a base
  muda entre anos.
- Contas das empresas extraídas pelos códigos padronizados da CVM, sem
  somar contas-filhas (exceto o estoque de longo prazo, localizado pela
  descrição); nos bancos, cujos códigos variam entre instituições,
  carteira, PCLD e lucro são localizados pela descrição da conta.
- Uma linha por companhia e ano; exercícios que não cobrem 12 meses
  (pelas datas da DRE, confirmadas pelo intervalo entre os balanços) têm
  os fluxos anulados.
- Balanço consolidado entregue zerado não tira a prioridade do
  individual.
- Só companhias Categoria A (`apenas_categoria_A = TRUE`) e, nos
  modelos, só firmas-ano com receita positiva em t e t-1
  (`exigir_receita_positiva = TRUE`).
- Firmas-ano com ativo total abaixo de R\$ 1.000 (`ativo_minimo`) ficam
  de fora: são DFPs de preenchimento, com valores simbólicos em todas as
  contas.
- Instituições financeiras identificadas pelo setor ou pelo plano de
  contas e tratadas em modelo próprio; a carteira entra bruta (a
  provisão em conta-filha é somada de volta) e, quando só existe a
  líquida, a variação não é calculada no ano em que a base muda.
- Holdings agrupadas no setor operacional para formar os grupos
  setor-ano.
- Defasagens só entre anos consecutivos; winsorização a 1% em cada
  cauda, inclusive do termo 1/Ativo.
- Exercícios encerrados fora de dezembro entram com o ano de
  encerramento.
- Custos e despesas da DRE (contas 3.02, 3.04.01 e 3.04.02) mantêm o
  sinal negativo no painel e entram nos modelos de Roychowdhury e Paulo
  em valor absoluto. Os estoques somam o circulante e o realizável a
  longo prazo (localizado pela descrição, pois o código mudou em 2018).
  Estoques, intangível e despesas vazios em todos os anos de uma
  companhia valem zero; vazios só em parte dos anos, ausentes.
- Grupos sem graus de liberdade (ajuste exato) recebem valor ausente, e
  não resíduo zero.

Esses critérios devem constar na metodologia do trabalho.

## Limitações

- O modelo de Kang e Sivaramakrishnan descarta grupos com instrumentos
  fracos e exige dados de t-2, por isso costuma cobrir uma parte menor
  da amostra; use-o como teste de robustez.
- A DFP não traz créditos em atraso nem baixas para prejuízo dos bancos,
  e alguns bancos não separam a carteira de crédito no balanço
  padronizado (Santander de 2019 a 2023 e em 2025, Pine de 2018 a 2020,
  Itaú em 2018, Bradesco em 2020, Mercantil do Brasil em 2021) ou usam a
  categoria “Empréstimos e Recebíveis” do IAS 39 (Banrisul, BRB, ABC
  Brasil, BTG Pactual e Pine até 2017, Banestes até 2019), que não é
  aproveitada. Para estudos sobre bancos, prefira o IF.data do Banco
  Central, inserido pelo layout.
- Na amostra de bancos convivem demonstrações em IFRS, com perda
  esperada desde 2018 (IFRS 9), e segundo as normas do Banco Central,
  com perda esperada só desde 2025 (Resolução CMN nº 4.966/2021); os
  efeitos de ano não absorvem toda essa mudança.
- A CVM divulga o imobilizado líquido; Jones (1991) usa o bruto.
- No modelo de Paulo (2007), os accruals totais vêm da abordagem do
  fluxo de caixa (lucro menos CFO), e não da do balanço, e o intangível
  substitui o ativo diferido; as despesas discricionárias de
  Roychowdhury (2006) não incluem pesquisa e desenvolvimento nem
  propaganda, que a DFP não separa.
