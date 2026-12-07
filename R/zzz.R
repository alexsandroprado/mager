# Mensagem exibida por library(MAGER). Para não vê-la, use
# suppressPackageStartupMessages(library(MAGER)).
.onAttach <- function(libname, pkgname) {
  packageStartupMessage(
    "Bem-vindo ao MAGER ", utils::packageVersion(pkgname),
    ", Mensura\u00E7\u00E3o e An\u00E1lise do Gerenciamento de Resultados.\n",
    "Para come\u00E7ar: painel <- cvm_painel(2014:2025); res <- gr_estimar_todos(painel)\n",
    "Metodologia: gr_metodologia() | Ajuda: help(package = \"MAGER\") | ",
    "Cita\u00E7\u00E3o: citation(\"MAGER\")"
  )
}
