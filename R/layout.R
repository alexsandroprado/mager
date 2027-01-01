colunas_layout_empresas <- c("firma", "nome", "ano", "setor", "fonte", colunas_empresas)
colunas_layout_bancos <- c("firma", "nome", "ano", "fonte", "ativo_total", "carteira_credito",
                           "carteira_liquida", "pcld", "lucro_liquido")

dicionario_layout <- function() {
  tibble::tribble(
    ~aba, ~coluna, ~obrigatoria, ~descricao, ~conta_cvm,
    "empresas", "firma", "sim", "Identificador da empresa (c\u00F3digo CVM, ticker ou outro).", "CD_CVM",
    "empresas", "nome", "n\u00E3o", "Nome da empresa (informativo).", "DENOM_CIA",
    "empresas", "ano", "sim", "Ano de encerramento do exerc\u00EDcio (n\u00FAmero inteiro).", "",
    "empresas", "setor", "sim", "Setor usado para formar os grupos de estima\u00E7\u00E3o (setor-ano).", "SETOR_ATIV",
    "empresas", "fonte", "n\u00E3o", "\"con\" (consolidado) ou \"ind\" (individual). Quando muda entre dois anos, as varia\u00E7\u00F5es daquele ano n\u00E3o s\u00E3o calculadas.", "",
    "empresas", "ativo_total", "sim", "Ativo total no fim do exerc\u00EDcio.", "1",
    "empresas", "ativo_circulante", "DD/McNichols", "Ativo circulante.", "1.01",
    "empresas", "caixa", "DD/McNichols", "Caixa e equivalentes de caixa.", "1.01.01",
    "empresas", "aplicacoes_cp", "n\u00E3o", "Aplica\u00E7\u00F5es financeiras de curto prazo (vazio = 0).", "1.01.02",
    "empresas", "contas_receber", "sim", "Contas a receber (circulante).", "1.01.03",
    "empresas", "estoques", "Paulo/Roychowdhury", "Estoques do circulante e do realiz\u00E1vel a longo prazo (vazio em todos os anos da firma = 0; vazio em parte dos anos = ausente).", "1.01.04 + Estoques de 1.02.01",
    "empresas", "imobilizado", "sim", "Imobilizado (l\u00EDquido na DFP).", "1.02.03",
    "empresas", "intangivel", "Paulo", "Intang\u00EDvel (vazio em todos os anos da firma = 0).", "1.02.04",
    "empresas", "passivo_circulante", "DD/McNichols", "Passivo circulante.", "2.01",
    "empresas", "emprestimos_cp", "DD/McNichols", "Empr\u00E9stimos e financiamentos de curto prazo.", "2.01.04",
    "empresas", "receita", "sim", "Receita l\u00EDquida de vendas e servi\u00E7os do exerc\u00EDcio (12 meses).", "3.01",
    "empresas", "custo_vendas", "Paulo/Roychowdhury", "Custo dos bens e/ou servi\u00E7os vendidos (sinal da DRE ou positivo; usa-se o valor absoluto).", "3.02",
    "empresas", "despesas_vendas", "Paulo/Roychowdhury", "Despesas com vendas (sinal da DRE ou positivo; vazio em todos os anos da firma, ou coluna ausente, = 0).", "3.04.01",
    "empresas", "despesas_administrativas", "Paulo/Roychowdhury", "Despesas gerais e administrativas (sinal da DRE ou positivo; vazio em todos os anos da firma, ou coluna ausente, = 0).", "3.04.02",
    "empresas", "lucro_liquido", "sim", "Lucro ou preju\u00EDzo l\u00EDquido do exerc\u00EDcio.", "3.11",
    "empresas", "cfo", "sim", "Caixa l\u00EDquido das atividades operacionais.", "6.01",
    "bancos", "firma", "sim", "Identificador da institui\u00E7\u00E3o.", "CD_CVM",
    "bancos", "nome", "n\u00E3o", "Nome da institui\u00E7\u00E3o (informativo).", "DENOM_CIA",
    "bancos", "ano", "sim", "Ano de encerramento do exerc\u00EDcio.", "",
    "bancos", "fonte", "n\u00E3o", "\"con\" ou \"ind\". Quando muda entre dois anos, as varia\u00E7\u00F5es daquele ano n\u00E3o s\u00E3o calculadas.", "",
    "bancos", "ativo_total", "sim", "Ativo total.", "1",
    "bancos", "carteira_credito", "sim", "Carteira de cr\u00E9dito (opera\u00E7\u00F5es de cr\u00E9dito com clientes).", "por descri\u00E7\u00E3o",
    "bancos", "carteira_liquida", "n\u00E3o", "1 (ou sim) se a carteira est\u00E1 l\u00EDquida da provis\u00E3o; 0 (ou n\u00E3o) se bruta. Quando muda entre dois anos, a varia\u00E7\u00E3o da carteira daquele ano n\u00E3o \u00E9 calculada.", "por descri\u00E7\u00E3o",
    "bancos", "pcld", "sim", "Despesa de provis\u00E3o para cr\u00E9ditos de liquida\u00E7\u00E3o duvidosa no exerc\u00EDcio, com o sinal da DRE (despesa negativa). Se lan\u00E7ar como positiva, use pcld_positiva = TRUE.", "por descri\u00E7\u00E3o",
    "bancos", "lucro_liquido", "sim", "Lucro ou preju\u00EDzo l\u00EDquido do exerc\u00EDcio.", "por descri\u00E7\u00E3o"
  )
}

instrucoes_layout <- function() {
  tibble::tibble(instrucoes = c(
    "Layout para estimar os modelos de gerenciamento de resultados do pacote MAGER (Mensura\u00E7\u00E3o e An\u00E1lise do Gerenciamento de Resultados).",
    "1. Preencha uma linha por empresa e ano na aba 'empresas'. Para o modelo de PCLD discricion\u00E1ria de institui\u00E7\u00F5es financeiras, use a aba 'bancos'.",
    "2. N\u00E3o inclua bancos, seguradoras e outras institui\u00E7\u00F5es financeiras na aba 'empresas'.",
    "3. Use c\u00E9lulas num\u00E9ricas, sem separador de milhar digitado como texto. Os valores podem estar em reais ou em outra unidade (por exemplo, R$ mil), desde que seja a mesma em todas as linhas; os accruals discricion\u00E1rios n\u00E3o dependem da unidade, e s\u00F3 o coeficiente de 1/Ativo muda de escala.",
    "4. Fluxos (receita, custos, despesas, lucro, CFO, PCLD) s\u00E3o do exerc\u00EDcio completo de 12 meses; saldos (ativo, contas a receber etc.) s\u00E3o do fim do exerc\u00EDcio.",
    "5. Inclua o ano anterior ao primeiro ano do estudo (serve como t-1) e, para o McNichols e o Dechow-Dichev, o ano seguinte ao \u00FAltimo (CFO de t+1). Os modelos de Kang e Sivaramakrishnan, de Paulo e de Dechow et al. (2012) e os custos de produ\u00E7\u00E3o de Roychowdhury exigem tamb\u00E9m t-2: para cobrir o primeiro ano do estudo, inclua os dois anos anteriores.",
    "6. A aba 'dicionario' descreve cada coluna e indica a conta correspondente na DFP da CVM. Colunas extras s\u00E3o ignoradas.",
    "7. Depois de preencher, rode no R: res <- gr_layout_estimar(\"este_arquivo.xlsx\", arquivo_saida = \"resultados.xlsx\")",
    "8. Quando existe, a aba 'fontes_cvm' lista os arquivos da CVM de onde vieram os dados, com a data do download e o MD5 que identifica a vers\u00E3o de cada um. Mantenha-a no arquivo: ela passa para os resultados."
  ))
}

modelo_vazio <- function(colunas) {
  tipos <- lapply(colunas, function(v) {
    if (v %in% c("firma", "nome", "setor", "fonte")) character() else if (v == "ano") integer() else
      if (v == "carteira_liquida") logical() else double()
  })
  tibble::as_tibble(stats::setNames(tipos, colunas))
}

escrever_layout <- function(arquivo, empresas, bancos, sobrescrever, fontes = NULL) {
  if (file.exists(arquivo) && !sobrescrever) {
    stop("O arquivo ", arquivo, " j\u00E1 existe. Use sobrescrever = TRUE.", call. = FALSE)
  }
  abas <- list(instrucoes = instrucoes_layout(), empresas = empresas,
               bancos = bancos, dicionario = dicionario_layout())
  if (!is.null(fontes) && nrow(fontes) > 0) abas$fontes_cvm <- fontes_para_planilha(fontes)
  writexl::write_xlsx(abas, path = arquivo)
  invisible(arquivo)
}

# Datas como texto (UTC), para a planilha não depender do fuso do Excel.
fontes_para_planilha <- function(f) {
  f %>% mutate(across(c(baixado_em, conferido_em), ~ format(.x, "%Y-%m-%d %H:%M:%S", tz = "UTC")))
}

# Lê a aba fontes_cvm de um layout exportado por cvm_exportar_layout(), se
# houver.
ler_fontes_layout <- function(arquivo) {
  if (!tolower(tools::file_ext(arquivo)) %in% c("xlsx", "xls")) return(NULL)
  if (!"fontes_cvm" %in% readxl::excel_sheets(arquivo)) return(NULL)
  f <- readxl::read_excel(arquivo, sheet = "fontes_cvm", col_types = "text")
  if (!all(c("arquivo", "md5") %in% names(f))) return(NULL)
  f %>% mutate(ano = suppressWarnings(as.integer(ano)), tamanho_bytes = as.numeric(tamanho_bytes),
               across(c(baixado_em, conferido_em), ~ as.POSIXct(.x, tz = "UTC")))
}

#' Gera o layout de planilha para estimar os modelos
#'
#' Cria um arquivo Excel com as abas `instrucoes`, `empresas` (dados para os
#' modelos de accruals), `bancos` (dados para o modelo de PCLD
#' discricionária) e `dicionario` (descrição de cada coluna e conta
#' correspondente na DFP). Depois de preenchido, o arquivo é lido por
#' [gr_layout_estimar()]. O layout permite usar dados de outras fontes
#' (Economatica, Refinitiv, IF.data) ou completar e corrigir os dados da CVM
#' exportados por [cvm_exportar_layout()].
#'
#' @param arquivo Caminho do arquivo `.xlsx`.
#' @param exemplo Se `TRUE`, preenche as abas com dados simulados de
#'   [gr_dados_exemplo()].
#' @param sobrescrever Se `TRUE`, substitui um arquivo existente.
#' @return Caminho do arquivo (invisível).
#' @export
#' @examples
#' arq <- tempfile(fileext = ".xlsx")
#' gr_layout_modelo(arq, exemplo = TRUE)
gr_layout_modelo <- function(arquivo = "layout_gerenciamento.xlsx", exemplo = FALSE,
                             sobrescrever = FALSE) {
  if (exemplo) {
    emp <- gr_dados_exemplo("empresas")[, colunas_layout_empresas]
    ban <- gr_dados_exemplo("bancos")
    ban$carteira_liquida <- NA
    ban <- ban[, colunas_layout_bancos]
  } else {
    emp <- modelo_vazio(colunas_layout_empresas)
    ban <- modelo_vazio(colunas_layout_bancos)
  }
  escrever_layout(arquivo, emp, ban, sobrescrever)
}

# Separador decimal de uma coluna de textos. Valores com ponto e vírgula
# decidem pelo último separador ("1.234,56" ou "1,234.56"); só com vírgula,
# a vírgula é decimal, salvo se todos tiverem a forma de milhar com dois ou
# mais grupos ("1,234,567"); só com ponto, o ponto é decimal, salvo se todos
# tiverem a forma de milhar ("1.234.567"). Quando todos têm um único grupo de
# três dígitos ("123.456"), a escolha é ambígua e vale `ambiguo`.
detectar_decimal <- function(txt, ambiguo = ".") {
  v <- txt[!is.na(txt)]
  if (length(v) == 0) return(".")
  virg <- grepl(",", v, fixed = TRUE)
  pto <- grepl(".", v, fixed = TRUE)
  if (any(virg & pto)) {
    ultimo <- sub("^.*([.,])[^.,]*$", "\\1", v[virg & pto])
    return(names(which.max(table(ultimo))))
  }
  milhar <- function(sep, grupos) {
    grepl(paste0("^[-+]?[0-9]{1,3}(\\", sep, "[0-9]{3}){", grupos, ",}$"), v)
  }
  if (any(virg)) {
    if (all(milhar(",", 1)[virg]) && any(milhar(",", 2)[virg])) return(".")
    return(",")
  }
  if (any(pto)) {
    if (!all(milhar(".", 1)[pto])) return(".")
    if (any(milhar(".", 2)[pto])) return(",")
    return(ambiguo)
  }
  "."
}

# Converte uma coluna lida célula a célula (readxl, col_types = "list"):
# células numéricas ficam como estão; só as de texto passam por
# para_numero(), com o separador detectado entre elas.
desfazer_celulas <- function(x, numerica, coluna, decimal = NULL, ambiguo = ".") {
  vazio <- vapply(x, function(e) length(e) == 0 || (length(e) == 1 && is.na(e)), logical(1))
  texto <- !vazio & vapply(x, is.character, logical(1))
  if (numerica) {
    out <- rep(NA_real_, length(x))
    num <- !vazio & !texto
    out[num] <- vapply(x[num], function(e) as.numeric(e)[1], numeric(1))
    if (any(texto)) out[texto] <- para_numero(unlist(x[texto]), coluna, decimal, ambiguo)
    return(out)
  }
  # Colunas de identificação (firma, setor etc.): numéricas se todas as
  # células forem números (como o readxl faria); texto se houver texto.
  if (!any(texto)) {
    out <- rep(NA_real_, length(x))
    out[!vazio] <- vapply(x[!vazio], function(e) as.numeric(e)[1], numeric(1))
    return(out)
  }
  out <- rep(NA_character_, length(x))
  out[!vazio] <- vapply(x[!vazio], function(e) {
    if (is.numeric(e)) format(e, scientific = FALSE, trim = TRUE, digits = 15) else as.character(e)[1]
  }, character(1))
  out
}

# Converte 1/0, TRUE/FALSE, sim/não (ou s/n) em lógico; vazio vira NA.
para_logico <- function(x, coluna) {
  if (is.logical(x)) return(x)
  t <- tolower(stringr::str_trim(as.character(x)))
  out <- rep(NA, length(t))
  out[t %in% c("1", "true", "verdadeiro", "sim", "s")] <- TRUE
  out[t %in% c("0", "false", "falso", "nao", "n\u00E3o", "n")] <- FALSE
  ruim <- !is.na(t) & t != "" & is.na(out)
  if (any(ruim)) {
    stop("Layout: valores n\u00E3o reconhecidos na coluna '", coluna, "' (use 1/0 ou sim/n\u00E3o): ",
         paste(utils::head(unique(x[ruim]), 3), collapse = ", "), call. = FALSE)
  }
  out
}

# Converte para número: aceita células numéricas e textos com separador de
# milhar, "R$", espaços e negativos entre parênteses. Com decimal = NULL, o
# separador é detectado em cada coluna (ver detectar_decimal()).
para_numero <- function(x, coluna, decimal = NULL, ambiguo = ".") {
  if (is.numeric(x)) return(as.numeric(x))
  txt <- stringr::str_trim(as.character(x))
  txt <- gsub("R\\$|\\s|\u00A0", "", txt)
  txt <- sub("^\\((.*)\\)$", "-\\1", txt)
  txt <- gsub("\u2212", "-", txt)
  txt[txt %in% c("", "NA", "-")] <- NA
  if (is.null(decimal)) decimal <- detectar_decimal(txt, ambiguo)
  limpo <- if (decimal == ",") {
    stringr::str_replace_all(stringr::str_remove_all(txt, "\\."), ",", ".")
  } else {
    stringr::str_remove_all(txt, ",")
  }
  num <- suppressWarnings(as.numeric(limpo))
  falhas <- sum(is.na(num) & !is.na(txt))
  if (falhas > 0) warning(falhas, " valores n\u00E3o num\u00E9ricos na coluna '", coluna, "' viraram NA.",
                          call. = FALSE)
  num
}

#' Lê e valida uma aba do layout preenchido
#'
#' @param arquivo Arquivo `.xlsx` do layout ou um `.csv` com as mesmas colunas
#'   de uma das abas.
#' @param aba `"empresas"` ou `"bancos"`. Em CSV, indica o tipo de tabela.
#' @param decimal Separador decimal de células de texto (`","` ou `"."`). Com
#'   `NULL` (padrão), é detectado em cada coluna: em valores com ponto e
#'   vírgula ("1.234,56" ou "1,234.56"), o último separador é o decimal; só
#'   com vírgula, a vírgula é decimal; valores como "1.234.567" são lidos
#'   com ponto de milhar. Valores ambíguos como "123.456" são lidos com ponto
#'   de milhar em CSV separado por ";" (padrão do Excel em português) e com
#'   ponto decimal nos demais casos; nesses casos, informe `decimal`.
#' @return Tibble validado, ou `NULL` se a aba não existir ou estiver vazia.
#' @export
#' @examples
#' arq <- tempfile(fileext = ".xlsx")
#' gr_layout_modelo(arq, exemplo = TRUE)
#' emp <- gr_layout_ler(arq, "empresas")
gr_layout_ler <- function(arquivo, aba = c("empresas", "bancos"), decimal = NULL) {
  aba <- match.arg(aba)
  if (!file.exists(arquivo)) stop("Arquivo n\u00E3o encontrado: ", arquivo, call. = FALSE)
  ext <- tolower(tools::file_ext(arquivo))
  if (ext %in% c("xlsx", "xls")) {
    if (!aba %in% readxl::excel_sheets(arquivo)) return(NULL)
    # Lê célula a célula: se a coluna for lida como texto por causa de uma
    # única célula digitada como texto, as células numéricas viram textos
    # com ponto decimal ("1019966016.0123"), e a detecção do separador as
    # leria com o ponto como milhar. Assim, só as células de texto passam
    # pela conversão.
    dados <- readxl::read_excel(arquivo, sheet = aba, col_types = "list")
    ambiguo <- "."
  } else if (ext == "csv") {
    primeira <- readLines(arquivo, n = 1, warn = FALSE)
    delim <- if (grepl(";", primeira)) ";" else ","
    # O Excel em português salva CSV em Windows-1252 por padrão; lido como
    # UTF-8, os acentos de nomes e setores seriam corrompidos.
    bytes <- readBin(arquivo, "raw", file.info(arquivo)$size)
    codificacao <- if (validUTF8(rawToChar(bytes[bytes != as.raw(0)]))) "UTF-8" else "windows-1252"
    dados <- readr::read_delim(arquivo, delim = delim, progress = FALSE,
                               col_types = readr::cols(.default = readr::col_character()),
                               locale = readr::locale(encoding = codificacao))
    # CSV com ";" é o padrão do Excel em português: "123.456" é milhar.
    ambiguo <- if (delim == ";") "," else "."
  } else {
    stop("Formato n\u00E3o suportado: use .xlsx ou .csv.", call. = FALSE)
  }
  names(dados) <- stringr::str_replace_all(tolower(stringr::str_trim(names(dados))), "\\s+", "_")
  dados <- dados[rowSums(!is.na(dados)) > 0, ]
  if (nrow(dados) == 0) return(NULL)
  numericas_todas <- c(if (aba == "empresas") colunas_empresas else colunas_bancos, "ano")
  for (v in names(dados)) {
    if (is.list(dados[[v]])) {
      dados[[v]] <- desfazer_celulas(dados[[v]], v %in% numericas_todas, v, decimal, ambiguo)
    }
  }

  obrig <- if (aba == "empresas") colunas_obrigatorias_empresas else
    c("firma", "ano", "ativo_total", "carteira_credito", "pcld", "lucro_liquido")
  exigir_colunas(dados, obrig, paste0("Layout (aba '", aba, "')"))
  numericas <- intersect(if (aba == "empresas") colunas_empresas else colunas_bancos, names(dados))
  for (v in numericas) dados[[v]] <- para_numero(dados[[v]], v, decimal, ambiguo)

  ano_num <- para_numero(dados$ano, "ano", decimal, ambiguo)
  if (any(is.na(ano_num)) || any(ano_num != round(ano_num))) {
    stop("Layout: a coluna 'ano' deve ter s\u00F3 n\u00FAmeros inteiros, sem vazios.", call. = FALSE)
  }
  dados$ano <- as.integer(ano_num)
  if (any(is.na(dados$firma))) stop("Layout: h\u00E1 linhas sem 'firma'.", call. = FALSE)
  if (aba == "empresas") {
    sem_setor <- which(is.na(dados$setor) | dados$setor == "")
    if (length(sem_setor) > 0) {
      stop("Layout: 'setor' vazio em ", length(sem_setor), " linhas (ex.: linha ",
           sem_setor[1] + 1, " da planilha).", call. = FALSE)
    }
    dados$setor <- as.character(dados$setor)
  }
  if ("fonte" %in% names(dados)) {
    dados$fonte <- tolower(stringr::str_trim(as.character(dados$fonte)))
    dados$fonte[dados$fonte %in% ""] <- NA
    ruins <- setdiff(unique(stats::na.omit(dados$fonte)), c("con", "ind"))
    if (length(ruins) > 0) {
      stop("Layout: a coluna 'fonte' aceita s\u00F3 \"con\" ou \"ind\" (encontrado: ",
           paste(utils::head(ruins, 3), collapse = ", "), ").", call. = FALSE)
    }
    if (all(is.na(dados$fonte))) dados$fonte <- NULL
  }
  if ("carteira_liquida" %in% names(dados)) {
    dados$carteira_liquida <- para_logico(dados$carteira_liquida, "carteira_liquida")
    if (all(is.na(dados$carteira_liquida))) dados$carteira_liquida <- NULL
  }
  exigir_firma_ano_unico(dados, paste0("Layout (aba '", aba, "')"))
  tibble::as_tibble(dados)
}

#' Estima todos os modelos a partir do layout preenchido
#'
#' Lê as abas `empresas` e `bancos` do layout ([gr_layout_modelo()]) e estima,
#' respectivamente, todos os modelos de accruals ([gr_estimar_todos()]) e o
#' modelo de PCLD discricionária ([gr_dllp()]). Abas vazias são ignoradas.
#'
#' @param arquivo Layout preenchido (`.xlsx`) ou CSV com as colunas da aba
#'   `empresas`.
#' @param arquivo_saida Se informado, grava os resultados em Excel com
#'   [gr_exportar_resultados()].
#' @inheritParams gr_estimar_todos
#' @inheritParams gr_preparar_dllp
#' @inheritParams gr_layout_ler
#' @return Objeto da classe `gr_layout_resultado`: lista com `empresas`
#'   (`gr_resultado` ou `NULL`) e `bancos` (`gr_dllp` ou `NULL`).
#' @export
#' @examples
#' arq <- tempfile(fileext = ".xlsx")
#' gr_layout_modelo(arq, exemplo = TRUE)
#' res <- gr_layout_estimar(arq)
#' res
gr_layout_estimar <- function(arquivo, arquivo_saida = NULL, exigir_receita_positiva = TRUE,
                              winsorizar = 0.01, n_min = 10, f_min = 10, cd_min = 7.03,
                              criterio_iv = c("ambos", "cragg_donald", "f_individual"),
                              n_min_paulo = 30, pcld_positiva = FALSE, carteira_min = 0.05,
                              decimal = NULL) {
  criterio_iv <- match.arg(criterio_iv)
  fontes <- ler_fontes_layout(arquivo)
  emp <- gr_layout_ler(arquivo, "empresas", decimal)
  eh_xlsx <- tolower(tools::file_ext(arquivo)) %in% c("xlsx", "xls")
  ban <- if (eh_xlsx) gr_layout_ler(arquivo, "bancos", decimal) else NULL
  if (is.null(emp) && is.null(ban)) stop("O layout n\u00E3o tem dados preenchidos.", call. = FALSE)

  res_emp <- if (!is.null(emp)) {
    message("Estimando os modelos de accruals (", nrow(emp), " linhas na aba 'empresas')...")
    gr_estimar_todos(emp, exigir_receita_positiva = exigir_receita_positiva,
                     winsorizar = winsorizar, n_min = n_min, f_min = f_min, cd_min = cd_min,
                     criterio_iv = criterio_iv, n_min_paulo = n_min_paulo)
  }
  res_ban <- if (!is.null(ban)) {
    message("Estimando o modelo de PCLD discricion\u00E1ria (", nrow(ban), " linhas na aba 'bancos')...")
    tryCatch(gr_dllp(ban, pcld_positiva = pcld_positiva, carteira_min = carteira_min,
                     winsorizar = winsorizar),
             error = function(e) {
               warning("Modelo de PCLD n\u00E3o estimado: ", conditionMessage(e), call. = FALSE)
               NULL
             })
  }
  if (!is.null(fontes)) {
    if (!is.null(res_emp)) res_emp$fontes_cvm <- fontes
    if (!is.null(res_ban)) res_ban$fontes_cvm <- fontes
  }
  out <- structure(list(empresas = res_emp, bancos = res_ban), class = "gr_layout_resultado")
  if (!is.null(arquivo_saida)) gr_exportar_resultados(out, arquivo_saida)
  out
}

#' @export
print.gr_layout_resultado <- function(x, ...) {
  if (!is.null(x$empresas)) print(x$empresas) else cat("Aba 'empresas': sem resultados.\n")
  cat("\n")
  if (!is.null(x$bancos)) print(x$bancos) else cat("Aba 'bancos': sem resultados.\n")
  invisible(x)
}

# Coeficientes de vários modelos, sem os efeitos fixos.
tabela_coeficientes <- function(modelos, vcovs) {
  dplyr::bind_rows(purrr::imap(modelos, function(m, nome) {
    ct <- coef_agrupado(m, vcovs[[nome]])
    ct <- ct[!startsWith(ct$termo, "factor("), ]
    tibble::as_tibble(cbind(modelo = nome, ct, n_obs = stats::nobs(m)))
  }))
}

#' Grava os resultados em Excel
#'
#' Grava, em abas separadas, os accruals discricionários e as atividades
#' reais anormais por firma-ano (aba `accruals_discricionarios`), a
#' qualidade dos accruals e as medidas de suavização por firma (abas
#' `qualidade_accruals` e `suavizacao`), os coeficientes dos modelos agrupados
#' (com erros-padrão agrupados por firma), o diagnóstico de instrumentos
#' fracos de cada grupo do modelo de Kang e Sivaramakrishnan (aba
#' `instrumentos_ks`) e, se houver, a provisão discricionária dos bancos.
#' Com um objeto de [gr_testar_modelos()], grava as abas `especificacao` e
#' `poder`; com um de [gr_descontinuidade()], [gr_descritiva()] ou
#' [gr_teste_reversao()], uma aba para cada tabela. Quando os dados vieram da CVM, a aba `fontes_cvm` lista os
#' arquivos usados e o identificador (MD5) da versão de cada um (ver
#' [cvm_fontes()]).
#'
#' @param resultado Objeto de [gr_estimar_todos()], [gr_dllp()],
#'   [gr_layout_estimar()], [gr_testar_modelos()], [gr_descontinuidade()],
#'   [gr_descritiva()] ou [gr_teste_reversao()].
#' @param arquivo Caminho do arquivo `.xlsx`.
#' @return Caminho do arquivo (invisível).
#' @export
#' @examples
#' res <- gr_estimar_todos(gr_dados_exemplo())
#' gr_exportar_resultados(res, tempfile(fileext = ".xlsx"))
gr_exportar_resultados <- function(resultado, arquivo) {
  fontes <- cvm_fontes(resultado)
  if (inherits(resultado, "gr_testes")) {
    abas <- list(especificacao = resultado$especificacao, poder = resultado$poder)
    if (!is.null(fontes) && nrow(fontes) > 0) abas$fontes_cvm <- fontes_para_planilha(fontes)
    writexl::write_xlsx(abas, path = arquivo)
    message("Resultados gravados em ", arquivo)
    return(invisible(arquivo))
  }
  if (inherits(resultado, c("gr_descontinuidade", "gr_descritiva", "gr_reversao"))) {
    nomes <- if (inherits(resultado, "gr_descontinuidade")) c("teste", "intervalos", "sensibilidade") else
      if (inherits(resultado, "gr_reversao")) "teste" else c("descritivas", "correlacoes", "diferencas")
    abas <- purrr::compact(unclass(resultado)[nomes])
    if (!is.null(fontes) && nrow(fontes) > 0) abas$fontes_cvm <- fontes_para_planilha(fontes)
    writexl::write_xlsx(abas, path = arquivo)
    message("Resultados gravados em ", arquivo)
    return(invisible(arquivo))
  }
  emp <- if (inherits(resultado, "gr_resultado")) resultado else resultado$empresas
  ban <- if (inherits(resultado, "gr_dllp")) resultado else resultado$bancos
  abas <- list()
  if (!is.null(emp)) {
    abas$accruals_discricionarios <- emp$da
    abas$qualidade_accruals <- emp$aq
    if (!is.null(emp$suavizacao)) abas$suavizacao <- emp$suavizacao
    abas$coeficientes <- tabela_coeficientes(emp$modelos, emp$vcov)
    if (!is.null(emp$diagnostico_ks) && nrow(emp$diagnostico_ks) > 0) {
      abas$instrumentos_ks <- emp$diagnostico_ks
    }
  }
  if (!is.null(ban)) {
    abas$pcld_discricionaria <- ban$dados %>%
      select(dplyr::any_of(c("firma", "nome", "ano")), pcld_esc, dcarteira_esc, lucropre_esc, dllp)
    abas$coeficientes_pcld <- tabela_coeficientes(
      stats::setNames(list(ban$modelo), "PCLD discricion\u00E1ria"),
      stats::setNames(list(ban$vcov), "PCLD discricion\u00E1ria"))
  }
  if (length(abas) == 0) stop("Nada a exportar.", call. = FALSE)
  if (!is.null(fontes) && nrow(fontes) > 0) abas$fontes_cvm <- fontes_para_planilha(fontes)
  writexl::write_xlsx(abas, path = arquivo)
  message("Resultados gravados em ", arquivo)
  invisible(arquivo)
}

#' Exporta os dados da CVM no formato do layout
#'
#' Monta os painéis de empresas ([cvm_painel()]) e de instituições
#' financeiras ([cvm_painel_financeiras()]) e grava-os no formato do layout
#' de [gr_layout_modelo()]. O arquivo pode ser conferido, completado (por
#' exemplo, com carteira e PCLD de bancos obtidas no IF.data) ou corrigido
#' antes de ser estimado com [gr_layout_estimar()].
#'
#' Os argumentos `valores` e `ativo_minimo` têm o mesmo efeito que em
#' [cvm_painel()]; `valores` vale só para a aba `empresas`, pois o painel de
#' instituições financeiras usa sempre os valores originais.
#'
#' @inheritParams cvm_painel
#' @param arquivo Caminho do arquivo `.xlsx`.
#' @param incluir_bancos Se `TRUE`, preenche também a aba `bancos`.
#' @param sobrescrever Se `TRUE`, substitui um arquivo existente.
#' @return Lista com os painéis `empresas` e `bancos` (invisível).
#' @export
#' @examples
#' \dontrun{
#' cvm_exportar_layout(2014:2025, "dados_cvm.xlsx")
#' res <- gr_layout_estimar("dados_cvm.xlsx", arquivo_saida = "resultados.xlsx")
#' }
cvm_exportar_layout <- function(anos, arquivo = "layout_gerenciamento_cvm.xlsx",
                                tipo = c("con_ind", "con", "ind"), apenas_categoria_A = TRUE,
                                incluir_bancos = TRUE, pasta = cvm_pasta_cache(), baixar = TRUE,
                                sobrescrever = FALSE,
                                valores = c("originais", "reapresentados"), ativo_minimo = 1000) {
  tipo <- match.arg(tipo)
  valores <- match.arg(valores)
  checar_ativo_minimo(ativo_minimo)
  if (file.exists(arquivo) && !sobrescrever) {
    stop("O arquivo ", arquivo, " j\u00E1 existe. Use sobrescrever = TRUE.", call. = FALSE)
  }
  p <- cvm_painel(anos, tipo, apenas_categoria_A, pasta, baixar,
                  valores = valores, ativo_minimo = ativo_minimo)
  fontes <- cvm_fontes(p)
  emp <- p %>%
    filter(!eh_financeira) %>%
    select(dplyr::all_of(colunas_layout_empresas), setor_cadastro)
  ban <- if (incluir_bancos && any(p$eh_financeira)) {
    cvm_painel_financeiras(anos, unique(p$firma[p$eh_financeira]), tipo, pasta, baixar,
                           ativo_minimo = ativo_minimo) %>%
      select(dplyr::all_of(colunas_layout_bancos))
  } else {
    modelo_vazio(colunas_layout_bancos)
  }
  escrever_layout(arquivo, emp, ban, sobrescrever, fontes)
  message("Layout gravado em ", arquivo, " (", nrow(emp), " linhas de empresas, ",
          nrow(ban), " de bancos).")
  invisible(list(empresas = emp, bancos = ban))
}
