# Cache interno das chaves (companhia, data) com balanço consolidado.
.gr_cache <- new.env(parent = emptyenv())

# Lê um CSV de dentro do .zip anual da DFP e padroniza as colunas.
ler_arquivo_dfp <- function(zip, sigla, tipo, ano) {
  nome_csv <- sprintf("dfp_cia_aberta_%s_%s_%d.csv", sigla, tipo, ano)
  if (!nome_csv %in% utils::unzip(zip, list = TRUE)$Name) return(NULL)
  # Tudo é lido como texto: VL_CONTA usa PONTO decimal e, com decimal_mark
  # = ",", o readr leria VL_CONTA como texto e CD_CONTA como número
  # ("1.01.03" viraria 10103).
  df <- readr::read_delim(unz(zip, nome_csv), delim = ";",
                          col_types = readr::cols(.default = readr::col_character()),
                          locale = readr::locale(encoding = "Latin1"),
                          progress = FALSE)
  names(df) <- tolower(names(df))
  df <- df %>%
    mutate(
      fonte        = tipo,
      # CD_CVM vem com zeros à esquerda ("001023") na DFP e sem eles no
      # cadastro; como inteiro, as bases casam.
      cd_cvm       = as.integer(cd_cvm),
      versao       = as.integer(versao),
      dt_fim_exerc = as.Date(dt_fim_exerc),
      vl_conta     = readr::parse_double(stringr::str_replace(vl_conta, ",", "."))
    )
  if ("dt_ini_exerc" %in% names(df)) df <- df %>% mutate(dt_ini_exerc = as.Date(dt_ini_exerc))
  # ESCALA_MOEDA: "MIL" (a maioria) ou "UNIDADE". Tudo passa para reais.
  if ("escala_moeda" %in% names(df)) {
    df <- df %>%
      mutate(vl_conta = dplyr::if_else(toupper(dplyr::coalesce(escala_moeda, "")) == "MIL",
                                       vl_conta * 1000, vl_conta))
  }
  df %>%
    manter_versao_recente() %>%
    remover_duplicatas(nome_csv)
}

# Linhas repetidas nos arquivos da CVM. (i) Linhas idênticas: nas DFPs de
# 2018 a 2025, até 20 companhias por ano (11 em 2022 e 20 em 2023) têm
# linhas repetidas, em geral a demonstração inteira, e a soma por conta
# dobraria receita, lucro, ativo e CFO. (ii) O mesmo
# exercício em dois documentos (DT_REFER diferentes, como um balanço
# intermediário e o anual): fica o documento mais recente. (iii) O mesmo
# exercício com duas datas de início: fica o período mais longo. (iv) A
# mesma conta, no mesmo documento e exercício, com valores diferentes (a
# demonstração aparece duas vezes, com linhas divergentes, sem nada que
# indique qual é a correta): a conta é descartada e fica ausente.
remover_duplicatas <- function(df, contexto = "arquivo da CVM") {
  if (nrow(df) == 0) return(df)
  df <- dplyr::distinct(df)
  grupo <- intersect(c("cd_cvm", "dt_fim_exerc", "ordem_exerc"), names(df))
  # Só reagrupa quando há mais de um valor no grupo (arquivos grandes).
  varia <- function(coluna) {
    coluna %in% names(df) &&
      nrow(dplyr::distinct(df, dplyr::across(dplyr::all_of(c(grupo, coluna))))) >
        nrow(dplyr::distinct(df, dplyr::across(dplyr::all_of(grupo))))
  }
  if (varia("dt_refer")) {
    df <- df %>%
      group_by(dplyr::across(dplyr::all_of(grupo))) %>%
      filter(is.na(dt_refer) | dt_refer == dplyr::last(sort(dt_refer))) %>%
      ungroup()
  }
  if (varia("dt_ini_exerc")) {
    df <- df %>%
      group_by(dplyr::across(dplyr::all_of(grupo))) %>%
      filter(is.na(dt_ini_exerc) | dt_ini_exerc == dplyr::first(sort(dt_ini_exerc))) %>%
      ungroup()
  }
  chave <- intersect(c("cd_cvm", "dt_refer", "dt_fim_exerc", "dt_ini_exerc", "ordem_exerc", "cd_conta"),
                     names(df))
  if ("cd_conta" %in% chave) {
    k <- df[chave]
    conflito <- duplicated(k) | duplicated(k, fromLast = TRUE)
    if (any(conflito)) {
      cias <- sort(unique(df$cd_cvm[conflito]))
      message(contexto, ": ", length(cias), " companhia(s) com valores divergentes para a ",
              "mesma conta (contas tratadas como ausentes; CD_CVM ",
              paste(utils::head(cias, 10), collapse = ", "),
              if (length(cias) > 10) ", ..." else "", ").")
      df <- df[!conflito, ]
    }
  }
  df
}

# DFP reapresentada: se houver mais de uma VERSAO do mesmo documento
# (companhia e DT_REFER), fica a mais recente. Nos arquivos de 2014 a 2025,
# cada documento tem uma só versão; o filtro protege contra arquivos que
# tragam a reapresentação junto com o original. Arquivos sem linhas não são
# filtrados, e linhas sem VERSAO informada são mantidas (a comparação com o
# máximo daria NA e as descartaria).
manter_versao_recente <- function(df) {
  if (nrow(df) == 0) return(df)
  documento <- if ("dt_refer" %in% names(df)) c("cd_cvm", "dt_refer") else c("cd_cvm", "dt_fim_exerc")
  df %>%
    group_by(dplyr::across(dplyr::all_of(documento))) %>%
    mutate(versao_max = if (all(is.na(versao))) NA_integer_ else max(versao, na.rm = TRUE)) %>%
    filter(is.na(versao_max) | versao == versao_max) %>%
    ungroup() %>%
    select(-"versao_max")
}

# Companhias e datas com balanço consolidado no ano (lidas uma vez por
# arquivo). A chave inclui tamanho e data de modificação, para que um arquivo
# atualizado na mesma sessão seja lido de novo.
chaves_consolidado <- function(zip, ano) {
  info <- file.info(zip)
  chave <- paste(normalizePath(zip, mustWork = FALSE), ano, info$size, as.numeric(info$mtime))
  if (is.null(.gr_cache[[chave]])) {
    # A mensagem sobre linhas divergentes sai na leitura do próprio BPA.
    bpa_con <- suppressMessages(ler_arquivo_dfp(zip, "BPA", "con", ano))
    # Só conta como consolidado o balanço com algum valor diferente de zero:
    # algumas companhias entregam o BPA consolidado zerado (10 casos de 2022 a
    # 2025), e o individual, válido, seria descartado.
    .gr_cache[[chave]] <- if (is.null(bpa_con)) {
      tibble::tibble(cd_cvm = integer(), dt_fim_exerc = as.Date(character()))
    } else {
      bpa_con %>%
        filter(dplyr::coalesce(vl_conta, 0) != 0) %>%
        distinct(cd_cvm, dt_fim_exerc)
    }
  }
  .gr_cache[[chave]]
}

#' Lê uma demonstração da DFP
#'
#' Lê uma demonstração do arquivo anual da DFP e devolve os dados
#' padronizados: valores em reais (a coluna `ESCALA_MOEDA` é aplicada),
#' códigos de conta como texto, código CVM como inteiro e só a versão mais
#' recente de cada demonstração.
#'
#' @section Linhas repetidas:
#' Os arquivos da CVM trazem, para algumas companhias, a demonstração
#' repetida no mesmo CSV (até 20 companhias por ano entre 2018 e 2025).
#' Linhas idênticas são lidas uma só vez; quando o mesmo exercício aparece
#' em dois documentos, fica o mais recente; e quando a mesma conta aparece
#' com valores diferentes no mesmo documento, a conta é descartada (fica
#' ausente) e uma mensagem informa as companhias afetadas.
#'
#' @section Consolidado ou individual:
#' Companhias sem controladas não elaboram demonstrações consolidadas. Com
#' `tipo = "con_ind"` (padrão), a escolha é única por companhia e data: se há
#' balanço consolidado com valores naquele exercício, a demonstração vem do
#' consolidado; senão (inclusive quando o consolidado foi entregue zerado),
#' do individual. Decidir arquivo por arquivo seria errado: algumas
#' companhias apresentam a DFC consolidada por um método e a individual pelo
#' outro, e o CFO seria somado duas vezes. A coluna `fonte` registra a origem.
#'
#' @param ano Ano da DFP.
#' @param demonstracao `"BPA"`, `"BPP"`, `"DRE"`, `"DFC_MI"`, `"DFC_MD"` ou
#'   `"DFC"` (empilha os dois métodos; cada companhia usa um só e, se
#'   alguma apresentar os dois no mesmo exercício, fica o indireto).
#' @param tipo `"con_ind"`, `"con"` (só consolidado) ou `"ind"` (só
#'   individual).
#' @param pasta Pasta dos arquivos. Padrão: [cvm_pasta_cache()].
#' @param baixar Se `TRUE`, baixa o arquivo do ano caso ele não esteja na
#'   pasta ou esteja desatualizado (ver [cvm_baixar_dfp()]).
#' @return Tibble com as colunas da CVM em minúsculas, mais `fonte`, ou
#'   `NULL` se o arquivo não estiver disponível.
#' @export
#' @examples
#' \dontrun{
#' bpa <- cvm_ler_demonstracao(2023, "BPA")
#' }
cvm_ler_demonstracao <- function(ano,
                                 demonstracao = c("BPA", "BPP", "DRE", "DFC", "DFC_MI", "DFC_MD"),
                                 tipo = c("con_ind", "con", "ind"),
                                 pasta = cvm_pasta_cache(), baixar = TRUE) {
  demonstracao <- match.arg(demonstracao)
  tipo <- match.arg(tipo)
  if (demonstracao == "DFC") {
    mi <- cvm_ler_demonstracao(ano, "DFC_MI", tipo, pasta, baixar)
    md <- cvm_ler_demonstracao(ano, "DFC_MD", tipo, pasta, baixar)
    # Cada companhia usa um só método. Se alguma apresentasse os dois no
    # mesmo exercício, o CFO seria somado duas vezes: fica o indireto.
    if (!is.null(mi) && !is.null(md) && nrow(mi) > 0 && nrow(md) > 0) {
      md <- anti_join(md, distinct(mi, cd_cvm, dt_fim_exerc, ordem_exerc),
                      by = c("cd_cvm", "dt_fim_exerc", "ordem_exerc"))
    }
    out <- bind_rows(mi, md)
    return(if (nrow(out) == 0) NULL else out)
  }
  zip <- caminho_dfp(ano, pasta)
  if (baixar) cvm_baixar_dfp(ano, pasta)
  if (!file.exists(zip)) {
    warning("DFP ", ano, " n\u00E3o dispon\u00EDvel em ", pasta, call. = FALSE)
    return(NULL)
  }
  if (tipo != "con_ind") return(ler_arquivo_dfp(zip, demonstracao, tipo, ano))
  chaves <- chaves_consolidado(zip, ano)
  df_con <- ler_arquivo_dfp(zip, demonstracao, "con", ano)
  df_ind <- ler_arquivo_dfp(zip, demonstracao, "ind", ano)
  if (!is.null(df_con)) df_con <- semi_join(df_con, chaves, by = c("cd_cvm", "dt_fim_exerc"))
  if (!is.null(df_ind)) df_ind <- anti_join(df_ind, chaves, by = c("cd_cvm", "dt_fim_exerc"))
  out <- bind_rows(df_con, df_ind)
  if (nrow(out) == 0) NULL else out
}

#' Extrai uma conta pelo código padronizado da CVM
#'
#' Para empresas não financeiras, os primeiros níveis do plano de contas são
#' padronizados pela CVM (mesmo código para todas as companhias), o que torna
#' a extração por código exata. Principais códigos: `1` Ativo Total, `1.01`
#' Ativo Circulante, `1.01.01` Caixa e Equivalentes, `1.01.02` Aplicações
#' Financeiras, `1.01.03` Contas a Receber, `1.01.04` Estoques, `1.02.03`
#' Imobilizado, `1.02.04` Intangível, `2.01` Passivo Circulante, `2.01.04`
#' Empréstimos e Financiamentos, `3.01` Receita de Venda, `3.02` Custo dos
#' Bens e/ou Serviços Vendidos, `3.04.01` Despesas com Vendas, `3.04.02`
#' Despesas Gerais e Administrativas, `3.11` Lucro/Prejuízo do Período e
#' `6.01` Caixa Líquido das Atividades Operacionais. Em instituições financeiras, esses códigos têm
#' outro significado.
#'
#' @param df Demonstração lida por [cvm_ler_demonstracao()].
#' @param codigo Código da conta (texto, ex.: `"1.01.03"`).
#' @param exercicio `"ultimo"` (exercício atual) ou `"penultimo"`
#'   (comparativo do ano anterior).
#' @return Tibble com `cd_cvm`, `dt_fim_exerc` e `valor`.
#' @export
#' @examples
#' # Linhas no formato de cvm_ler_demonstracao() (nos arquivos da CVM,
#' # ORDEM_EXERC vale "ÚLTIMO" ou "PENÚLTIMO")
#' bpa <- data.frame(
#'   cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
#'   cd_conta = c("1", "1.01", "1.01.03", "1.01.03.01"),
#'   ds_conta = c("Ativo Total", "Ativo Circulante", "Contas a Receber", "Clientes"),
#'   vl_conta = c(1000, 400, 150, 150))
#' cvm_extrair_codigo(bpa, "1.01.03")
cvm_extrair_codigo <- function(df, codigo, exercicio = "ultimo") {
  if (is.null(df)) return(tibble::tibble())
  df %>%
    filter(cd_conta == codigo, no_exercicio(ordem_exerc, exercicio)) %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    summarise(valor = sum(vl_conta, na.rm = TRUE), .groups = "drop")
}

#' Extrai uma conta pela descrição
#'
#' Usada quando o código não é padronizado (caso das instituições
#' financeiras). Entre as linhas cuja descrição bate com `padrao`, mantém só
#' a de nível mais alto da hierarquia (descarta as contas filhas, que
#' duplicariam o saldo) e, por padrão, descarta linhas com valor zero, que
#' algumas companhias mantêm no plano enquanto reportam o saldo em outra
#' linha.
#'
#' Prefira padrões só com caracteres ASCII, usando `.` no lugar das letras
#' acentuadas (ex.: `"Opera..es de Cr.dito"`), para que funcionem em
#' qualquer codificação.
#'
#' @inheritParams cvm_extrair_codigo
#' @param padrao Expressão regular aplicada a `ds_conta` (sem diferenciar
#'   maiúsculas).
#' @param excluir Expressão regular de descrições a excluir, ou `NULL`.
#' @param descartar_zeros Se `TRUE`, ignora linhas com valor zero.
#' @return Tibble com `cd_cvm`, `dt_fim_exerc` e `valor`.
#' @export
#' @examples
#' dre <- data.frame(
#'   cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
#'   cd_conta = c("3.01", "3.01.01", "3.02", "3.02.01"),
#'   ds_conta = c("Receitas da Intermediacao Financeira", "Operacoes de Credito",
#'                "Despesas da Intermediacao Financeira",
#'                "Provisao para Creditos de Liquidacao Duvidosa"),
#'   vl_conta = c(900, 600, -500, -45))
#' cvm_extrair_conta(dre, "Provis.o para Cr.ditos")
cvm_extrair_conta <- function(df, padrao, excluir = NULL, exercicio = "ultimo",
                              descartar_zeros = TRUE) {
  if (is.null(df)) return(tibble::tibble())
  sel <- df %>%
    filter(stringr::str_detect(ds_conta, stringr::regex(padrao, ignore_case = TRUE)),
           no_exercicio(ordem_exerc, exercicio))
  if (!is.null(excluir)) {
    sel <- sel %>% filter(!stringr::str_detect(ds_conta, stringr::regex(excluir, ignore_case = TRUE)))
  }
  if (descartar_zeros) sel <- sel %>% filter(dplyr::coalesce(vl_conta, 0) != 0)
  sel %>%
    manter_nivel_mais_alto() %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    summarise(valor = sum(vl_conta, na.rm = TRUE), .groups = "drop")
}

#' Mostra as linhas que uma busca por descrição captura
#'
#' Ferramenta de auditoria: para uma companhia, lista todas as linhas cuja
#' descrição bate com `padrao` (e não bate com `excluir`) e informa quais
#' seriam mantidas por [cvm_extrair_conta()] com os mesmos `padrao` e
#' `excluir`, e o valor resultante. Útil para conferir uma amostra antes de
#' confiar nos números. Observe que [cvm_painel_financeiras()] usa padrões
#' próprios (por exemplo, exclui empréstimos a instituições financeiras da
#' carteira e dá prioridade às linhas específicas de crédito na PCLD); para
#' reproduzir a carteira do painel, informe em `excluir` as linhas que
#' começam com provisão ou perda e os empréstimos a instituições
#' financeiras (por exemplo, `excluir = "^Provis|^Perda|Institui..es"`).
#'
#' @inheritParams cvm_extrair_conta
#' @param cd_cvm Código CVM da companhia.
#' @return Tibble da classe `cvm_auditoria` com as linhas encontradas
#'   (`cd_cvm`, `dt_fim_exerc`, `cd_conta`, `ds_conta` e `vl_conta`). Ao ser
#'   impresso, mostra também as contas que [cvm_extrair_conta()] manteria e
#'   o valor resultante (atributos `mantidas` e `valor`).
#' @export
#' @examples
#' bpa <- data.frame(
#'   cd_cvm = 1L, dt_fim_exerc = as.Date("2023-12-31"), ordem_exerc = "ULTIMO",
#'   cd_conta = c("1.02.03", "1.02.03.01", "1.02.03.02"),
#'   ds_conta = c("Operacoes de Credito", "Emprestimos a Clientes",
#'                "Emprestimos a Instituicoes Financeiras"),
#'   vl_conta = c(590, 500, 90))
#' cvm_auditar_conta(bpa, 1, "Empr.stimos")
#' cvm_auditar_conta(bpa, 1, "Empr.stimos", excluir = "Institui")
cvm_auditar_conta <- function(df, cd_cvm, padrao, excluir = NULL, exercicio = "ultimo") {
  alvo <- cd_cvm
  res <- df %>%
    filter(.data$cd_cvm == alvo,
           stringr::str_detect(ds_conta, stringr::regex(padrao, ignore_case = TRUE)),
           no_exercicio(ordem_exerc, exercicio))
  if (!is.null(excluir)) {
    res <- res %>% filter(!stringr::str_detect(ds_conta, stringr::regex(excluir, ignore_case = TRUE)))
  }
  res <- tibble::as_tibble(res) %>% select(cd_cvm, dt_fim_exerc, cd_conta, ds_conta, vl_conta)
  if (nrow(res) == 0) message("Nenhuma conta bateu no padr\u00E3o para cd_cvm = ", alvo)
  mantidas <- manter_nivel_mais_alto(res %>% filter(dplyr::coalesce(vl_conta, 0) != 0))
  attr(res, "mantidas") <- mantidas$cd_conta
  attr(res, "valor") <- sum(mantidas$vl_conta, na.rm = TRUE)
  class(res) <- c("cvm_auditoria", class(res))
  res
}

#' @export
print.cvm_auditoria <- function(x, ...) {
  tabela <- x
  class(tabela) <- setdiff(class(tabela), "cvm_auditoria")
  attr(tabela, "mantidas") <- NULL
  attr(tabela, "valor") <- NULL
  print(tabela, n = Inf, ...)
  if (nrow(x) > 0) {
    cat("\nContas mantidas por cvm_extrair_conta():", paste(attr(x, "mantidas"), collapse = ", "),
        "\nValor extra\u00EDdo:", format(attr(x, "valor")), "\n")
  }
  invisible(x)
}
