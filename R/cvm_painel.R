colunas_empresas <- c("ativo_total", "ativo_circulante", "caixa", "aplicacoes_cp",
                      "contas_receber", "estoques", "imobilizado", "intangivel",
                      "passivo_circulante", "emprestimos_cp", "receita", "custo_vendas",
                      "despesas_vendas", "despesas_administrativas", "lucro_liquido", "cfo")

# Fluxos do exercício, anulados quando o exercício não cobre 12 meses.
colunas_fluxo_empresas <- c("receita", "custo_vendas", "despesas_vendas",
                            "despesas_administrativas", "lucro_liquido", "cfo")

colunas_bancos <- c("ativo_total", "carteira_credito", "pcld",
                    "resultado_intermediacao", "lucro_liquido")

# Colunas auxiliares da conferência da escala monetária (ver R/escala.R).
aux_escala <- c("ativo_comparativo", "dt_comparativo", "fonte_comparativo", "escala_mil")

# Setores do cadastro tratados como financeiros (só ASCII; "." no lugar das
# letras acentuadas).
padrao_financeiras <- paste0("Banco|Seguradora|Resseguradora|Previd.ncia|Cr.dito|",
                             "Financeira|Securitiza|Corretora|Distribuidora de T.tulos|",
                             "Capitaliza..o|Arrendamento Mercantil|Factoring")

# Une várias tabelas (cd_cvm, dt_fim_exerc, valor) numa só, uma coluna por
# elemento nomeado da lista, e garante que todas as colunas existam.
unir_partes <- function(partes, colunas) {
  partes <- partes[vapply(partes, function(x) nrow(x) > 0, logical(1))]
  if (length(partes) == 0) return(tibble::tibble())
  out <- purrr::imap(partes, function(x, nm) rename(x, !!nm := valor)) %>%
    purrr::reduce(full_join, by = c("cd_cvm", "dt_fim_exerc"))
  for (v in setdiff(colunas, names(out))) out[[v]] <- NA
  out
}

# Origem (con/ind) e nome da companhia por companhia-data, a partir do BPA.
fonte_e_nome <- function(bpa) {
  bpa %>%
    filter(no_exercicio(ordem_exerc, "ultimo")) %>%
    distinct(cd_cvm, dt_fim_exerc, .keep_all = TRUE) %>%
    select(cd_cvm, dt_fim_exerc, fonte, nome = denom_cia)
}

# Estoques do circulante (1.01.04) somados aos do realizável a longo prazo,
# relevantes em incorporadoras. O código do estoque de longo prazo passou de
# 1.02.01.04 para 1.02.01.05 em 2018, e algumas companhias seguem o plano
# antigo; por isso ele é localizado pela descrição entre as contas de nível 4
# do grupo 1.02.01. Sem a linha do circulante (descartada, por exemplo, por
# valores divergentes no arquivo), o total fica ausente, e não só com o longo
# prazo.
extrair_estoques <- function(bpa, exercicio = "ultimo") {
  if (is.null(bpa)) return(tibble::tibble())
  bpa %>%
    filter(no_exercicio(ordem_exerc, exercicio),
           cd_conta == "1.01.04" |
             (stringr::str_detect(cd_conta, "^1\\.02\\.01\\.[0-9]+$") &
                stringr::str_detect(ds_conta, stringr::regex("^\\s*Estoques\\s*$", ignore_case = TRUE)))) %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    summarise(valor = if (any(cd_conta == "1.01.04")) sum(vl_conta, na.rm = TRUE) else NA_real_,
              .groups = "drop")
}

# Contas do painel de empresas num exercício do documento ("ultimo" para o
# exercício corrente, "penultimo" para o comparativo). Devolve partes para
# unir_partes().
contas_empresas <- function(bpa, bpp, dre, dfc, exercicio = "ultimo") {
  cod <- function(df, codigo) cvm_extrair_codigo(df, codigo, exercicio)
  list(
    ativo_total        = cod(bpa, "1"),
    ativo_circulante   = cod(bpa, "1.01"),
    caixa              = cod(bpa, "1.01.01"),
    aplicacoes_cp      = cod(bpa, "1.01.02"),
    contas_receber     = cod(bpa, "1.01.03"),
    estoques           = extrair_estoques(bpa, exercicio),
    imobilizado        = cod(bpa, "1.02.03"),
    intangivel         = cod(bpa, "1.02.04"),
    passivo_circulante = cod(bpp, "2.01"),
    emprestimos_cp     = cod(bpp, "2.01.04"),
    receita            = cod(dre, "3.01"),
    # Custos e despesas com o sinal da DRE (negativos).
    custo_vendas       = cod(dre, "3.02"),
    despesas_vendas    = cod(dre, "3.04.01"),
    despesas_administrativas = cod(dre, "3.04.02"),
    lucro_liquido      = cod(dre, "3.11"),
    cfo                = cod(dfc, "6.01")
  )
}

# Com comparativos = TRUE, devolve também os valores do exercício anterior
# (PENÚLTIMO) que o documento traz, para a opção valores = "reapresentados"
# de cvm_painel(): lista com `atual` e `comparativo`.
painel_ano_empresas <- function(ano, tipo, pasta, baixar, comparativos = FALSE) {
  vazio <- if (comparativos) list(atual = tibble::tibble(), comparativo = tibble::tibble()) else tibble::tibble()
  bpa <- cvm_ler_demonstracao(ano, "BPA", tipo, pasta, baixar)
  dre <- cvm_ler_demonstracao(ano, "DRE", tipo, pasta, baixar)
  if (is.null(bpa) || is.null(dre)) return(vazio)
  bpp <- cvm_ler_demonstracao(ano, "BPP", tipo, pasta, baixar)
  dfc <- cvm_ler_demonstracao(ano, "DFC", tipo, pasta, baixar)

  dre_301 <- dre %>% filter(cd_conta == "3.01", no_exercicio(ordem_exerc, "ultimo"))
  comparativo <- comparativo_ativo(bpa)
  partes <- c(contas_empresas(bpa, bpp, dre, dfc), list(
    # Plano de contas usado: em bancos e seguradoras, 3.01 é "Receitas da
    # Intermediação Financeira" ou "Receitas das Atividades Seguradoras", e
    # os códigos acima significam outra coisa.
    plano_financeiro   = dre_301 %>%
      group_by(cd_cvm, dt_fim_exerc) %>%
      summarise(valor = any(stringr::str_detect(
        ds_conta, stringr::regex("Intermedia|Segurad|Previd|Capitaliza", ignore_case = TRUE))),
        .groups = "drop"),
    # Duração do exercício em dias, para identificar períodos com menos de
    # 12 meses.
    dias_exercicio     = dre_301 %>%
      group_by(cd_cvm, dt_fim_exerc) %>%
      summarise(valor = max(as.numeric(dt_fim_exerc - dt_ini_exerc)), .groups = "drop"),
    intervalo_balanco  = intervalo_balanco(bpa),
    # Ativo total do comparativo, para conferir a escala monetária.
    ativo_comparativo  = comparativo$valor,
    dt_comparativo     = comparativo$data,
    fonte_comparativo  = comparativo$fonte,
    escala_mil         = comparativo$mil
  ))
  out <- unir_partes(partes, c(colunas_empresas, "plano_financeiro", "dias_exercicio",
                               "intervalo_balanco", aux_escala))
  if (nrow(out) > 0) {
    out <- out %>%
      left_join(fonte_e_nome(bpa), by = c("cd_cvm", "dt_fim_exerc")) %>%
      mutate(ano = as.integer(ano))
  }
  if (!comparativos) return(out)
  comp <- unir_partes(contas_empresas(bpa, bpp, dre, dfc, "penultimo"), colunas_empresas)
  if (nrow(comp) > 0) {
    fonte_comp <- bpa %>%
      filter(no_exercicio(ordem_exerc, "penultimo")) %>%
      distinct(cd_cvm, dt_fim_exerc, .keep_all = TRUE) %>%
      select(cd_cvm, dt_fim_exerc, fonte)
    comp <- comp %>%
      inner_join(fonte_comp, by = c("cd_cvm", "dt_fim_exerc")) %>%
      mutate(ano_documento = as.integer(ano))
  }
  list(atual = out, comparativo = comp)
}

# Valores reapresentados: substitui as contas de cada firma-ano pelas que a
# DFP do ano seguinte traz como comparativo (PENÚLTIMO) do mesmo exercício e
# da mesma origem (consolidado ou individual). O comparativo herda a correção
# de escala do documento em que está. Conta sem comparativo, companhia sem
# DFP seguinte ou comparativo sem ativo total positivo ficam com o valor
# original. Recebe o painel com a coluna
# `ajuste_escala` (de corrigir_escala(manter_ajuste = TRUE)) e devolve-o com
# a coluna `reapresentado` (alguma conta mudou).
reapresentar <- function(painel, comp, colunas = colunas_empresas) {
  painel$reapresentado <- FALSE
  if (is.null(comp) || nrow(comp) == 0) return(painel)
  ajuste <- painel %>% select(cd_cvm, ano_documento = ano, ajuste_doc = ajuste_escala)
  comp <- comp %>%
    inner_join(ajuste, by = c("cd_cvm", "ano_documento")) %>%
    filter(!is.na(ajuste_doc)) %>%
    mutate(across(dplyr::all_of(colunas), ~ as.numeric(.x) * 10^ajuste_doc),
           ano = ano_documento - 1L) %>%
    select(cd_cvm, ano, dt_fim_exerc, fonte, dplyr::all_of(colunas)) %>%
    distinct(cd_cvm, ano, dt_fim_exerc, fonte, .keep_all = TRUE)
  # Comparativo sem ativo total positivo não é usado: há documentos com o
  # comparativo zerado ou em outro plano de contas (bancos na DFP de 2025,
  # por exemplo), que apagariam valores válidos.
  if ("ativo_total" %in% colunas) comp <- comp %>% filter(dplyr::coalesce(ativo_total > 0, FALSE))
  names(comp)[names(comp) %in% colunas] <- paste0(names(comp)[names(comp) %in% colunas], "..rep")
  p <- painel %>% left_join(comp, by = c("cd_cvm", "ano", "dt_fim_exerc", "fonte"))
  mudou <- matrix(FALSE, nrow(p), length(colunas))
  for (j in seq_along(colunas)) {
    v <- colunas[j]
    rep <- p[[paste0(v, "..rep")]]
    orig <- p[[v]]
    tem <- !is.na(rep)
    mudou[, j] <- tem & (is.na(orig) | abs(rep - orig) > 1e-9 * pmax(1, abs(orig)))
    p[[v]] <- dplyr::if_else(tem, rep, orig)
  }
  p$reapresentado <- rowSums(mudou) > 0
  message(sum(p$reapresentado), " firmas-ano com valores reapresentados na DFP seguinte (",
          sum(mudou), " contas alteradas).")
  p %>% select(-dplyr::ends_with("..rep"))
}

# Agrupa holdings ("Emp. Adm. Part. - Energia Elétrica") no setor operacional
# ("Energia Elétrica"). "Sem Setor Principal" segue como grupo próprio. Dois
# rótulos de holding vêm abreviados no cadastro e são casados com o rótulo
# completo encontrado nos próprios dados. Comparações só com ASCII.
setor_grupo <- function(setor) {
  eh_holding <- stringr::str_detect(setor, "^Emp\\. Adm\\. Part\\.")
  base <- stringr::str_trim(stringr::str_remove(setor, "^Emp\\. Adm\\. Part\\.\\s*-?\\s*"))
  sem_setor <- eh_holding & (base == "" | stringr::str_detect(base, "^Sem Setor"))
  base[sem_setor] <- setor[sem_setor]
  operacionais <- unique(setor[!eh_holding])
  achar <- function(padrao) {
    alvo <- operacionais[stringr::str_detect(operacionais, padrao)]
    if (length(alvo) == 1) alvo else NA_character_
  }
  alvo_const <- achar("^Constru")
  alvo_maq   <- achar("^M.quinas")
  if (!is.na(alvo_const)) base[stringr::str_detect(base, "^Const\\. Civil")] <- alvo_const
  if (!is.na(alvo_maq))   base[stringr::str_detect(base, "^M.qs\\.")]        <- alvo_maq
  chave <- tolower(base)
  base[match(chave, chave)]
}

# Exercício que não cobre 12 meses (menos de 350 ou mais de 380 dias): os
# fluxos (receita, lucro, CFO, PCLD) não são anuais e não se comparam aos
# dos demais anos. A duração vem das datas da DRE, mas várias companhias
# preenchem a data de início errada (1º de dezembro ou 1º de fevereiro) em
# exercícios anuais. Por isso, o exercício só é tratado como não anual se o
# intervalo entre o balanço do exercício e o balanço comparativo do mesmo
# documento também não for de 12 meses (ou se não houver comparativo).
# Duração desconhecida conta como anual.
fluxo_nao_anual <- function(dias, intervalo_balanco = NA) {
  fora <- function(x) !is.na(x) & (x < 350 | x > 380)
  fora(dias) & (is.na(intervalo_balanco) | fora(intervalo_balanco))
}

# Dias entre a data do balanço do exercício e a do balanço comparativo
# (PENÚLTIMO) do mesmo documento; NA quando não há comparativo.
intervalo_balanco <- function(bpa) {
  grupo <- intersect(c("cd_cvm", "dt_refer"), names(bpa))
  ultima <- function(d) if (length(d) == 0 || all(is.na(d))) as.Date(NA) else max(d, na.rm = TRUE)
  bpa %>%
    group_by(dplyr::across(dplyr::all_of(grupo))) %>%
    summarise(fim = ultima(dt_fim_exerc[no_exercicio(ordem_exerc, "ultimo")]),
              anterior = ultima(dt_fim_exerc[no_exercicio(ordem_exerc, "penultimo")]),
              .groups = "drop") %>%
    filter(!is.na(fim)) %>%
    transmute(cd_cvm, dt_fim_exerc = fim, valor = as.numeric(fim - anterior)) %>%
    distinct(cd_cvm, dt_fim_exerc, .keep_all = TRUE)
}

#' Monta o painel firma-ano a partir da DFP
#'
#' Baixa (se necessário) e lê as DFPs dos anos pedidos e monta um painel com
#' uma linha por companhia e ano, com as contas usadas pelos modelos de
#' accruals, já no formato do layout (ver [gr_layout_modelo()]).
#'
#' @section Tratamentos aplicados:
#' * Valores em reais (coluna `ESCALA_MOEDA` aplicada).
#' * Linhas repetidas nos arquivos da CVM lidas uma só vez (ver
#'   [cvm_ler_demonstracao()]).
#' * Consolidado quando existir, individual caso contrário (`tipo`).
#' * Uma linha por companhia e ano: quando o arquivo traz dois exercícios
#'   correntes da mesma companhia (um deles encerrado em data intermediária),
#'   fica o de encerramento mais recente.
#' * Exercícios que não cobrem 12 meses (menos de 350 ou mais de 380 dias)
#'   têm os fluxos (receita, custos, despesas, lucro e CFO) anulados, porque
#'   não são anuais; o balanço é mantido, pois continua válido como saldo de
#'   t-1. A duração vem das datas da DRE e precisa ser confirmada pelo
#'   intervalo entre o balanço do exercício e o comparativo: várias
#'   companhias informam a data de início errada (1º de dezembro, por
#'   exemplo) em exercícios anuais.
#' * `estoques` soma os estoques do circulante (1.01.04) e os do realizável a
#'   longo prazo (conta "Estoques" do grupo 1.02.01, cujo código passou de
#'   1.02.01.04 para 1.02.01.05 em 2018).
#' * Custos (`custo_vendas`, conta 3.02) e despesas (`despesas_vendas`,
#'   3.04.01, e `despesas_administrativas`, 3.04.02) mantêm o sinal da DRE
#'   (negativos); [gr_preparar()] usa o valor absoluto.
#' * Companhias sem setor no cadastro são excluídas; com
#'   `apenas_categoria_A = TRUE`, também as que não são Categoria A
#'   (emissoras só de dívida, muitas delas veículos sem operação própria).
#' * Firmas-ano com ativo total abaixo de `ativo_minimo` (padrão: R$ 1.000)
#'   são excluídas. Algumas companhias entregam DFPs de preenchimento, com
#'   valores simbólicos em todas as contas (a GLOBAL BRASIL SA, código CVM
#'   19402, informou R$ 1 de ativo, receita, lucro e CFO em 2010 e 2011).
#'   Essas linhas passam pelo filtro de receita positiva de [gr_preparar()]
#'   e, como o termo 1/A dos modelos explode, dominam as regressões estimadas
#'   sem winsorização. Como os anos vizinhos deixam de ser consecutivos, a
#'   firma-ano seguinte também perde as defasagens.
#' * `eh_financeira` marca instituições financeiras pelo setor do cadastro ou
#'   pelo plano de contas da DRE; elas não devem entrar nos modelos da
#'   família Jones (ver [cvm_painel_financeiras()] e [gr_dllp()]).
#' * `setor` agrupa holdings no setor operacional; o rótulo original fica em
#'   `setor_cadastro`.
#'
#' @section Valores originais ou reapresentados:
#' Por padrão (`valores = "originais"`), cada firma-ano traz os valores da DFP
#' do próprio ano, como foram publicados. É a escolha usual em pesquisas de
#' gerenciamento de resultados, pois são os números que o mercado conheceu e
#' que refletem as escolhas dos gestores naquela data. Bases comerciais
#' costumam usar os valores reapresentados, que a companhia publica como
#' comparativo na DFP do ano seguinte (após correção de erro, mudança de
#' política contábil, operação descontinuada ou reclassificação); por isso,
#' alguns valores diferem dos dessas bases.
#'
#' Com `valores = "reapresentados"`, as contas de cada ano passam a vir do
#' comparativo (`PENÚLTIMO`) da DFP do ano seguinte, desde que seja o mesmo
#' exercício e a mesma origem (consolidado ou individual); o comparativo
#' recebe a correção de escala do documento em que está. Contas sem
#' comparativo, comparativos sem ativo total positivo (zerados ou em outro
#' plano de contas) e o último ano de `anos` (que não tem DFP seguinte no
#' painel) ficam com os valores originais. A coluna `reapresentado` indica
#' as firmas-ano em que alguma conta mudou. A regra de exercícios com menos
#' de 12 meses continua valendo.
#'
#' @param anos Anos de DFP. O primeiro ano serve só como t-1; para cobrir o
#'   período T1 a T2 (inclusive no Dechow-Dichev e no McNichols, que usam o
#'   CFO de t+1), use `(T1 - 1):(T2 + 1)`. O Kang e Sivaramakrishnan, o
#'   Paulo, o Dechow et al. (2012) e os custos de produção de Roychowdhury
#'   também exigem t-2: para incluí-los, use `(T1 - 2):(T2 + 1)`.
#' @param tipo `"con_ind"` (padrão), `"con"` ou `"ind"`. Ver
#'   [cvm_ler_demonstracao()].
#' @param apenas_categoria_A Se `TRUE` (padrão), mantém só companhias
#'   Categoria A.
#' @param ativo_minimo Ativo total mínimo, em reais, para a firma-ano entrar
#'   no painel (padrão: 1000). Abaixo disso, os valores são tratados como
#'   simbólicos (DFPs de preenchimento). Use `0` para não excluir nenhuma
#'   firma-ano por esse critério.
#' @param pasta Pasta dos arquivos. Padrão: [cvm_pasta_cache()].
#' @param baixar Se `TRUE`, baixa os arquivos que faltarem e atualiza os
#'   desatualizados (ver [cvm_baixar_dfp()]).
#' @param valores `"originais"` (padrão), valores como publicados na DFP do
#'   próprio ano, ou `"reapresentados"`, valores do comparativo da DFP do
#'   ano seguinte. Ver a seção "Valores originais ou reapresentados".
#' @return Tibble com uma linha por firma-ano. O atributo `fontes_cvm` lista
#'   os arquivos da CVM usados, com o identificador da versão de cada um (ver
#'   [cvm_fontes()]).
#' @export
#' @examples
#' \dontrun{
#' painel <- cvm_painel(2014:2025)
#' # Valores reapresentados (comparativo da DFP seguinte), como em bases
#' # comerciais
#' painel_r <- cvm_painel(2014:2025, valores = "reapresentados")
#' }
cvm_painel <- function(anos, tipo = c("con_ind", "con", "ind"), apenas_categoria_A = TRUE,
                       pasta = cvm_pasta_cache(), baixar = TRUE,
                       valores = c("originais", "reapresentados"), ativo_minimo = 1000) {
  tipo <- match.arg(tipo)
  valores <- match.arg(valores)
  checar_ativo_minimo(ativo_minimo)
  reap <- valores == "reapresentados"
  avisar_dfp_incompleta(anos)
  cadastro <- cvm_ler_cadastro(pasta, baixar)
  lidos <- purrr::map(anos, function(a) {
    message("Processando DFP ", a, "...")
    # O comparativo da DFP do primeiro ano é de um exercício fora do painel.
    painel_ano_empresas(a, tipo, pasta, baixar, comparativos = reap && a > min(anos))
  })
  if (reap) {
    painel <- dplyr::bind_rows(lapply(lidos, function(x) if (is.data.frame(x)) x else x$atual))
    comparativos <- dplyr::bind_rows(lapply(lidos, function(x) if (is.data.frame(x)) NULL else x$comparativo))
  } else {
    painel <- dplyr::bind_rows(lidos)
  }
  if (nrow(painel) == 0) stop("Nenhuma DFP foi lida.", call. = FALSE)
  painel <- painel %>% mutate(across(dplyr::all_of(c(colunas_empresas, aux_escala)), as.numeric))

  n_antes <- nrow(painel)
  painel <- painel %>%
    group_by(cd_cvm, ano) %>%
    dplyr::slice_max(dt_fim_exerc, n = 1, with_ties = FALSE) %>%
    ungroup()
  painel <- corrigir_escala(painel, colunas_empresas, manter_ajuste = TRUE)
  if (reap) {
    if (nrow(comparativos) > 0) {
      comparativos <- comparativos %>% mutate(across(dplyr::all_of(colunas_empresas), as.numeric))
    }
    painel <- reapresentar(painel, comparativos)
  }
  painel$ajuste_escala <- NULL
  curtos <- fluxo_nao_anual(painel$dias_exercicio, painel$intervalo_balanco)
  message(n_antes - nrow(painel), " exerc\u00EDcios duplicados na mesma firma-ano removidos; ",
          sum(curtos), " exerc\u00EDcios que n\u00E3o cobrem 12 meses tiveram os fluxos (receita, ",
          "custos, despesas, lucro e CFO) anulados.")
  painel <- painel %>%
    mutate(across(dplyr::all_of(colunas_fluxo_empresas), ~ dplyr::if_else(curtos, NA_real_, .x)))

  painel <- painel %>%
    left_join(cadastro, by = "cd_cvm") %>%
    rename(firma = cd_cvm, setor = setor_atividade) %>%
    filter(!is.na(ativo_total), ativo_total > 0) %>%
    arrange(firma, ano)

  n_sem_setor <- n_distinct(painel$firma[is.na(painel$setor)])
  if (n_sem_setor > 0) message(n_sem_setor, " companhias sem setor no cadastro foram exclu\u00EDdas.")
  painel <- painel %>% filter(!is.na(setor))

  if (apenas_categoria_A) {
    fora <- !dplyr::coalesce(painel$categ_reg == "Categoria A", FALSE)
    message(n_distinct(painel$firma[fora]), " companhias fora da Categoria A foram exclu\u00EDdas.")
    painel <- painel[!fora, ]
  }
  painel <- excluir_ativo_simbolico(painel, ativo_minimo)

  out <- painel %>%
    group_by(firma) %>%
    mutate(eh_financeira = stringr::str_detect(setor, stringr::regex(padrao_financeiras, ignore_case = TRUE)) |
             any(dplyr::coalesce(as.logical(plano_financeiro), FALSE))) %>%
    ungroup() %>%
    mutate(setor_cadastro = setor, setor = setor_grupo(setor)) %>%
    select(firma, nome, ano, dt_fim_exerc, setor, setor_cadastro, categ_reg, fonte,
           dias_exercicio, intervalo_balanco, plano_financeiro, eh_financeira,
           dplyr::any_of("reapresentado"), dplyr::all_of(colunas_empresas))
  attr(out, "fontes_cvm") <- descrever_fontes(c(caminho_dfp(anos, pasta),
                                                file.path(pasta, "cad_cia_aberta.csv")))
  out
}

checar_ativo_minimo <- function(ativo_minimo) {
  if (!is.numeric(ativo_minimo) || length(ativo_minimo) != 1 || is.na(ativo_minimo) ||
      ativo_minimo < 0) {
    stop("`ativo_minimo` deve ser um n\u00FAmero n\u00E3o negativo (em reais).", call. = FALSE)
  }
}

# Exclui firmas-ano com ativo total abaixo do mínimo (DFPs de preenchimento,
# com valores simbólicos). Ativo ausente não é afetado.
excluir_ativo_simbolico <- function(painel, ativo_minimo) {
  simbolico <- dplyr::coalesce(painel$ativo_total < ativo_minimo, FALSE)
  if (any(simbolico)) {
    message(sum(simbolico), " firma(s)-ano com ativo total abaixo de R$ ",
            format(ativo_minimo, big.mark = ".", decimal.mark = ",", scientific = FALSE),
            " (valores simb\u00F3licos) foram exclu\u00EDda(s).")
  }
  painel[!simbolico, ]
}

# Despesa de PCLD pela descrição. Primeiro, as linhas específicas de crédito
# ("Provisão para Créditos de Liquidação Duvidosa", "Provisões para Operações
# de Crédito", "Perda Esperada com Operações de Crédito", "Perdas de crédito"
# etc.). Só quando a instituição não tem linha específica no exercício entra
# a perda agregada com ativos financeiros (predominantemente risco de
# crédito). Somar as duas contaria parte da perda duas vezes ou misturaria
# perdas com outros ativos (caso do Banrisul em 2018 e 2019).
padrao_pcld_credito <- paste0(
  "Provis(.o|.es).*Cr.dito|",
  "Perdas?\\)? (Esperadas?|Estimadas?).*(Cr.dito|Empr.stimos)|",
  "Perdas?\\)? de Cr.dito Esperadas?|",
  "^Perdas de cr.dito|",
  "Perdas em Empr.stimos a Clientes|",
  "valor recuper.vel (com|de) empr.stimos|PCLD|",
  "^Prov\\.? p/ cr.d")
padrao_pcld_agregada <- paste0(
  "Perdas esperadas (de|com|em) ativos financeiros|",
  "Impairment (em|de) Ativos Financeiros|",
  "^Perdas com ativos financeiros|",
  "valor recuper.vel de ativos financeiros|",
  "Valor de Recupera..o de Ativos Financeiros|",
  "Perdas no Valor de Ativos Financeiros")

# Carteira de crédito pela descrição. Exclui só as linhas que COMEÇAM com
# provisão ou perda (contas redutoras): "Empréstimos e Adiantamentos a
# Clientes, Líquido de Provisão para Perda" (Bradesco) é a própria carteira,
# líquida da provisão.
padrao_carteira <- paste0("Opera..es de Cr.dito|Empr.stimos e Adiantamentos a Clientes|",
                          "Empr.stimos a Clientes|",
                          "Empr.stimos (e )?Receb.veis de Clientes|Carteira de Cr.dito")
excluir_carteira <- paste0("^\\s*\\(?\\s*-?\\s*\\)?\\s*(Provis|Perda|PCLD)|^\\s*\\(-\\)|",
                           "Institui..es Financeiras")

extrair_pcld <- function(dre) {
  credito <- cvm_extrair_conta(dre, padrao_pcld_credito)
  agregada <- cvm_extrair_conta(dre, padrao_pcld_agregada)
  if (nrow(agregada) == 0) return(credito)
  if (nrow(credito) == 0) return(agregada)
  bind_rows(credito, anti_join(agregada, credito, by = c("cd_cvm", "dt_fim_exerc")))
}

# Lucro líquido dos bancos pela descrição. A linha final aceita "Lucro/Prejuízo
# Consolidado do Período" e "Lucro ou Prejuízo Líquido Consolidado do
# Período" (as linhas "Atribuído a..." ficam fora). Algumas instituições
# entregam essa linha zerada e informam o lucro só nos subtotais (Banco Alfa
# e Financeira Alfa em 2021 e 2022); nesses casos, usa-se o lucro das
# operações continuadas.
padrao_lucro_final <- "^Lucro.*Preju.zo.*Per.odo$"
padrao_lucro_continuadas <- paste0("^(Lucro ou Preju.zo|Lucro/Preju.zo|Resultado L.quido) ",
                                   "(L.quido )?das Opera..es Continuadas$")

extrair_lucro_banco <- function(dre) {
  # descartar_zeros = TRUE é o que faz a linha final zerada (ou vazia)
  # contar como ausente: ela some de `final`, e o anti_join() abaixo põe o
  # lucro das operações continuadas no lugar. Não mude para FALSE.
  final <- cvm_extrair_conta(dre, padrao_lucro_final, descartar_zeros = TRUE)
  continuadas <- cvm_extrair_conta(dre, padrao_lucro_continuadas, descartar_zeros = TRUE)
  if (nrow(continuadas) == 0) return(final)
  if (nrow(final) == 0) return(continuadas)
  bind_rows(final, anti_join(continuadas, final, by = c("cd_cvm", "dt_fim_exerc")))
}

# Carteira de crédito bruta. Nos balanços pelo padrão do Banco Central, a
# conta "Operações de Crédito" já vem líquida, com a provisão como conta-filha
# ("(-) Provisão para Créditos de Liquidação Duvidosa"); nesses casos, a
# provisão é somada de volta. Quando a carteira só é divulgada líquida, sem a
# provisão em conta-filha (ex.: "Empréstimos e Adiantamentos a Clientes,
# Líquido de Provisão", Bradesco até 2019), ela entra líquida e a parte
# `liquida` (1/0) registra isso, para que a variação da carteira não seja
# calculada quando a base muda entre dois anos (Banco do Brasil em 2020).
padrao_provisao_filha <- "^\\s*\\(?\\s*-?\\s*\\)?\\s*(Provis|Perda|PCLD)|^\\s*\\(-\\)"

extrair_carteira_banco <- function(bpa) {
  vazio <- list(valor = tibble::tibble(), liquida = tibble::tibble())
  ult <- bpa %>% filter(no_exercicio(ordem_exerc))
  sel <- ult %>%
    filter(stringr::str_detect(ds_conta, stringr::regex(padrao_carteira, ignore_case = TRUE)),
           !stringr::str_detect(ds_conta, stringr::regex(excluir_carteira, ignore_case = TRUE)),
           dplyr::coalesce(vl_conta, 0) != 0)
  if (nrow(sel) == 0) return(vazio)
  sel <- manter_nivel_mais_alto(sel) %>% select(cd_cvm, dt_fim_exerc, cd_conta, ds_conta, vl_conta)
  prov <- ult %>%
    filter(stringr::str_detect(ds_conta, stringr::regex(padrao_provisao_filha, ignore_case = TRUE)),
           dplyr::coalesce(vl_conta, 0) != 0) %>%
    select(cd_cvm, dt_fim_exerc, cd_filha = cd_conta, vl_filha = vl_conta)
  # Provisão em conta-filha (descendente direta ou indireta) de cada linha.
  filhas <- sel %>%
    select(cd_cvm, dt_fim_exerc, cd_conta) %>%
    inner_join(prov, by = c("cd_cvm", "dt_fim_exerc"), relationship = "many-to-many") %>%
    filter(startsWith(cd_filha, paste0(cd_conta, "."))) %>%
    group_by(cd_cvm, dt_fim_exerc, cd_conta) %>%
    summarise(provisao = sum(abs(vl_filha)), .groups = "drop")
  linhas <- sel %>%
    left_join(filhas, by = c("cd_cvm", "dt_fim_exerc", "cd_conta")) %>%
    mutate(bruta = vl_conta + dplyr::coalesce(provisao, 0),
           liquida = is.na(provisao) &
             stringr::str_detect(ds_conta, stringr::regex("L.quid", ignore_case = TRUE)))
  por_banco <- linhas %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    summarise(valor = sum(bruta), liquida = as.numeric(any(liquida)), .groups = "drop")
  list(valor = por_banco %>% select(cd_cvm, dt_fim_exerc, valor),
       liquida = por_banco %>% transmute(cd_cvm, dt_fim_exerc, valor = liquida))
}

#' Monta o painel de instituições financeiras para o modelo de PCLD
#'
#' Extrai, pela descrição das contas, a carteira de crédito, a despesa de
#' provisão para créditos de liquidação duvidosa (PCLD) e o lucro das
#' instituições financeiras. Os códigos de conta de bancos não são
#' padronizados entre instituições, por isso a busca é por descrição (ver
#' [cvm_extrair_conta()]).
#'
#' @section Cobertura e aproximações:
#' A carteira é buscada como "Operações de Crédito", "Empréstimos e
#' Adiantamentos a Clientes", "Empréstimos a Clientes", "Empréstimos e
#' Recebíveis de Clientes" ou "Carteira de Crédito" (excluídas as contas
#' redutoras de provisão e os empréstimos a instituições financeiras). Nos
#' balanços pelo padrão do Banco Central, em que "Operações de Crédito" já vem
#' líquida e a provisão é conta-filha, a provisão é somada de volta para obter
#' a carteira bruta. Quando a instituição só divulga a carteira líquida da
#' provisão, sem a provisão em conta-filha (Banco do Brasil e Bradesco até
#' 2019, Itaú até 2017), é ela que entra, e a coluna `carteira_liquida` registra a base;
#' quando a base muda entre dois anos (Banco do Brasil em 2020), a variação
#' da carteira daquele ano não é calculada em [gr_preparar_dllp()]. A categoria
#' "Empréstimos e Recebíveis" do IAS 39, que mistura clientes, instituições
#' financeiras e outros recebíveis, não é usada. A PCLD é
#' buscada primeiro nas linhas específicas de crédito, no singular ou no
#' plural ("Provisão para Créditos de Liquidação Duvidosa", "Provisões para
#' Operações de Crédito", "Perda Esperada com Operações de Crédito",
#' "Perdas de crédito", "Perdas em Empréstimos a Clientes"), incluindo a
#' nomenclatura do IFRS 9. Instituições
#' sem linha específica no exercício entram pela perda agregada com ativos
#' financeiros, que é predominantemente risco de crédito, mas inclui outros
#' ativos: é uma aproximação a declarar. Alguns bancos só divulgam o total
#' dos ativos financeiros ao custo amortizado, sem separar a carteira
#' (Santander de 2019 a 2023 e em 2025, Pine de 2018 a 2020, Itaú em 2018,
#' Bradesco em 2020 e Mercantil do Brasil em 2021), ou usam a categoria do
#' IAS 39 (Banrisul, BRB, ABC Brasil, BTG Pactual e Pine até 2017, Banestes
#' até 2019) e ficam sem carteira nesses anos. A recuperação de créditos
#' baixados como prejuízo, quando aparece em linha separada (Itaú, Pan, BMG
#' e ABC Brasil em alguns anos), não é deduzida da PCLD. Quando a linha final
#' do lucro vem zerada, usa-se o lucro das operações continuadas. Exercícios
#' que não cobrem 12 meses têm PCLD e lucro
#' anulados, e firmas-ano com ativo total abaixo de `ativo_minimo` são
#' excluídas, como em [cvm_painel()]. Para estudos sobre bancos, o IF.data
#' do Banco Central é a fonte mais adequada para carteira e PCLD; esses dados
#' podem ser inseridos no layout (ver [gr_layout_modelo()]).
#'
#' @inheritParams cvm_painel
#' @param firmas Códigos CVM das instituições. Se `NULL`, todas as companhias
#'   (as que não tiverem carteira serão descartadas em [gr_preparar_dllp()]).
#' @return Tibble com uma linha por firma-ano.
#' @export
#' @examples
#' \dontrun{
#' p <- cvm_painel(2014:2025)
#' bancos <- cvm_painel_financeiras(2014:2025, firmas = unique(p$firma[p$eh_financeira]))
#' }
cvm_painel_financeiras <- function(anos, firmas = NULL, tipo = c("con_ind", "con", "ind"),
                                   pasta = cvm_pasta_cache(), baixar = TRUE,
                                   ativo_minimo = 1000) {
  tipo <- match.arg(tipo)
  checar_ativo_minimo(ativo_minimo)
  avisar_dfp_incompleta(anos)
  painel <- dplyr::bind_rows(purrr::map(anos, function(a) {
    message("Processando institui\u00E7\u00F5es financeiras - DFP ", a, "...")
    bpa <- cvm_ler_demonstracao(a, "BPA", tipo, pasta, baixar)
    dre <- cvm_ler_demonstracao(a, "DRE", tipo, pasta, baixar)
    if (is.null(bpa) || is.null(dre)) return(tibble::tibble())
    if (!is.null(firmas)) {
      bpa <- bpa %>% filter(cd_cvm %in% firmas)
      dre <- dre %>% filter(cd_cvm %in% firmas)
    }
    comparativo <- comparativo_ativo(bpa)
    carteira <- extrair_carteira_banco(bpa)
    partes <- list(
      ativo_total = cvm_extrair_conta(bpa, "^Ativo Total$"),
      carteira_credito = carteira$valor,
      carteira_liquida = carteira$liquida,
      pcld = extrair_pcld(dre),
      resultado_intermediacao = cvm_extrair_conta(
        dre, "Resultado Bruto (da|de) Intermedia..o Financeira"),
      lucro_liquido = extrair_lucro_banco(dre),
      dias_exercicio = dre %>%
        filter(no_exercicio(ordem_exerc), !is.na(dt_ini_exerc)) %>%
        group_by(cd_cvm, dt_fim_exerc) %>%
        summarise(valor = max(as.numeric(dt_fim_exerc - dt_ini_exerc)), .groups = "drop"),
      intervalo_balanco = intervalo_balanco(bpa),
      ativo_comparativo = comparativo$valor,
      dt_comparativo = comparativo$data,
      fonte_comparativo = comparativo$fonte,
      escala_mil = comparativo$mil
    )
    out <- unir_partes(partes, c(colunas_bancos, "carteira_liquida", "dias_exercicio",
                                 "intervalo_balanco", aux_escala))
    if (nrow(out) == 0) return(out)
    out %>%
      left_join(fonte_e_nome(bpa), by = c("cd_cvm", "dt_fim_exerc")) %>%
      mutate(ano = as.integer(a))
  }))
  if (nrow(painel) == 0) stop("Nenhuma DFP foi lida.", call. = FALSE)
  painel <- painel %>%
    mutate(across(dplyr::all_of(c(colunas_bancos, "dias_exercicio", "intervalo_balanco",
                                  aux_escala)), as.numeric),
           carteira_liquida = as.numeric(carteira_liquida) == 1) %>%
    rename(firma = cd_cvm) %>%
    group_by(firma, ano) %>%
    dplyr::slice_max(dt_fim_exerc, n = 1, with_ties = FALSE) %>%
    ungroup()
  painel <- corrigir_escala(painel, colunas_bancos, id = "firma")
  # Como no painel de empresas, os fluxos de exercícios que não cobrem 12
  # meses são anulados (ex.: Banco Inter, de janeiro a março de 2022).
  curtos <- fluxo_nao_anual(painel$dias_exercicio, painel$intervalo_balanco)
  if (any(curtos)) {
    message(sum(curtos), " exerc\u00EDcios que n\u00E3o cobrem 12 meses tiveram PCLD e lucro anulados.")
  }
  out <- painel %>%
    mutate(across(dplyr::any_of(c("pcld", "lucro_liquido", "resultado_intermediacao")),
                  ~ dplyr::if_else(curtos, NA_real_, .x))) %>%
    excluir_ativo_simbolico(ativo_minimo) %>%
    arrange(firma, ano) %>%
    select(firma, nome, ano, dt_fim_exerc, fonte, ativo_total, carteira_credito, carteira_liquida,
           dplyr::all_of(setdiff(colunas_bancos, c("ativo_total", "carteira_credito"))),
           dias_exercicio, intervalo_balanco)
  attr(out, "fontes_cvm") <- descrever_fontes(caminho_dfp(anos, pasta))
  out
}
