# MAGER 0.1.0

Primeira versão.

* Download e organização das Demonstrações Financeiras Padronizadas (DFP) da
  CVM em painel firma-ano (`cvm_painel()` e `cvm_painel_financeiras()`), com
  correção da escala monetária, tratamento de exercícios irregulares e de
  linhas repetidas.
* `cvm_painel(valores = "reapresentados")` usa os valores reapresentados no
  comparativo da DFP do ano seguinte, em vez dos originais (padrão).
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
