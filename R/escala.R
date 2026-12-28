# Escala monetária declarada (ESCALA_MOEDA) incoerente.
#
# Algumas companhias declaram "UNIDADE" com valores em milhares, ou "MIL" com
# valores em reais, em um ou mais anos (ex.: Portuense Ferragens na DFP de
# 2019; Nova Transportadora do Sudeste de 2017 a 2023). A escala vale para o
# documento inteiro, então o erro multiplica ou divide por 1.000 todas as
# contas daquele ano.
#
# Detecção, entre documentos consecutivos da mesma companhia e da mesma
# origem (consolidado ou individual):
# (i) o comparativo (PENÚLTIMO) do documento seguinte difere do ativo total do
#     documento anterior por um fator de cerca de 1.000; e
# (ii) o próprio ativo total salta na mesma direção, numa ordem de grandeza
#      compatível com o fator (crescimento real de até 10 vezes).
# Só (i), sem (ii), indica que apenas o comparativo foi copiado sem conversão
# (ex.: Venture Capital Participações na DFP de 2019), e nada é alterado.
#
# Correção: encadeando os saltos de uma companhia, prevalece a escala dos
# documentos declarados em "MIL", a opção de quase todas as companhias (pela
# maioria deles, se discordarem entre si); sem documento em "MIL", prevalece
# a escala mais frequente. Em caso de empate, os valores daqueles anos são
# anulados.

# Ativo total do comparativo (PENÚLTIMO) de cada documento, ligado à data do
# exercício corrente (ÚLTIMO) da mesma companhia, com a origem do comparativo
# (1 = consolidado) e a escala declarada no documento (1 = "MIL"). Devolve
# partes para unir_partes().
comparativo_ativo <- function(bpa) {
  vazio <- list(valor = tibble::tibble(), data = tibble::tibble(),
                fonte = tibble::tibble(), mil = tibble::tibble())
  b <- bpa %>% filter(cd_conta == "1")
  ult <- b %>% filter(no_exercicio(ordem_exerc))
  if (nrow(ult) == 0) return(vazio)
  mil <- ult %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    summarise(valor = as.numeric(any(toupper(dplyr::coalesce(escala_moeda, "")) == "MIL")),
              .groups = "drop")
  pen <- b %>%
    filter(no_exercicio(ordem_exerc, "penultimo"), dplyr::coalesce(vl_conta, 0) != 0) %>%
    group_by(cd_cvm, dt_pen = dt_fim_exerc) %>%
    summarise(valor = sum(vl_conta), fonte_pen = as.numeric(dplyr::first(fonte) == "con"),
              .groups = "drop")
  if (nrow(pen) == 0) return(utils::modifyList(vazio, list(mil = mil)))
  x <- ult %>%
    distinct(cd_cvm, dt_fim_exerc) %>%
    inner_join(pen, by = "cd_cvm", relationship = "many-to-many") %>%
    filter(dt_pen < dt_fim_exerc) %>%
    group_by(cd_cvm, dt_fim_exerc) %>%
    dplyr::slice_max(dt_pen, n = 1, with_ties = FALSE) %>%
    ungroup()
  if (nrow(x) == 0) return(utils::modifyList(vazio, list(mil = mil)))
  list(valor = x %>% select(cd_cvm, dt_fim_exerc, valor),
       data = x %>% transmute(cd_cvm, dt_fim_exerc, valor = as.numeric(dt_pen)),
       fonte = x %>% transmute(cd_cvm, dt_fim_exerc, valor = fonte_pen),
       mil = mil)
}

# Salto de escala (potência de 10, múltipla de 3) entre um documento e o
# seguinte: exige a razão comparativo/ativo perto de 10^3 ou 10^-3 e o ativo
# total saltando na mesma direção (até 10 vezes de crescimento real). 0 sem
# salto; NA quando não há comparação.
passo_escala <- function(razao_comp, razao_ativo) {
  l <- log10(razao_comp)
  m <- round(l / 3) * 3
  la <- log10(razao_ativo)
  salto <- is.finite(l) & m != 0 & abs(l - m) < 0.05 & is.finite(la) & abs(la - m) < 1
  dplyr::case_when(!is.finite(l) ~ NA_real_,
                   salto ~ m,
                   TRUE ~ 0)
}

# Ajuste (potência de 10) de cada documento de um segmento encadeado. A
# referência é o nível dos documentos declarados em "MIL" (o mais frequente
# entre eles) ou, sem nenhum, o nível mais frequente; empate dá NA.
ajuste_nivel <- function(nivel, mil) {
  if (length(unique(nivel)) == 1) return(rep(0, length(nivel)))
  base <- if (any(mil %in% 1)) nivel[mil %in% 1] else nivel
  freq <- table(base)
  ref <- as.numeric(names(freq)[freq == max(freq)])
  if (length(ref) > 1) return(rep(NA_real_, length(nivel)))
  nivel - ref
}

# Corrige a escala das colunas monetárias de um painel com as colunas id,
# ano, dt_fim_exerc, fonte, ativo_total, ativo_comparativo, dt_comparativo,
# fonte_comparativo e escala_mil (uma linha por companhia e ano). Devolve o
# painel sem as colunas auxiliares; com manter_ajuste = TRUE, mantém a coluna
# `ajuste_escala` (potência de 10 aplicada; NA quando a escala é ambígua).
corrigir_escala <- function(painel, colunas, id = "cd_cvm", manter_ajuste = FALSE) {
  painel$..id <- painel[[id]]
  prox <- painel %>%
    filter(!is.na(ativo_comparativo), !is.na(dt_comparativo)) %>%
    transmute(..id, dt_fim_exerc = as.Date(dt_comparativo, origin = "1970-01-01"),
              comp_prox = ativo_comparativo, fonte_prox = fonte_comparativo, ano_prox = ano) %>%
    group_by(..id, dt_fim_exerc) %>%
    dplyr::slice_min(ano_prox, n = 1, with_ties = FALSE) %>%
    ungroup()
  p <- painel %>%
    left_join(prox, by = c("..id", "dt_fim_exerc")) %>%
    arrange(..id, dt_fim_exerc) %>%
    group_by(..id) %>%
    mutate(
      ativo_prox = dplyr::lead(ativo_total),
      liga = !is.na(ano_prox) & dplyr::coalesce(dplyr::lead(ano) == ano_prox, FALSE) &
        dplyr::coalesce(fonte_prox == as.numeric(fonte == "con"), FALSE) &
        dplyr::coalesce(ativo_total > 0 & comp_prox > 0 & ativo_prox > 0, FALSE),
      passo = dplyr::if_else(liga, passo_escala(comp_prox / ativo_total, ativo_prox / ativo_total),
                             NA_real_),
      segmento = cumsum(c(TRUE, is.na(passo[-dplyr::n()])))
    ) %>%
    group_by(..id, segmento) %>%
    mutate(nivel = c(0, -cumsum(passo[-dplyr::n()])),
           ajuste = ajuste_nivel(nivel, escala_mil)) %>%
    ungroup()
  corrigidos <- sum(p$ajuste != 0, na.rm = TRUE)
  anulados <- sum(is.na(p$ajuste))
  if (corrigidos + anulados > 0) {
    message(corrigidos, " firmas-ano com escala monet\u00E1ria trocada (fator 1.000) foram corrigidas",
            if (anulados > 0) paste0(" e ", anulados, " com escala amb\u00EDgua tiveram os valores anulados"),
            ".")
  }
  p <- p %>% mutate(across(dplyr::all_of(colunas), ~ .x * 10^ajuste))
  if (manter_ajuste) p$ajuste_escala <- p$ajuste
  p %>%
    select(-c(..id, comp_prox, fonte_prox, ano_prox, ativo_prox, liga, passo, segmento, nivel,
              ajuste, ativo_comparativo, dt_comparativo, fonte_comparativo, escala_mil))
}
