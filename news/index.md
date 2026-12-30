# Changelog

## MAGER 0.1.0

Primeira versão.

### Dados da CVM

- [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
  e
  [`cvm_painel_financeiras()`](https://alexsandroprado.site/mager/reference/cvm_painel_financeiras.md)
  baixam as Demonstrações Financeiras Padronizadas (DFP) da CVM e montam
  painéis firma-ano de empresas e de instituições financeiras, com
  correção da escala monetária, tratamento de exercícios irregulares e
  de linhas repetidas.
- Com `valores = "reapresentados"`,
  [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md)
  usa os valores reapresentados no comparativo da DFP do ano seguinte,
  em vez dos originais (padrão).
- Firmas-ano com ativo total abaixo de `ativo_minimo` (padrão: R\$
  1.000) são excluídas: são DFPs de preenchimento, com valores
  simbólicos em todas as contas, que dominariam as regressões estimadas
  sem winsorização.
- Leitura e auditoria das contas:
  [`cvm_ler_demonstracao()`](https://alexsandroprado.site/mager/reference/cvm_ler_demonstracao.md),
  [`cvm_extrair_codigo()`](https://alexsandroprado.site/mager/reference/cvm_extrair_codigo.md),
  [`cvm_extrair_conta()`](https://alexsandroprado.site/mager/reference/cvm_extrair_conta.md)
  e
  [`cvm_auditar_conta()`](https://alexsandroprado.site/mager/reference/cvm_auditar_conta.md).
- [`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md)
  indica onde os arquivos baixados ficam guardados, e
  [`cvm_limpar_cache()`](https://alexsandroprado.site/mager/reference/cvm_limpar_cache.md)
  apaga-os (todos ou de anos escolhidos), mostrando o espaço liberado.

### Modelos

- Accruals discricionários: Jones, Jones Modificado, Kothari, Leone e
  Wasley, Kang e Sivaramakrishnan, Dechow e Dichev, McNichols e Paulo
  (2007); atividades reais anormais de Roychowdhury (2006); provisão
  discricionária de instituições financeiras
  ([`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md)).
- Modelos que controlam o fluxo de caixa operacional:
  [`gr_kasznik()`](https://alexsandroprado.site/mager/reference/gr_kasznik.md)
  (Kasznik, 1999),
  [`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md)
  (Pae, 2005) e
  [`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md)
  (Ball e Shivakumar, 2006, com o reconhecimento assimétrico de perdas).
- Reversão dos accruals (Dechow, Hutton, Kim e Sloan, 2012):
  [`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md),
  o Jones Modificado com os accruals de t-1, e
  [`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md),
  o teste com as indicadoras do ano de interesse e dos anos de reversão.
- [`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md):
  accruals discricionários pareados pela firma do mesmo setor-ano com o
  ROA mais próximo (Kothari, Leone e Wasley, 2005).
- [`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md)
  traz, além de `rem`, as medidas agregadas `rem_cfo_desp` (Cohen e
  Zarowin, 2010) e `rem_padronizado`, a soma dos três componentes
  padronizados (Cohen, Dey e Lys, 2008).
- [`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md):
  medidas de suavização e de discricionariedade de Leuz, Nanda e Wysocki
  (2003), por firma (também em janelas móveis) ou por grupo, com a
  medida agregada.
- [`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
  estima todos os modelos (inclusive o Jones Modificado pareado e as
  medidas de suavização), e
  [`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md)
  gera a tabela de coeficientes, com erros-padrão agrupados por firma e
  correção para amostras pequenas (HC1); com `modelos`, a tabela mostra
  só os modelos escolhidos.
- [`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md):
  testes de especificação e de poder dos modelos (Dechow, Sloan e
  Sweeney, 1995; Kothari, Leone e Wasley, 2005), inclusive dos novos
  modelos e da medida pareada.

### Dados de outras fontes e exportação

- Layout de planilha para dados de outras fontes
  ([`gr_layout_modelo()`](https://alexsandroprado.site/mager/reference/gr_layout_modelo.md)
  e
  [`gr_layout_estimar()`](https://alexsandroprado.site/mager/reference/gr_layout_estimar.md));
  [`cvm_exportar_layout()`](https://alexsandroprado.site/mager/reference/cvm_exportar_layout.md)
  grava os dados da CVM nesse formato, com as mesmas opções de
  [`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md).
- [`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
  grava os resultados em Excel, e
  [`gr_salvar_duckdb()`](https://alexsandroprado.site/mager/reference/gr_salvar_duckdb.md),
  em um banco DuckDB.

### Reprodutibilidade

- Cada download fica anotado em `MAGER_downloads.csv`, e painéis e
  resultados guardam os arquivos da CVM usados, com a data do download e
  o MD5 de cada um
  ([`cvm_fontes()`](https://alexsandroprado.site/mager/reference/cvm_fontes.md)
  e aba `fontes_cvm` das planilhas exportadas).
  [`cvm_conferir_fontes()`](https://alexsandroprado.site/mager/reference/cvm_conferir_fontes.md)
  verifica se os arquivos de uma pasta são as mesmas versões usadas numa
  pesquisa.

### Documentação

- Análise dos resultados:
  [`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md)
  testa o salto da distribuição dos lucros em torno de zero (Burgstahler
  e Dichev, 1997), com a sensibilidade à largura dos intervalos;
  [`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
  traz estatísticas descritivas e correlações das medidas, no total ou
  por setor, ano ou outro grupo, e compara dois grupos com erros-padrão
  agrupados por firma;
  [`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
  faz o histograma, a evolução das medidas, a comparação entre grupos, o
  perfil de uma firma em relação ao setor, a qualidade dos accruals e os
  testes de especificação e de poder dos modelos, com uma nota de
  interpretação calculada com os resultados (`interpretar = FALSE` a
  retira).
- [`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md)
  calcula também a variação do lucro (`dlucro_esc`), usada no teste de
  descontinuidade.
- Metodologia em vinheta
  ([`gr_metodologia()`](https://alexsandroprado.site/mager/reference/gr_metodologia.md),
  também em Word), com a comparação dos resultados do pacote com três
  artigos publicados (Viana e Lourenço, 2022; Dias et al., 2023;
  Medeiros et al., 2019); o script da comparação está em
  `data-raw/validacao-artigos.R`.
- Arquivos de citação (`citation("MAGER")` e `CITATION.cff`).
- Hexsticker no padrão do tidyverse, desenhado com dados reais da CVM: a
  lupa sobre as pilhas de moedas do ROA mostra o salto logo acima de
  zero (Burgstahler e Dichev, 1997). Usa as cores do ContabiliDados, e o
  código que o reproduz está em `data-raw/hex-sticker.R`.
- Checagem automática do pacote em Windows, macOS e Linux (GitHub
  Actions).
