url_dfp <- "https://dados.cvm.gov.br/dados/CIA_ABERTA/DOC/DFP/DADOS/dfp_cia_aberta_%d.zip"
url_cadastro <- "https://dados.cvm.gov.br/dados/CIA_ABERTA/CAD/DADOS/cad_cia_aberta.csv"

#' Pasta onde os arquivos da CVM ficam guardados
#'
#' Por padrão, os arquivos baixados ficam na pasta de cache do usuário
#' definida pelo R ([tools::R_user_dir()]), para não serem baixados de novo a
#' cada sessão. Para usar outra pasta em todas as funções, defina
#' `options(MAGER.pasta = "caminho")`; com `options(MAGER.pasta = tempdir())`,
#' os arquivos ficam numa pasta temporária, apagada ao fim da sessão.
#'
#' @section Espaço ocupado:
#' Cada DFP anual compactada tem de 9 a 14 MB (cerca de 140 MB para as DFPs
#' de 2014 a 2025), e o cadastro de companhias, cerca de 1,5 MB. Arquivos
#' desatualizados são substituídos pela versão nova, e não acumulados (ver
#' [cvm_baixar_dfp()]). Para ver o que está guardado, use [cvm_fontes()]; para
#' remover arquivos, [cvm_limpar_cache()].
#'
#' @return Caminho da pasta (texto).
#' @export
#' @examples
#' cvm_pasta_cache()
cvm_pasta_cache <- function() {
  getOption("MAGER.pasta", tools::R_user_dir("MAGER", which = "cache"))
}

#' Remove os arquivos da CVM guardados pelo pacote
#'
#' Apaga da pasta de cache as DFPs dos anos indicados (todas, por padrão) e,
#' se pedido, o cadastro de companhias, junto com as anotações
#' correspondentes no registro de downloads (ver [cvm_fontes()]). Quando a
#' pasta fica vazia, ela também é removida. Os arquivos são baixados de novo
#' quando forem necessários.
#'
#' Antes de limpar, guarde a tabela de [cvm_fontes()] dos resultados que
#' precisarão ser reproduzidos: com os arquivos apagados, a versão usada só
#' poderá ser conferida contra uma cópia guardada à parte.
#'
#' @param anos Anos das DFPs a remover. Se `NULL` (padrão), remove todas.
#' @param cadastro Se `TRUE`, remove também o cadastro de companhias. Por
#'   padrão, só quando `anos` é `NULL`.
#' @param pasta Pasta dos arquivos. Padrão: [cvm_pasta_cache()].
#' @param perguntar Se `TRUE` (padrão em sessões interativas), pede
#'   confirmação antes de apagar.
#' @return Vetor com os caminhos dos arquivos removidos, de forma invisível.
#' @export
#' @examples
#' pasta <- file.path(tempdir(), "cache_exemplo")
#' dir.create(pasta)
#' writeLines("x", file.path(pasta, "dfp_cia_aberta_2023.zip"))
#' writeLines("x", file.path(pasta, "dfp_cia_aberta_2024.zip"))
#' cvm_limpar_cache(2023, pasta = pasta, perguntar = FALSE)
#' cvm_limpar_cache(pasta = pasta, perguntar = FALSE)
cvm_limpar_cache <- function(anos = NULL, cadastro = is.null(anos), pasta = cvm_pasta_cache(),
                             perguntar = interactive()) {
  nada <- function(msg) {
    message(msg)
    invisible(character())
  }
  if (!dir.exists(pasta)) return(nada(paste0("A pasta ", pasta, " n\u00E3o existe.")))
  alvo <- if (is.null(anos)) {
    list.files(pasta, "^dfp_cia_aberta_[0-9]{4}\\.zip$", full.names = TRUE)
  } else {
    caminho_dfp(anos, pasta)
  }
  if (cadastro) alvo <- c(alvo, file.path(pasta, "cad_cia_aberta.csv"))
  alvo <- alvo[file.exists(alvo)]
  if (length(alvo) == 0) return(nada(paste0("Nenhum arquivo a remover em ", pasta, ".")))
  mb <- sum(file.size(alvo)) / 1024^2
  if (perguntar) {
    ok <- utils::askYesNo(sprintf("Remover %d arquivo(s) (%.1f MB) de %s?", length(alvo), mb, pasta))
    if (!isTRUE(ok)) return(nada("Nada foi removido."))
  }
  removido <- alvo[file.remove(alvo)]
  reg <- ler_registro(pasta)
  if (nrow(reg) > 0) {
    reg <- reg[!reg$arquivo %in% basename(removido), , drop = FALSE]
    if (nrow(reg) > 0) {
      utils::write.csv(reg, arquivo_registro(pasta), row.names = FALSE)
    } else {
      unlink(arquivo_registro(pasta))
    }
  }
  if (length(list.files(pasta, all.files = TRUE, no.. = TRUE)) == 0) unlink(pasta, recursive = TRUE)
  message(length(removido), " arquivo(s) removido(s) (", format(round(mb, 1), nsmall = 1),
          " MB liberados).")
  invisible(removido)
}

caminho_dfp <- function(ano, pasta) {
  file.path(pasta, sprintf("dfp_cia_aberta_%d.zip", ano))
}

# Baixa para um arquivo temporário na mesma pasta e só substitui o destino se
# o download terminar bem: uma falha (por exemplo, sem internet) nunca apaga
# a versão já baixada.
baixar_arquivo <- function(url, destino, quiet) {
  op <- options(timeout = max(600, getOption("timeout")))
  on.exit(options(op), add = TRUE)
  tmp <- tempfile("parcial_", tmpdir = dirname(destino))
  on.exit(unlink(tmp), add = TRUE)
  ok <- tryCatch({
    status <- suppressWarnings(utils::download.file(url, tmp, mode = "wb", quiet = quiet))
    status == 0 && file.exists(tmp) && file.size(tmp) > 0
  }, error = function(e) FALSE)
  if (!ok) {
    warning("Falha ao baixar ", url, call. = FALSE)
    return(FALSE)
  }
  file.rename(tmp, destino) || file.copy(tmp, destino, overwrite = TRUE)
}

# Data da última modificação do arquivo no servidor (cabeçalho
# Last-Modified), ou NA se não for possível consultar (sem rede, proxy etc.).
data_servidor <- function(url) {
  h <- tryCatch(curlGetHeaders(url, timeout = 30L), error = function(e) NULL)
  if (is.null(h) || !identical(as.integer(attr(h, "status")), 200L)) return(as.POSIXct(NA))
  lm <- grep("^last-modified:", h, ignore.case = TRUE, value = TRUE)
  if (length(lm) == 0) return(as.POSIXct(NA))
  # "Sun, 29 Nov 2026 10:37:08 GMT": nomes de mês em inglês, lidos sem
  # depender da localidade do sistema.
  partes <- strsplit(trimws(sub("^[^:]+:", "", lm[1])), "[ ,:]+")[[1]]
  if (length(partes) < 7) return(as.POSIXct(NA))
  mes <- match(tolower(partes[3]), c("jan", "feb", "mar", "apr", "may", "jun",
                                     "jul", "aug", "sep", "oct", "nov", "dec"))
  if (is.na(mes)) return(as.POSIXct(NA))
  as.POSIXct(sprintf("%s-%02d-%02d %s:%s:%s", partes[4], mes, as.integer(partes[2]),
                     partes[5], partes[6], partes[7]), tz = "GMT")
}

# Decide se o arquivo local deve ser baixado de novo. Arquivo ausente: sim.
# Arquivo com até `max_idade_dias` dias: não. Mais antigo: consulta a data
# do arquivo no servidor e baixa só se houver versão mais nova (a CVM
# atualiza toda semana os arquivos dos últimos cinco anos, e o cadastro todo
# dia). Se a consulta falhar, baixa de novo apenas os arquivos `recente`.
# Quando o servidor não tem versão nova, a data do arquivo local é renovada,
# para não repetir a consulta antes de `max_idade_dias`.
desatualizado <- function(arquivo, recente, max_idade_dias, url = NULL,
                          consultar = data_servidor) {
  if (!file.exists(arquivo)) return(TRUE)
  if (is.null(max_idade_dias) || !is.finite(max_idade_dias)) return(FALSE)
  local <- file.mtime(arquivo)
  if (as.numeric(difftime(Sys.time(), local, units = "days")) <= max_idade_dias) return(FALSE)
  servidor <- if (is.null(url)) as.POSIXct(NA) else consultar(url)
  if (is.na(servidor)) return(isTRUE(recente))
  if (servidor > local) return(TRUE)
  try(Sys.setFileTime(arquivo, Sys.time()), silent = TRUE)
  FALSE
}

# Anos cujos arquivos a CVM ainda atualiza (o corrente e os quatro anteriores).
ano_recente <- function(ano) ano >= as.integer(format(Sys.Date(), "%Y")) - 4L

# A DFP é entregue em até três meses após o encerramento do exercício
# (Resolução CVM nº 80/2022, art. 30): o arquivo do ano corrente está sempre
# incompleto, e o do ano anterior, até abril. Avisa uma vez por sessão.
avisos_dfp <- new.env(parent = emptyenv())

avisar_dfp_incompleta <- function(anos, hoje = Sys.Date()) {
  ano_atual <- as.integer(format(hoje, "%Y"))
  mes <- as.integer(format(hoje, "%m"))
  incompletos <- anos[anos >= ano_atual | (anos == ano_atual - 1 & mes <= 4)]
  incompletos <- incompletos[!as.character(incompletos) %in% ls(avisos_dfp)]
  if (length(incompletos) == 0) return(invisible(integer()))
  for (a in incompletos) assign(as.character(a), TRUE, envir = avisos_dfp)
  message("A DFP de ", paste(sort(incompletos), collapse = " e "), " ainda est\u00E1 incompleta: ",
          "as companhias t\u00EAm at\u00E9 tr\u00EAs meses ap\u00F3s o encerramento do exerc\u00EDcio ",
          "para entreg\u00E1-la (at\u00E9 o fim de mar\u00E7o, quando o exerc\u00EDcio termina em dezembro).")
  invisible(incompletos)
}

#' Baixa as Demonstrações Financeiras Padronizadas (DFP) da CVM
#'
#' Baixa, do Portal de Dados Abertos da CVM, o arquivo anual compactado da
#' DFP de cada ano pedido. Cada arquivo traz, em CSV, o Balanço Patrimonial
#' Ativo (BPA) e Passivo (BPP), a DRE, a DFC pelos métodos direto (DFC_MD) e
#' indireto (DFC_MI) e as demais demonstrações, nas versões consolidada
#' (`_con`) e individual (`_ind`).
#'
#' @section Atualização:
#' A CVM continua atualizando os arquivos depois de publicados (entregas
#' tardias e reapresentações): os dos últimos cinco anos são regravados toda
#' semana. Por isso, quando um arquivo já baixado tem mais de
#' `max_idade_dias` dias, o pacote consulta a data do arquivo no servidor e
#' baixa de novo só se houver versão mais nova. Se a consulta não for
#' possível, são baixados de novo os arquivos do ano corrente e dos quatro
#' anteriores. Se o novo download falhar, a versão já baixada é mantida.
#' Para mudar o prazo em todas as funções, use
#' `options(MAGER.max_idade_dias = 60)`; para nunca atualizar, `Inf`.
#'
#' Cada download bem-sucedido é anotado no arquivo `MAGER_downloads.csv` da
#' pasta (data e hora, endereço, tamanho e MD5), e os painéis guardam a lista
#' dos arquivos usados (ver [cvm_fontes()]).
#'
#' @param anos Vetor de anos (ex.: `2014:2023`).
#' @param pasta Pasta onde guardar os arquivos. Padrão: [cvm_pasta_cache()].
#' @param sobrescrever Se `TRUE`, baixa de novo todos os arquivos pedidos.
#' @param max_idade_dias Idade, em dias, a partir da qual um arquivo já
#'   baixado é conferido no site da CVM e, se houver versão mais nova,
#'   baixado de novo (vale para todos os anos; ver a seção Atualização).
#' @param quiet Se `TRUE`, não mostra a barra de progresso do download.
#' @return Vetor nomeado (por ano) com o caminho de cada arquivo, ou `NA`
#'   quando o arquivo não está disponível. Retornado de forma invisível.
#' @export
#' @examples
#' \dontrun{
#' # Cada DFP anual tem de 9 a 14 MB
#' cvm_baixar_dfp(2022:2023)
#' }
cvm_baixar_dfp <- function(anos, pasta = cvm_pasta_cache(), sobrescrever = FALSE,
                           max_idade_dias = getOption("MAGER.max_idade_dias", 30),
                           quiet = TRUE) {
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)
  caminhos <- vapply(anos, function(a) {
    destino <- caminho_dfp(a, pasta)
    existe <- file.exists(destino)
    if (!sobrescrever && !desatualizado(destino, ano_recente(a), max_idade_dias,
                                        url = sprintf(url_dfp, a))) return(destino)
    message(if (existe) "Atualizando" else "Baixando", " DFP ", a, "...")
    ok <- baixar_arquivo(sprintf(url_dfp, a), destino, quiet)
    if (ok) registrar_download(destino, sprintf(url_dfp, a))
    if (!ok && existe) message("Mantida a vers\u00E3o j\u00E1 baixada da DFP ", a, ".")
    if (file.exists(destino)) destino else NA_character_
  }, character(1))
  names(caminhos) <- anos
  invisible(caminhos)
}

#' Baixa o cadastro de companhias abertas da CVM
#'
#' O cadastro traz, entre outros campos, o setor de atividade (`SETOR_ATIV`)
#' e a categoria de registro (`CATEG_REG`) de cada companhia. Como inclui
#' companhias novas ao longo do tempo, é baixado de novo quando tem mais de
#' `max_idade_dias` dias (companhias ausentes do cadastro ficam sem setor e
#' são excluídas da amostra).
#'
#' @inheritParams cvm_baixar_dfp
#' @return Caminho do arquivo (invisível), ou `NA` se não estiver disponível.
#' @export
#' @examples
#' \donttest{
#' # Numa pasta temporária (o arquivo tem cerca de 1,5 MB)
#' cvm_baixar_cadastro(pasta = tempdir())
#' }
cvm_baixar_cadastro <- function(pasta = cvm_pasta_cache(), sobrescrever = FALSE,
                                max_idade_dias = getOption("MAGER.max_idade_dias", 30),
                                quiet = TRUE) {
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)
  destino <- file.path(pasta, "cad_cia_aberta.csv")
  existe <- file.exists(destino)
  if (!sobrescrever && !desatualizado(destino, TRUE, max_idade_dias, url = url_cadastro)) {
    return(invisible(destino))
  }
  message(if (existe) "Atualizando" else "Baixando", " cadastro de companhias...")
  ok <- baixar_arquivo(url_cadastro, destino, quiet)
  if (ok) registrar_download(destino, url_cadastro)
  if (!ok && existe) message("Mantida a vers\u00E3o j\u00E1 baixada do cadastro.")
  invisible(if (file.exists(destino)) destino else NA_character_)
}

#' Lê o cadastro de companhias abertas
#'
#' Retorna uma linha por código CVM, com o setor de atividade e a categoria
#' de registro. Alguns códigos aparecem em mais de uma linha no cadastro
#' (companhias canceladas e registradas de novo); nesses casos, prioriza-se a
#' linha com setor preenchido, situação `ATIVO` e situação mais recente.
#'
#' A categoria e o setor vêm do cadastro atual. Companhias canceladas
#' continuam disponíveis; filtrar pela situação atual criaria viés de
#' sobrevivência.
#'
#' @inheritParams cvm_baixar_dfp
#' @param baixar Se `TRUE`, baixa o cadastro caso ele não esteja na pasta ou
#'   esteja desatualizado (ver [cvm_baixar_cadastro()]).
#' @return Tibble com `cd_cvm`, `setor_atividade` e `categ_reg`.
#' @export
#' @examples
#' \donttest{
#' cvm_baixar_cadastro(pasta = tempdir())
#' if (file.exists(file.path(tempdir(), "cad_cia_aberta.csv"))) {
#'   cad <- cvm_ler_cadastro(pasta = tempdir(), baixar = FALSE)
#'   head(cad)
#' }
#' }
cvm_ler_cadastro <- function(pasta = cvm_pasta_cache(), baixar = TRUE) {
  caminho <- file.path(pasta, "cad_cia_aberta.csv")
  if (baixar) cvm_baixar_cadastro(pasta)
  if (!file.exists(caminho)) stop("Cadastro n\u00E3o encontrado em ", pasta, call. = FALSE)
  cad <- readr::read_delim(caminho, delim = ";",
                           col_types = readr::cols(.default = readr::col_character()),
                           locale = readr::locale(encoding = "Latin1"),
                           progress = FALSE)
  names(cad) <- tolower(names(cad))
  cad %>%
    transmute(cd_cvm = as.integer(cd_cvm), setor_atividade = setor_ativ,
              categ_reg, sit, dt_ini_sit) %>%
    filter(!is.na(cd_cvm)) %>%
    arrange(cd_cvm, is.na(setor_atividade), dplyr::coalesce(sit != "ATIVO", TRUE),
            dplyr::desc(dt_ini_sit)) %>%
    distinct(cd_cvm, .keep_all = TRUE) %>%
    select(cd_cvm, setor_atividade, categ_reg)
}
