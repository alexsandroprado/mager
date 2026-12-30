#' MAGER: Mensuração e Análise do Gerenciamento de Resultados
#'
#' \if{html}{\figure{logo.png}{options: style='float: right' alt='Logotipo do MAGER' width='120'}}
#'
#' O MAGER (Mensuração e Análise do Gerenciamento de Resultados) estima os
#' principais modelos de gerenciamento de resultados com os dados abertos da
#' CVM ou com dados de outras fontes inseridos por um layout de planilha. O
#' pacote tem quatro grupos de funções.
#'
#' **Dados da CVM** (prefixo `cvm_`): [cvm_baixar_dfp()], [cvm_baixar_cadastro()],
#' [cvm_ler_cadastro()], [cvm_ler_demonstracao()], [cvm_extrair_codigo()],
#' [cvm_extrair_conta()], [cvm_auditar_conta()], [cvm_painel()],
#' [cvm_painel_financeiras()] e [cvm_exportar_layout()].
#'
#' **Modelos** (prefixo `gr_`): [gr_preparar()], [gr_jones()],
#' [gr_jones_modificado()], [gr_kothari()], [gr_pareamento_desempenho()],
#' [gr_kang_siva()], [gr_kasznik()], [gr_pae()], [gr_ball_shivakumar()],
#' [gr_dechow_reversao()], [gr_dechow_dichev()], [gr_qualidade_accruals()],
#' [gr_mcnichols()], [gr_roychowdhury()], [gr_paulo()], [gr_suavizacao()],
#' [gr_estimar_todos()], [gr_testar_modelos()] (testes de especificação e de
#' poder), [gr_preparar_dllp()], [gr_dllp()] e [gr_tabela()].
#'
#' **Análise dos resultados**: [gr_descontinuidade()] testa o salto da
#' distribuição dos lucros em torno de zero, [gr_teste_reversao()] testa o
#' gerenciamento em anos de interesse pela reversão dos accruals (Dechow et
#' al., 2012), [gr_descritiva()] resume,
#' correlaciona e compara as medidas entre grupos e [gr_grafico()] faz os
#' gráficos, inclusive os da qualidade dos accruals e dos testes de
#' especificação e de poder, com notas de interpretação.
#'
#' **Layout de planilha**: [gr_layout_modelo()] gera a planilha a ser
#' preenchida, [gr_layout_ler()] lê e valida a planilha preenchida,
#' [gr_layout_estimar()] estima todos os modelos a partir dela e
#' [gr_exportar_resultados()] grava os resultados em Excel.
#'
#' **Outros**: [gr_dados_exemplo()] gera dados simulados para testes e
#' exemplos, [gr_salvar_duckdb()] grava painéis e resultados num banco
#' DuckDB e [cvm_pasta_cache()] indica a pasta dos arquivos baixados.
#'
#' **Metodologia**: a vinheta `vignette("metodologia", package = "MAGER")`
#' descreve todos os procedimentos, com equações, critérios de amostra,
#' resultados de referência e referências (ABNT). [gr_metodologia()] abre a
#' vinheta ou gera uma versão editável em Word.
#'
#' @section Gerenciamento de resultados:
#' Gerenciamento de resultados é o uso do julgamento gerencial na elaboração
#' das demonstrações contábeis e na estruturação de transações para alterar os
#' relatórios financeiros, seja para enganar usuários sobre o desempenho
#' econômico da empresa, seja para influenciar resultados contratuais que
#' dependem de números contábeis (Healy e Wahlen, 1999). A literatura empírica
#' mede o fenômeno pelos accruals discricionários: a parcela dos accruals que
#' não é explicada pelos determinantes econômicos "normais" estimados por um
#' modelo de expectativa. O resíduo desse modelo é a proxy de
#' discricionariedade.
#'
#' @references
#' Healy, P. M., & Wahlen, J. M. (1999). A review of the earnings management
#' literature and its implications for standard setting. *Accounting
#' Horizons*, 13(4), 365-383.
#'
#' Martinez, A. L. (2001). *Gerenciamento dos resultados contábeis: estudo
#' empírico das companhias abertas brasileiras*. Tese (Doutorado), FEA/USP.
#'
#' Paulo, E. (2007). *Manipulação das informações contábeis: uma análise
#' teórica e empírica sobre os modelos operacionais de detecção de
#' gerenciamento de resultados*. Tese (Doutorado), FEA/USP.
#'
#' @import dplyr
#' @importFrom rlang .data := !!
#' @keywords internal
"_PACKAGE"

# Colunas usadas com avaliação não padrão (evita NOTEs do R CMD check)
utils::globalVariables(c(
  ".", "ano", "ano_ref", "aplicacoes_cp", "ativo_circulante", "ativo_medio", "ativo_total",
  "ativo_total_t1", "ajuste_escala", "ajuste_doc", "ano_documento", "baixado_em", "conferido_em", "tamanho_bytes", "md5_registrado", "caixa", "caixa_e_aplic", "carteira_credito",
  "carteira_t1", "categ_reg", "cd_conta", "cd_cvm", "cfo", "cfo_esc",
  "cfo_t_dd", "cfo_tm1", "cfo_tm1_dd", "cfo_tp1", "cfo_tp1_dd",
  "contas_receber", "contas_receber_t1", "da_jones", "da_jones_mod",
  "da_kothari", "da_ks_iv", "da_mcnichols", "dcarteira_esc", "dcr_esc",
  "delta_carteira", "delta_cr", "delta_receita", "delta_wc", "denom_cia",
  "aceito", "anterior", "cragg_donald", "dias_exercicio", "dllp", "fim", "intervalo_balanco", "carteira_liquida", "muda_base", "ativo_comparativo", "dt_comparativo", "fonte_comparativo", "escala_mil", "fonte_prox", "ativo_prox", "fonte_pen", "escala_moeda", "..id", "comp_prox", "ano_prox", "liga", "passo", "segmento", "nivel", "ajuste", "dt_pen", "cd_filha", "vl_filha", "provisao", "bruta", "liquida", "drec_dd", "drec_esc", "ds_conta", "dt_fim_exerc", "dt_refer",
  "dt_ini_exerc", "dt_ini_sit", "eh_financeira", "emprestimos_cp",
  "escala_moeda", "firma", "fonte", "imobilizado", "inv_at1",
  "lucro_antes_pcld", "lucro_liquido", "lucropre_esc", "n_obs", "nome",
  "ordem_exerc", "part_carteira", "part_carteira_t1", "passivo_circulante",
  "pcld", "pcld_esc", "pcld_liquida", "plano_financeiro", "ppe_dd", "ppe_esc",
  "ppe_esc_t1", "razao_cr_receita", "rec_prevista_esc", "rec_prevista_esc_t1",
  "receita", "receita_t1", "residuo", "residuo_dd", "roa", "setor", "setor_ativ",
  "setor_atividade", "setor_cadastro", "sit", "ta", "ta_esc", "valor",
  "versao", "versao_max", "vl_conta", "wca_dd",
  "estoques", "intangivel", "custo_vendas", "despesas_vendas", "despesas_administrativas",
  "ab_prod", "ab_desp", "ab_cfo", "rem", "da_paulo", "ta_esc", "ta_t1_esc", "cfo_t1_esc",
  "dlucro_t1", "d_dlucro_t1", "receita_t2", "prod", "desp", "rec_esc",
  "rec_t1_esc", "drec_t1_esc", "int_esc", "prod_esc", "desp_esc", "roa2", "dlucro_x_d",
  "dlucro", "dlucro_esc", "q_roa", "q_cresc", "q_cfo", "q_tam", "ativo_total_t1", "cfo_esc",
  "ta_tm1", "dcfo_esc", "cfo_tm1_esc", "ta_tm1_esc", "dta_esc", "d_cfo_neg", "drec_dcr_esc",
  "cfo_x_dneg", "da_kasznik", "da_pae", "da_ball_shivakumar", "da_dhks", "da_pareado",
  "firma_par", "dif_roa", "valor_da", "rem_cfo_desp", "rem_padronizado", "em1", "em2", "em3",
  "em4", "n_firmas"
))
