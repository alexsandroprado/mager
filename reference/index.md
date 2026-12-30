# Índice de pacotes

## Dados da CVM

Download das DFPs e montagem dos painéis firma-ano.

- [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
  : Monta o painel firma-ano a partir da DFP
- [`cvm_painel_financeiras()`](https://alexsandroprado.site/mager/reference/cvm_painel_financeiras.md)
  : Monta o painel de instituições financeiras para o modelo de PCLD
- [`cvm_baixar_dfp()`](https://alexsandroprado.site/mager/reference/cvm_baixar_dfp.md)
  : Baixa as Demonstrações Financeiras Padronizadas (DFP) da CVM
- [`cvm_baixar_cadastro()`](https://alexsandroprado.site/mager/reference/cvm_baixar_cadastro.md)
  : Baixa o cadastro de companhias abertas da CVM
- [`cvm_ler_cadastro()`](https://alexsandroprado.site/mager/reference/cvm_ler_cadastro.md)
  : Lê o cadastro de companhias abertas

## Leitura e auditoria das contas

- [`cvm_ler_demonstracao()`](https://alexsandroprado.site/mager/reference/cvm_ler_demonstracao.md)
  : Lê uma demonstração da DFP
- [`cvm_extrair_codigo()`](https://alexsandroprado.site/mager/reference/cvm_extrair_codigo.md)
  : Extrai uma conta pelo código padronizado da CVM
- [`cvm_extrair_conta()`](https://alexsandroprado.site/mager/reference/cvm_extrair_conta.md)
  : Extrai uma conta pela descrição
- [`cvm_auditar_conta()`](https://alexsandroprado.site/mager/reference/cvm_auditar_conta.md)
  : Mostra as linhas que uma busca por descrição captura

## Arquivos baixados e reprodutibilidade

- [`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md)
  : Pasta onde os arquivos da CVM ficam guardados
- [`cvm_limpar_cache()`](https://alexsandroprado.site/mager/reference/cvm_limpar_cache.md)
  : Remove os arquivos da CVM guardados pelo pacote
- [`cvm_fontes()`](https://alexsandroprado.site/mager/reference/cvm_fontes.md)
  : Arquivos da CVM usados num painel ou resultado
- [`cvm_conferir_fontes()`](https://alexsandroprado.site/mager/reference/cvm_conferir_fontes.md)
  : Confere se os arquivos da CVM são as mesmas versões de uma pesquisa

## Preparação dos dados

- [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  : Prepara as variáveis dos modelos de accruals
- [`gr_preparar_dllp()`](https://alexsandroprado.site/mager/reference/gr_preparar_dllp.md)
  : Prepara as variáveis do modelo de PCLD discricionária
- [`gr_dados_exemplo()`](https://alexsandroprado.site/mager/reference/gr_dados_exemplo.md)
  : Dados simulados no formato do layout

## Accruals discricionários

Modelos da família Jones, controle do desempenho e variáveis
instrumentais.

- [`gr_jones()`](https://alexsandroprado.site/mager/reference/gr_jones.md)
  : Modelo de Jones (1991)
- [`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md)
  : Modelo de Jones Modificado (Dechow, Sloan e Sweeney, 1995)
- [`gr_kothari()`](https://alexsandroprado.site/mager/reference/gr_kothari.md)
  : Modelo de Kothari, Leone e Wasley (2005)
- [`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md)
  : Accruals discricionários pareados pelo desempenho (Kothari, Leone e
  Wasley, 2005)
- [`gr_kang_siva()`](https://alexsandroprado.site/mager/reference/gr_kang_siva.md)
  : Modelo de Kang e Sivaramakrishnan (1995) por variáveis instrumentais
- [`gr_paulo()`](https://alexsandroprado.site/mager/reference/gr_paulo.md)
  : Modelo de Paulo (2007)

## Fluxo de caixa e reversão dos accruals

Modelos que controlam o fluxo de caixa operacional, a assimetria no
reconhecimento de perdas e a reversão dos accruals.

- [`gr_kasznik()`](https://alexsandroprado.site/mager/reference/gr_kasznik.md)
  : Modelo de Kasznik (1999)
- [`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md) :
  Modelo de Pae (2005)
- [`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md)
  : Modelo de Ball e Shivakumar (2006)
- [`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md)
  : Modelo de Dechow, Hutton, Kim e Sloan (2012)

## Qualidade dos accruals e suavização

- [`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md)
  : Modelo de Dechow e Dichev (2002)
- [`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md)
  : Modelo de McNichols (2002)
- [`gr_qualidade_accruals()`](https://alexsandroprado.site/mager/reference/gr_qualidade_accruals.md)
  : Qualidade dos accruals (Dechow e Dichev, 2002)
- [`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md)
  : Medidas de suavização e de discricionariedade de Leuz, Nanda e
  Wysocki (2003)

## Atividades reais e instituições financeiras

- [`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md)
  : Atividades reais anormais (Roychowdhury, 2006)
- [`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md)
  : Modelo de provisão discricionária para créditos de liquidação
  duvidosa

## Estimação, testes e resultados

- [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
  : Estima todos os modelos de accruals discricionários
- [`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md)
  : Tabela dos modelos com erros-padrão agrupados por firma
- [`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md)
  : Testes de especificação e de poder dos modelos de accruals
- [`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
  : Grava os resultados em Excel
- [`gr_salvar_duckdb()`](https://alexsandroprado.site/mager/reference/gr_salvar_duckdb.md)
  : Grava painéis e resultados num banco DuckDB
- [`gr_metodologia()`](https://alexsandroprado.site/mager/reference/gr_metodologia.md)
  : Abre ou exporta o documento de metodologia

## Análise dos resultados

Descontinuidade em torno de zero, teste de reversão dos accruals,
estatísticas descritivas, comparações e gráficos.

- [`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md)
  : Descontinuidade na distribuição dos lucros
- [`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md)
  : Teste de reversão dos accruals (Dechow, Hutton, Kim e Sloan, 2012)
- [`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
  : Estatísticas descritivas, correlações e comparação de grupos
- [`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
  : Gráficos das medidas de gerenciamento de resultados

## Dados de outras fontes

Layout de planilha para estimar os modelos com dados que não vêm da CVM.

- [`gr_layout_modelo()`](https://alexsandroprado.site/mager/reference/gr_layout_modelo.md)
  : Gera o layout de planilha para estimar os modelos
- [`gr_layout_ler()`](https://alexsandroprado.site/mager/reference/gr_layout_ler.md)
  : Lê e valida uma aba do layout preenchido
- [`gr_layout_estimar()`](https://alexsandroprado.site/mager/reference/gr_layout_estimar.md)
  : Estima todos os modelos a partir do layout preenchido
- [`cvm_exportar_layout()`](https://alexsandroprado.site/mager/reference/cvm_exportar_layout.md)
  : Exporta os dados da CVM no formato do layout

## Pacote

- [`MAGER`](https://alexsandroprado.site/mager/reference/MAGER-package.md)
  [`MAGER-package`](https://alexsandroprado.site/mager/reference/MAGER-package.md)
  : MAGER: Mensuração e Análise do Gerenciamento de Resultados
