colunas_obrigatorias_empresas <- c("firma", "ano", "setor", "ativo_total", "contas_receber",
                                   "imobilizado", "receita", "lucro_liquido", "cfo")
colunas_dd <- c("ativo_circulante", "caixa", "aplicacoes_cp", "passivo_circulante", "emprestimos_cp")
colunas_paulo <- c("estoques", "intangivel", "custo_vendas", "despesas_vendas",
                   "despesas_administrativas")
# Contas que podem não existir na firma (empresa de serviços sem estoques,
# por exemplo): vazias em todos os anos da firma valem zero.
colunas_zero_firma <- c("estoques", "intangivel", "despesas_vendas", "despesas_administrativas")

# Trata as colunas de Roychowdhury e Paulo: cria como NA as ausentes (uma
# das duas despesas ausente, com a outra presente, vale zero), avisa o que
# deixa de ser estimado e zera, por firma, as contas vazias em todos os anos.
preparar_colunas_paulo <- function(dados) {
  ausentes <- setdiff(colunas_paulo, names(dados))
  desp <- c("despesas_vendas", "despesas_administrativas")
  if (length(intersect(ausentes, desp)) == 1) {
    v <- intersect(ausentes, desp)
    message("Sem a coluna ", v, ": tratada como zero (as despesas ficam na outra coluna).")
    dados[[v]] <- 0
    ausentes <- setdiff(ausentes, v)
  }
  if (length(ausentes) > 0) {
    sem <- c(if (any(c("estoques", "custo_vendas") %in% ausentes))
               "a produ\u00E7\u00E3o anormal de Roychowdhury",
             if (all(desp %in% ausentes)) "as despesas anormais de Roychowdhury",
             "o modelo de Paulo")
    message("Sem as colunas ", paste(ausentes, collapse = ", "), ": ficam sem estimativa ",
            paste(sem, collapse = ", "), ".")
    for (v in ausentes) dados[[v]] <- NA_real_
  }
  zerar <- setdiff(colunas_zero_firma, ausentes)
  dados %>%
    mutate(across(dplyr::all_of(colunas_paulo), as.numeric)) %>%
    group_by(firma) %>%
    mutate(across(dplyr::all_of(zerar), ~ if (all(is.na(.x))) 0 else .x)) %>%
    ungroup()
}

#' Prepara as variáveis dos modelos de accruals
#'
#' Recebe um painel firma-ano com as contas em valores (o formato de
#' [cvm_painel()] ou do layout de [gr_layout_modelo()]) e calcula as
#' variáveis de todos os modelos.
#'
#' @section Variáveis calculadas:
#' Accruals totais pela abordagem do fluxo de caixa (Hribar e Collins,
#' 2002): `ta = lucro_liquido - cfo`. Variáveis de fluxo são divididas pelo
#' ativo total de t-1 (Jones, 1991), para reduzir a heterocedasticidade
#' ligada ao porte: `ta_esc`, `drec_esc` (ΔReceita), `dcr_esc` (ΔContas a
#' Receber), `ppe_esc` (Imobilizado), `cfo_esc` e `roa`. O termo `inv_at1` é
#' 1/Ativo(t-1) com o ativo em milhões da unidade dos dados (R$ milhões com
#' os dados da CVM, que estão em reais), para evitar problemas numéricos; a
#' unidade só reescala o coeficiente desse termo e não altera os resíduos.
#'
#' A variação do lucro sobre o ativo de t-1 (`dlucro_esc`) não entra nos
#' modelos: serve para [gr_descontinuidade()].
#'
#' Para Dechow-Dichev e McNichols, os accruals de capital de giro são
#' calculados pela abordagem do balanço, como em Francis et al. (2005): ΔWC =
#' (ΔAtivo Circulante - ΔCaixa e Aplicações) - (ΔPassivo Circulante -
#' ΔEmpréstimos CP). As aplicações financeiras de curto prazo entram como
#' caixa, pois a variável de caixa dessa abordagem abrange os investimentos
#' de curto prazo. Todas as variáveis
#' desses modelos (`wca_dd`, `cfo_tm1_dd`, `cfo_t_dd`, `cfo_tp1_dd`,
#' `drec_dd`, `ppe_dd`) são divididas pelo ativo médio de t.
#'
#' Para Roychowdhury (2006) e Paulo (2007), divididas pelo ativo total de
#' t-1: receita (`rec_esc`), receita de t-1 (`rec_t1_esc`), variação da
#' receita de t-2 para t-1 (`drec_t1_esc`), intangível (`int_esc`), custos de
#' produção (`prod_esc`, custo dos produtos vendidos mais a variação dos
#' estoques), despesas com vendas, gerais e administrativas (`desp_esc`) e o
#' quadrado do ROA (`roa2`). As variáveis defasadas do modelo de Paulo são
#' divididas pelo ativo total de t-2: variação do lucro de t-2 para t-1
#' (`dlucro_t1`), CFO de t-1 (`cfo_t1_esc`) e accruals totais de t-1
#' (`ta_t1_esc`); `d_dlucro_t1` vale 1 quando `dlucro_t1` é negativo, e
#' `dlucro_x_d` é o produto das duas; o quadrado do ROA é o quadrado do lucro
#' dividido pelo ativo de t-1. Custos e despesas entram em valor absoluto
#' (vale o sinal da DRE ou valores positivos). Estoques, intangível e
#' despesas vazios em todos os anos de uma firma são tratados como zero (a
#' firma não tem a conta); vazios só em parte dos anos, como ausentes.
#'
#' Para os modelos de Kasznik (1999), Pae (2005), Ball e Shivakumar (2006) e
#' Dechow et al. (2012), divididas pelo ativo total de t-1: variação da
#' receita menos variação das contas a receber (`drec_dcr_esc`), variação do CFO
#' (`dcfo_esc`), CFO de t-1 (`cfo_tm1_esc`) e accruals totais de t-1
#' (`ta_tm1_esc`); `d_cfo_neg` vale 1 quando o CFO de t é negativo, e
#' `cfo_x_dneg` é o produto de `cfo_esc` por `d_cfo_neg`. No modelo de
#' Dechow et al. (2012), os accruals de t-1 são divididos pelo ativo de t-2
#' (`ta_t1_esc`), como no modelo de Paulo. As medidas de suavização de Leuz,
#' Nanda e Wysocki (2003) usam a variação dos accruals totais sobre o ativo
#' de t-1 (`dta_esc`).
#'
#' Defasagens só são aceitas entre anos consecutivos e, se houver a coluna
#' `fonte`, entre demonstrações da mesma origem (consolidado ou individual).
#'
#' @param dados Painel firma-ano. Colunas obrigatórias: `firma`, `ano`,
#'   `setor`, `ativo_total`, `contas_receber`, `imobilizado`, `receita`,
#'   `lucro_liquido`, `cfo`. Para Dechow-Dichev e McNichols também:
#'   `ativo_circulante`, `caixa`, `passivo_circulante`, `emprestimos_cp` e,
#'   se houver, `aplicacoes_cp` (ausente é tratado como zero). Para
#'   Roychowdhury e Paulo também: `estoques` (circulante e longo prazo),
#'   `custo_vendas` e ao menos uma de `despesas_vendas` e
#'   `despesas_administrativas` (a ausente vale zero); para Paulo, também
#'   `intangivel`. Opcionais: `fonte`, `eh_financeira`.
#' @param exigir_receita_positiva Se `TRUE` (padrão), mantém só firmas-ano
#'   com receita positiva em t e t-1. Os modelos da família Jones explicam os
#'   accruals pela receita; firmas inativas ou pré-operacionais geram razões
#'   extremas e não têm "accruals normais" a modelar.
#' @param winsorizar Proporção para winsorização em cada cauda (padrão 0,01);
#'   use 0 para não winsorizar.
#' @param excluir_financeiras Se `TRUE` e houver a coluna `eh_financeira`,
#'   exclui as instituições financeiras.
#' @return Tibble com as variáveis dos modelos.
#' @references
#' Hribar, P., & Collins, D. W. (2002). Errors in estimating accruals:
#' Implications for empirical research. *Journal of Accounting Research*,
#' 40(1), 105-134.
#'
#' Roychowdhury, S. (2006). Earnings management through real activities
#' manipulation. *Journal of Accounting and Economics*, 42(3), 335-370.
#' @export
#' @examples
#' dados <- gr_dados_exemplo()
#' prep <- gr_preparar(dados)
gr_preparar <- function(dados, exigir_receita_positiva = TRUE, winsorizar = 0.01,
                        excluir_financeiras = TRUE) {
  exigir_colunas(dados, colunas_obrigatorias_empresas, "gr_preparar()")
  fontes <- cvm_fontes(dados)
  dados <- tibble::as_tibble(dados)
  if (excluir_financeiras && "eh_financeira" %in% names(dados)) {
    dados <- dados %>% filter(!dplyr::coalesce(as.logical(eh_financeira), FALSE))
  }
  faltam_dd <- setdiff(setdiff(colunas_dd, "aplicacoes_cp"), names(dados))
  if (length(faltam_dd) > 0) {
    message("Sem as colunas ", paste(faltam_dd, collapse = ", "),
            ": Dechow-Dichev e McNichols n\u00E3o ser\u00E3o estimados.")
  }
  for (v in colunas_dd) if (!v %in% names(dados)) dados[[v]] <- NA_real_
  dados <- dados %>%
    mutate(ano = as.integer(ano), setor = as.character(setor),
           across(dplyr::all_of(c(setdiff(colunas_obrigatorias_empresas, c("firma", "ano", "setor")),
                                  colunas_dd)), as.numeric))
  exigir_firma_ano_unico(dados, "gr_preparar()")
  dados <- preparar_colunas_paulo(dados)
  # Sem coluna de origem, a checagem de mesma base nas defasagens é omitida.
  tem_fonte <- "fonte" %in% names(dados)
  if (!tem_fonte) dados$fonte <- "unica"

  dados <- dados %>%
    group_by(firma) %>%
    arrange(ano, .by_group = TRUE) %>%
    mutate(
      ativo_total_t1    = lag_consec(ativo_total, ano, fonte),
      receita_t1        = lag_consec(receita, ano, fonte),
      contas_receber_t1 = lag_consec(contas_receber, ano, fonte),
      delta_receita     = receita - receita_t1,
      delta_cr          = contas_receber - contas_receber_t1,
      ta                = lucro_liquido - cfo,
      dlucro            = lucro_liquido - lag_consec(lucro_liquido, ano, fonte),
      roa               = lucro_liquido / ativo_total_t1,
      roa_t1            = lag_consec(roa, ano, fonte),
      caixa_e_aplic     = caixa + dplyr::coalesce(aplicacoes_cp, 0),
      delta_wc = (ativo_circulante - lag_consec(ativo_circulante, ano, fonte)) -
                 (caixa_e_aplic - lag_consec(caixa_e_aplic, ano, fonte)) -
                 ((passivo_circulante - lag_consec(passivo_circulante, ano, fonte)) -
                  (emprestimos_cp - lag_consec(emprestimos_cp, ano, fonte))),
      ativo_medio = (ativo_total + ativo_total_t1) / 2,
      cfo_tm1     = lag_consec(cfo, ano, fonte),
      cfo_tp1     = lead_consec(cfo, ano, fonte),
      # Roychowdhury (2006) e Paulo (2007). As defasagens de razões (lucro,
      # CFO e accruals de t-1 sobre o ativo de t-2) usam lag_consec() sobre a
      # razão do ano anterior, que já exige t-2 consecutivo e da mesma origem.
      receita_t2  = lag_consec(receita_t1, ano, fonte),
      prod        = abs(custo_vendas) + (estoques - lag_consec(estoques, ano, fonte)),
      desp        = abs(despesas_vendas) + abs(despesas_administrativas),
      dlucro_t1   = lag_consec((lucro_liquido - lag_consec(lucro_liquido, ano, fonte)) / ativo_total_t1,
                               ano, fonte),
      cfo_t1_esc  = lag_consec(cfo / ativo_total_t1, ano, fonte),
      ta_t1_esc   = lag_consec(ta / ativo_total_t1, ano, fonte),
      # Kasznik (1999), Pae (2005) e Leuz et al. (2003): valores de t-1
      # divididos pelo ativo de t-1.
      ta_tm1      = lag_consec(ta, ano, fonte)
    ) %>%
    ungroup() %>%
    filter(!is.na(ativo_total_t1), ativo_total_t1 > 0, !is.na(ta), !is.na(delta_receita),
           !exigir_receita_positiva | (receita > 0 & receita_t1 > 0)) %>%
    mutate(
      ta_esc     = ta / ativo_total_t1,
      dlucro_esc = dlucro / ativo_total_t1,
      inv_at1    = 1 / (ativo_total_t1 / 1e6),
      drec_esc   = delta_receita / ativo_total_t1,
      dcr_esc    = delta_cr / ativo_total_t1,
      ppe_esc    = imobilizado / ativo_total_t1,
      cfo_esc    = cfo / ativo_total_t1,
      wca_dd     = delta_wc / ativo_medio,
      cfo_tm1_dd = cfo_tm1 / ativo_medio,
      cfo_t_dd   = cfo / ativo_medio,
      cfo_tp1_dd = cfo_tp1 / ativo_medio,
      drec_dd    = delta_receita / ativo_medio,
      ppe_dd     = imobilizado / ativo_medio,
      rec_esc     = receita / ativo_total_t1,
      rec_t1_esc  = receita_t1 / ativo_total_t1,
      drec_t1_esc = (receita_t1 - receita_t2) / ativo_total_t1,
      int_esc     = intangivel / ativo_total_t1,
      prod_esc    = prod / ativo_total_t1,
      desp_esc    = desp / ativo_total_t1,
      dcfo_esc    = (cfo - cfo_tm1) / ativo_total_t1,
      cfo_tm1_esc = cfo_tm1 / ativo_total_t1,
      ta_tm1_esc  = ta_tm1 / ativo_total_t1,
      dta_esc     = (ta - ta_tm1) / ativo_total_t1,
      # As dummies vêm do sinal antes da winsorização.
      d_dlucro_t1 = as.numeric(dlucro_t1 < 0),
      d_cfo_neg   = as.numeric(cfo < 0)
    )
  vars_wins <- c("ta_esc", "inv_at1", "drec_esc", "dcr_esc", "ppe_esc", "roa", "roa_t1", "cfo_esc",
                 "wca_dd", "cfo_tm1_dd", "cfo_t_dd", "cfo_tp1_dd", "drec_dd", "ppe_dd",
                 "rec_esc", "rec_t1_esc", "drec_t1_esc", "int_esc", "prod_esc", "desp_esc",
                 "dlucro_t1", "dlucro_esc", "cfo_t1_esc", "ta_t1_esc",
                 "dcfo_esc", "cfo_tm1_esc", "ta_tm1_esc", "dta_esc")
  dados <- dados %>%
    mutate(across(dplyr::all_of(vars_wins), ~ winsorizar(.x, winsorizar)),
           roa2       = roa^2,
           dlucro_x_d = dlucro_t1 * d_dlucro_t1,
           # Diferença dos valores winsorizados, como no ajuste do Jones
           # Modificado (gr_jones_modificado()).
           drec_dcr_esc = drec_esc - dcr_esc,
           cfo_x_dneg   = cfo_esc * d_cfo_neg)
  if (!tem_fonte) dados$fonte <- NULL
  attr(dados, "gr_preparado") <- TRUE
  attr(dados, "fontes_cvm") <- fontes
  dados
}

#' Prepara as variáveis do modelo de PCLD discricionária
#'
#' Calcula as variáveis do modelo de [gr_dllp()] a partir de um painel de
#' instituições financeiras (formato de [cvm_painel_financeiras()] ou da aba
#' `bancos` do layout).
#'
#' Mantém só instituições com carteira de crédito de pelo menos
#' `carteira_min` do ativo em t e em t-1. A carteira de t-1 é o denominador
#' do modelo; quando a busca por descrição captura uma linha residual em vez
#' da carteira, o denominador quase nulo gera pontos extremos que podem, sozinhos,
#' mudar os resultados.
#'
#' O lucro antes da PCLD é o lucro líquido (depois dos tributos) somado à
#' despesa de PCLD. A literatura costuma usar o lucro antes dos tributos e da
#' provisão; como a PCLD é dedutível, a soma mistura um valor depois dos
#' tributos com outro antes deles, o que pode afetar a magnitude do
#' coeficiente do lucro.
#'
#' Quando o painel tem a coluna `carteira_liquida` (`TRUE` se a carteira está
#' líquida da provisão), a variação da carteira não é calculada no ano em que
#' essa base muda, como já ocorre quando `fonte` muda entre consolidado e
#' individual.
#'
#' @param dados Painel com `firma`, `ano`, `ativo_total`, `carteira_credito`,
#'   `pcld` e `lucro_liquido` (opcionais: `fonte` e `carteira_liquida`).
#' @param pcld_positiva Use `TRUE` se a PCLD estiver como valor positivo de
#'   despesa. Por padrão, segue o sinal da DRE (despesa negativa).
#' @param carteira_min Participação mínima da carteira no ativo (padrão 0,05).
#' @inheritParams gr_preparar
#' @return Tibble com as variáveis do modelo.
#' @export
#' @examples
#' b <- gr_dados_exemplo("bancos")
#' prep <- gr_preparar_dllp(b)
gr_preparar_dllp <- function(dados, pcld_positiva = FALSE, carteira_min = 0.05,
                             winsorizar = 0.01) {
  exigir_colunas(dados, c("firma", "ano", "ativo_total", "carteira_credito", "pcld",
                          "lucro_liquido"), "gr_preparar_dllp()")
  fontes <- cvm_fontes(dados)
  dados <- tibble::as_tibble(dados) %>%
    mutate(ano = as.integer(ano),
           across(c(ativo_total, carteira_credito, pcld, lucro_liquido), as.numeric))
  exigir_firma_ano_unico(dados, "gr_preparar_dllp()")
  tem_fonte <- "fonte" %in% names(dados)
  if (!tem_fonte) dados$fonte <- "unica"
  # Com o sinal da DRE, a despesa é negativa; -pcld preserva o efeito
  # líquido de despesas e reversões. abs() trataria reversões como despesa.
  if (pcld_positiva) dados <- dados %>% mutate(pcld = -pcld)

  # A PCLD de t-1 não entra no modelo: só ativo e carteira são exigidos antes
  # das defasagens. Exigir a PCLD aqui descartaria o ano t sempre que a PCLD
  # de t-1 faltasse, mesmo com a carteira de t-1 disponível.
  # Carteira líquida da provisão num ano e bruta no outro: a variação mistura
  # bases e não é calculada (base desconhecida, NA, não quebra a série).
  tem_base <- "carteira_liquida" %in% names(dados)
  if (!tem_base) dados$carteira_liquida <- NA
  dados$carteira_liquida <- as.logical(dados$carteira_liquida)
  dados <- dados %>%
    filter(!is.na(ativo_total), ativo_total > 0, !is.na(carteira_credito)) %>%
    group_by(firma) %>%
    arrange(ano, .by_group = TRUE) %>%
    mutate(
      muda_base        = dplyr::coalesce(carteira_liquida != dplyr::lag(carteira_liquida), FALSE),
      carteira_t1      = dplyr::if_else(muda_base, NA_real_, lag_consec(carteira_credito, ano, fonte)),
      part_carteira    = carteira_credito / ativo_total,
      part_carteira_t1 = dplyr::if_else(muda_base, NA_real_, lag_consec(part_carteira, ano, fonte)),
      delta_carteira   = carteira_credito - carteira_t1,
      pcld_liquida     = -pcld,
      lucro_antes_pcld = lucro_liquido + pcld_liquida
    ) %>%
    ungroup() %>%
    filter(!is.na(pcld), !is.na(carteira_t1), carteira_t1 > 0,
           part_carteira >= carteira_min, part_carteira_t1 >= carteira_min) %>%
    mutate(
      pcld_esc      = pcld_liquida / carteira_t1,
      dcarteira_esc = delta_carteira / carteira_t1,
      lucropre_esc  = lucro_antes_pcld / carteira_t1
    ) %>%
    mutate(across(c(pcld_esc, dcarteira_esc, lucropre_esc), ~ winsorizar(.x, winsorizar)))
  dados$muda_base <- NULL
  if (!tem_fonte) dados$fonte <- NULL
  if (!tem_base) dados$carteira_liquida <- NULL
  attr(dados, "gr_preparado_dllp") <- TRUE
  attr(dados, "fontes_cvm") <- fontes
  dados
}
