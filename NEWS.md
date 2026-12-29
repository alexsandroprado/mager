# MAGER 0.1.0

Primeira versão.

* Download e organização das Demonstrações Financeiras Padronizadas (DFP) da
  CVM em painel firma-ano (`cvm_painel()` e `cvm_painel_financeiras()`), com
  correção da escala monetária, tratamento de exercícios irregulares e de
  linhas repetidas.
* `cvm_painel(valores = "reapresentados")` usa os valores reapresentados no
  comparativo da DFP do ano seguinte, em vez dos originais (padrão).
* Reprodutibilidade: cada download fica anotado em `MAGER_downloads.csv`, e
  painéis e resultados guardam os arquivos da CVM usados, com a data do
  download e o MD5 de cada um (`cvm_fontes()`, aba `fontes_cvm` de
  `gr_exportar_resultados()` e de `cvm_exportar_layout()`).
  `cvm_conferir_fontes()` verifica se os arquivos de uma pasta são as mesmas
  versões usadas numa pesquisa.
* `cvm_painel()` e `cvm_painel_financeiras()` excluem as firmas-ano com ativo
  total abaixo de `ativo_minimo` (padrão: R$ 1.000), que são DFPs de
  preenchimento com valores simbólicos (por exemplo, R$ 1 em todas as contas).
  Sem winsorização, uma só dessas linhas dominava as regressões, pelo termo
  1/A.
* A vinheta de metodologia compara os resultados do pacote com três artigos
  publicados (Viana e Lourenço, 2022; Dias et al., 2023; Medeiros et al.,
  2019); o script da comparação está em `data-raw/validacao-artigos.R`.
* `cvm_limpar_cache()` apaga os arquivos baixados da CVM (todos ou de anos
  escolhidos) e mostra o espaço liberado.
* `cvm_auditar_conta()` devolve as linhas encontradas (classe
  `cvm_auditoria`), e o resumo das contas mantidas aparece só ao imprimir.
* Checagem automática do pacote em Windows, macOS e Linux (GitHub Actions).
* Erros-padrão agrupados por firma com a mesma correção para amostras
  pequenas (HC1) em todos os modelos agrupados, inclusive no de Kang e
  Sivaramakrishnan.
* Modelos de accruals discricionários: Jones, Jones Modificado, Kothari,
  Leone e Wasley, Kang e Sivaramakrishnan, Dechow e Dichev, McNichols e Paulo
  (2007); atividades reais anormais de Roychowdhury (2006); provisão
  discricionária de instituições financeiras (`gr_dllp()`).
* `gr_estimar_todos()` estima todos os modelos, e `gr_tabela()` gera a tabela
  de coeficientes.
* `gr_testar_modelos()`: testes de especificação e de poder dos modelos
  (Dechow, Sloan e Sweeney, 1995; Kothari, Leone e Wasley, 2005).
* Layout de planilha para dados de outras fontes (`gr_layout_modelo()`,
  `gr_layout_estimar()` e `cvm_exportar_layout()`).
* Metodologia em vinheta (`gr_metodologia()`) e arquivos de citação.
* Hexsticker no padrão do tidyverse, desenhado com dados reais da CVM: a lupa
  sobre as pilhas de moedas do ROA mostra o salto logo acima de zero
  (Burgstahler e Dichev, 1997). O código que o reproduz está em
  `data-raw/hex-sticker.R`.
