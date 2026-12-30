# MAGER: Mensuração e Análise do Gerenciamento de Resultados

## Detalhes

O MAGER (Mensuração e Análise do Gerenciamento de Resultados) estima os
principais modelos de gerenciamento de resultados com os dados abertos
da CVM ou com dados de outras fontes inseridos por um layout de
planilha. O pacote tem quatro grupos de funções.

**Dados da CVM** (prefixo `cvm_`):
[`cvm_baixar_dfp()`](https://alexsandroprado.site/mager/reference/cvm_baixar_dfp.md),
[`cvm_baixar_cadastro()`](https://alexsandroprado.site/mager/reference/cvm_baixar_cadastro.md),
[`cvm_ler_cadastro()`](https://alexsandroprado.site/mager/reference/cvm_ler_cadastro.md),
[`cvm_ler_demonstracao()`](https://alexsandroprado.site/mager/reference/cvm_ler_demonstracao.md),
[`cvm_extrair_codigo()`](https://alexsandroprado.site/mager/reference/cvm_extrair_codigo.md),
[`cvm_extrair_conta()`](https://alexsandroprado.site/mager/reference/cvm_extrair_conta.md),
[`cvm_auditar_conta()`](https://alexsandroprado.site/mager/reference/cvm_auditar_conta.md),
[`cvm_painel()`](https://alexsandroprado.site/mager/reference/cvm_painel.md),
[`cvm_painel_financeiras()`](https://alexsandroprado.site/mager/reference/cvm_painel_financeiras.md)
e
[`cvm_exportar_layout()`](https://alexsandroprado.site/mager/reference/cvm_exportar_layout.md).

**Modelos** (prefixo `gr_`):
[`gr_preparar()`](https://alexsandroprado.site/mager/reference/gr_preparar.md),
[`gr_jones()`](https://alexsandroprado.site/mager/reference/gr_jones.md),
[`gr_jones_modificado()`](https://alexsandroprado.site/mager/reference/gr_jones_modificado.md),
[`gr_kothari()`](https://alexsandroprado.site/mager/reference/gr_kothari.md),
[`gr_pareamento_desempenho()`](https://alexsandroprado.site/mager/reference/gr_pareamento_desempenho.md),
[`gr_kang_siva()`](https://alexsandroprado.site/mager/reference/gr_kang_siva.md),
[`gr_kasznik()`](https://alexsandroprado.site/mager/reference/gr_kasznik.md),
[`gr_pae()`](https://alexsandroprado.site/mager/reference/gr_pae.md),
[`gr_ball_shivakumar()`](https://alexsandroprado.site/mager/reference/gr_ball_shivakumar.md),
[`gr_dechow_reversao()`](https://alexsandroprado.site/mager/reference/gr_dechow_reversao.md),
[`gr_dechow_dichev()`](https://alexsandroprado.site/mager/reference/gr_dechow_dichev.md),
[`gr_qualidade_accruals()`](https://alexsandroprado.site/mager/reference/gr_qualidade_accruals.md),
[`gr_mcnichols()`](https://alexsandroprado.site/mager/reference/gr_mcnichols.md),
[`gr_roychowdhury()`](https://alexsandroprado.site/mager/reference/gr_roychowdhury.md),
[`gr_paulo()`](https://alexsandroprado.site/mager/reference/gr_paulo.md),
[`gr_suavizacao()`](https://alexsandroprado.site/mager/reference/gr_suavizacao.md),
[`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md),
[`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md)
(testes de especificação e de poder),
[`gr_preparar_dllp()`](https://alexsandroprado.site/mager/reference/gr_preparar_dllp.md),
[`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md) e
[`gr_tabela()`](https://alexsandroprado.site/mager/reference/gr_tabela.md).

**Análise dos resultados**:
[`gr_descontinuidade()`](https://alexsandroprado.site/mager/reference/gr_descontinuidade.md)
testa o salto da distribuição dos lucros em torno de zero,
[`gr_teste_reversao()`](https://alexsandroprado.site/mager/reference/gr_teste_reversao.md)
testa o gerenciamento em anos de interesse pela reversão dos accruals
(Dechow et al., 2012),
[`gr_descritiva()`](https://alexsandroprado.site/mager/reference/gr_descritiva.md)
resume, correlaciona e compara as medidas entre grupos e
[`gr_grafico()`](https://alexsandroprado.site/mager/reference/gr_grafico.md)
faz os gráficos, inclusive os da qualidade dos accruals e dos testes de
especificação e de poder, com notas de interpretação.

**Layout de planilha**:
[`gr_layout_modelo()`](https://alexsandroprado.site/mager/reference/gr_layout_modelo.md)
gera a planilha a ser preenchida,
[`gr_layout_ler()`](https://alexsandroprado.site/mager/reference/gr_layout_ler.md)
lê e valida a planilha preenchida,
[`gr_layout_estimar()`](https://alexsandroprado.site/mager/reference/gr_layout_estimar.md)
estima todos os modelos a partir dela e
[`gr_exportar_resultados()`](https://alexsandroprado.site/mager/reference/gr_exportar_resultados.md)
grava os resultados em Excel.

**Outros**:
[`gr_dados_exemplo()`](https://alexsandroprado.site/mager/reference/gr_dados_exemplo.md)
gera dados simulados para testes e exemplos,
[`gr_salvar_duckdb()`](https://alexsandroprado.site/mager/reference/gr_salvar_duckdb.md)
grava painéis e resultados num banco DuckDB e
[`cvm_pasta_cache()`](https://alexsandroprado.site/mager/reference/cvm_pasta_cache.md)
indica a pasta dos arquivos baixados.

**Metodologia**: a vinheta
[`vignette("metodologia", package = "MAGER")`](https://alexsandroprado.site/mager/articles/metodologia.md)
descreve todos os procedimentos, com equações, critérios de amostra,
resultados de referência e referências (ABNT).
[`gr_metodologia()`](https://alexsandroprado.site/mager/reference/gr_metodologia.md)
abre a vinheta ou gera uma versão editável em Word.

## Gerenciamento de resultados

Gerenciamento de resultados é o uso do julgamento gerencial na
elaboração das demonstrações contábeis e na estruturação de transações
para alterar os relatórios financeiros, seja para enganar usuários sobre
o desempenho econômico da empresa, seja para influenciar resultados
contratuais que dependem de números contábeis (Healy e Wahlen, 1999). A
literatura empírica mede o fenômeno pelos accruals discricionários: a
parcela dos accruals que não é explicada pelos determinantes econômicos
"normais" estimados por um modelo de expectativa. O resíduo desse modelo
é a proxy de discricionariedade.

## Referências

Healy, P. M., & Wahlen, J. M. (1999). A review of the earnings
management literature and its implications for standard setting.
*Accounting Horizons*, 13(4), 365-383.

Martinez, A. L. (2001). *Gerenciamento dos resultados contábeis: estudo
empírico das companhias abertas brasileiras*. Tese (Doutorado), FEA/USP.

Paulo, E. (2007). *Manipulação das informações contábeis: uma análise
teórica e empírica sobre os modelos operacionais de detecção de
gerenciamento de resultados*. Tese (Doutorado), FEA/USP.

## Veja também

Useful links:

- <https://alexsandroprado.site/mager/>

- <https://github.com/alexsandroprado/mager>

- Report bugs at <https://github.com/alexsandroprado/mager/issues>

## Autor

**Maintainer**: Alexsandro Prado <alexsandro.prado@ufersa.edu.br>
([ORCID](https://orcid.org/0000-0002-7072-3621)) \[copyright holder\]
