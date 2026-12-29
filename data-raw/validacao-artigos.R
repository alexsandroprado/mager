# Comparação do MAGER com três artigos publicados (seção "Comparação com
# resultados publicados" da vinheta de metodologia).
#
#   1. Viana e Lourenço (2022): Kothari (ROA de t) por indústria e ano, 2011-2018.
#   2. Dias et al. (2023): Kothari com ROA de t-1 e efeitos fixos de firma,
#      painel balanceado, 2012-2021.
#   3. Medeiros et al. (2019): Roychowdhury (2006) ano a ano, com a média dos
#      coeficientes anuais, 2010-2015.
#
# Os números publicados estão no fim deste arquivo, com a tabela de origem.
# O script usa as DFPs de 2010 a 2021 (cerca de 110 MB) e leva alguns
# minutos. Ele grava, nesta pasta, validacao-artigos-resultados.csv (os
# números da vinheta) e validacao-artigos-fontes.csv (os arquivos da CVM
# usados, com o MD5 de cada um; ver cvm_conferir_fontes()).
#
# Uso: Rscript data-raw/validacao-artigos.R (a partir da raiz do pacote).

library(MAGER)
library(dplyr)

pasta <- getOption("MAGER.pasta", cvm_pasta_cache())
saida <- if (dir.exists("data-raw")) "data-raw" else "."

p   <- cvm_painel(2010:2021, pasta = pasta)
res <- gr_estimar_todos(p, verbose = FALSE)
p0  <- gr_preparar(p, winsorizar = 0)            # sem winsorização

# Contas que o painel não traz (passivo exigível, dívida e EBIT), como razões
# do ativo total do mesmo documento, o que dispensa a correção de escala.
extra <- bind_rows(lapply(2010:2021, function(a) {
  bind_rows(lapply(c("con", "ind"), function(t) {
    bpa <- cvm_ler_demonstracao(a, "BPA", t, pasta, baixar = FALSE)
    bpp <- cvm_ler_demonstracao(a, "BPP", t, pasta, baixar = FALSE)
    dre <- cvm_ler_demonstracao(a, "DRE", t, pasta, baixar = FALSE)
    conta <- function(df, cod, nome) {
      x <- cvm_extrair_codigo(df, cod)
      names(x)[names(x) == "valor"] <- nome
      x
    }
    Reduce(function(x, y) full_join(x, y, by = c("cd_cvm", "dt_fim_exerc")), list(
      conta(bpa, "1", "at"), conta(bpp, "2.01", "pc"), conta(bpp, "2.02", "pnc"),
      conta(bpp, "2.01.04", "emp_cp"), conta(bpp, "2.02.01", "emp_lp"),
      conta(dre, "3.05", "ebit"))) %>%
      mutate(fonte = t, ano = a)
  }))
})) %>%
  transmute(firma = cd_cvm, ano, dt_fim_exerc, fonte,
            end_r  = (pc + pnc) / at,
            div_r  = (coalesce(emp_cp, 0) + coalesce(emp_lp, 0)) / at,
            ebit_r = ebit / at) %>%
  distinct(firma, ano, dt_fim_exerc, fonte, .keep_all = TRUE)
com_extra <- function(d) left_join(d, extra, by = c("firma", "ano", "dt_fim_exerc", "fonte"))

resumo <- function(x) {
  x <- x[is.finite(x)]
  c(n = length(x), media = mean(x), mediana = median(x), p25 = unname(quantile(x, 0.25)),
    p75 = unname(quantile(x, 0.75)), dp = sd(x), min = min(x), max = max(x))
}
wins <- function(x, p = 0.01) {
  l <- quantile(x, c(p, 1 - p), na.rm = TRUE)
  pmin(pmax(x, l[1]), l[2])
}
linhas <- list()
guardar <- function(artigo, item, valores) {
  linhas[[length(linhas) + 1]] <<- data.frame(artigo = artigo, item = item,
                                              estatistica = names(valores),
                                              valor = unname(valores))
}

## 1. Viana e Lourenço (2022) -------------------------------------------------
# PTAX de venda do último dia útil de cada ano (Banco Central do Brasil).
ptax <- c(`2011` = 1.8758, `2012` = 2.0435, `2013` = 2.3426, `2014` = 2.6562,
          `2015` = 3.9048, `2016` = 3.2591, `2017` = 3.3080, `2018` = 3.8748)
d1 <- res$dados %>% filter(ano %in% 2011:2018)
k_setor <- res$da %>% filter(ano %in% 2011:2018, !is.na(da_kothari))
k_ano   <- gr_kothari(d1, grupos = "ano") %>% filter(!is.na(da_kothari))
guardar("Viana", "absDA_setor_ano", resumo(abs(k_setor$da_kothari)))
guardar("Viana", "absDA_ano", resumo(abs(k_ano$da_kothari)))
ctrl <- com_extra(d1) %>%
  semi_join(k_setor, by = c("firma", "ano")) %>%
  mutate(tamanho = log(ativo_total / ptax[as.character(ano)] / 1e6),
         endividamento = end_r,
         crescimento = receita / receita_t1 - 1,
         ebit = ebit_r,
         giro = receita / ativo_total,
         prejuizo = as.numeric(lucro_liquido < 0)) %>%
  mutate(across(c(tamanho, endividamento, crescimento, ebit, giro), wins))
for (v in c("tamanho", "endividamento", "crescimento", "ebit", "giro", "prejuizo")) {
  guardar("Viana", v, resumo(ctrl[[v]]))
}

## 2. Dias et al. (2023) --------------------------------------------------------
d2 <- p0 %>%
  group_by(firma) %>%
  arrange(ano, .by_group = TRUE) %>%
  mutate(roa_a = lucro_liquido / ativo_total,                 # LL / ativo de t
         roa_a_t1 = if_else(lag(ano) == ano - 1, lag(roa_a), NA_real_)) %>%
  ungroup() %>%
  mutate(drec_dcr = drec_esc - dcr_esc) %>%
  filter(ano %in% 2012:2021,
         if_all(c(ta_esc, inv_at1, drec_dcr, ppe_esc, roa_a_t1), is.finite))
balanceado <- d2 %>% group_by(firma) %>% filter(n() == 10) %>% ungroup()
efeitos_fixos <- function(d, rotulo, roa = "roa_a_t1") {
  f <- stats::reformulate(c("inv_at1", "drec_dcr", "ppe_esc", roa, "factor(firma)"),
                          response = "ta_esc")
  m <- lm(f, data = d)
  vc <- sandwich::vcovCL(m, cluster = ~firma, type = "HC1")
  k <- c("(Intercept)", "inv_at1", "drec_dcr", "ppe_esc", roa)
  guardar("Dias", paste0("coef_", rotulo), setNames(coef(m)[k], k))
  guardar("Dias", paste0("ep_", rotulo), setNames(sqrt(diag(vc))[k], k))
  guardar("Dias", paste0("ajuste_", rotulo),
          c(r2 = summary(m)$r.squared, n = nrow(d), firmas = n_distinct(d$firma)))
  guardar("Dias", paste0("absDA_", rotulo), resumo(abs(residuals(m))))
}
efeitos_fixos(balanceado, "sem_winsorizar")
efeitos_fixos(balanceado %>% mutate(across(c(ta_esc, inv_at1, drec_dcr, ppe_esc, roa_a_t1), wins)),
              "winsorizado")
# A Tabela 4 do artigo rotula a variável como ROA de t, mas a equação usa t-1;
# com o ROA de t, o ajuste fica muito acima do publicado.
efeitos_fixos(balanceado %>% filter(is.finite(roa_a)), "roa_t", roa = "roa_a")
b <- com_extra(balanceado)
guardar("Dias", "END", resumo(b$end_r))
guardar("Dias", "ROA", resumo(b$lucro_liquido / b$ativo_total))
guardar("Dias", "FCO", resumo(b$cfo / b$ativo_total))
guardar("Dias", "TAM_ln_mil", resumo(log(b$ativo_total / 1e3)))

## 3. Medeiros et al. (2019) ----------------------------------------------------
d3 <- com_extra(p0 %>% filter(ano <= 2015))
ano_a_ano <- function(form, d, rotulo) {
  vars <- all.vars(form)
  d <- d %>% filter(if_all(all_of(vars), is.finite))
  fits <- lapply(split(d, d$ano), function(x) lm(form, data = x))
  B <- do.call(rbind, lapply(fits, coef))
  guardar("Medeiros", paste0("coef_", rotulo), colMeans(B))
  guardar("Medeiros", paste0("ajuste_", rotulo),
          c(r2 = mean(sapply(fits, function(m) summary(m)$r.squared)), n = nrow(d),
            primeiro_ano = min(d$ano), ultimo_ano = max(d$ano)))
  guardar("Medeiros", paste0("residuo_", rotulo),
          quantile(unlist(lapply(fits, residuals)), c(0.25, 0.5, 0.75)))
  for (v in vars[-1]) guardar("Medeiros", paste0("regressor_", rotulo, "_", v),
                              c(media = mean(d[[v]]), dp = sd(d[[v]])))
  d
}
cfo  <- ano_a_ano(cfo_esc ~ inv_at1 + rec_esc + drec_esc, d3, "cfo")
ano_a_ano(prod_esc ~ inv_at1 + rec_esc + drec_esc + drec_t1_esc, d3, "prod")
ano_a_ano(desp_esc ~ inv_at1 + rec_t1_esc, d3, "desp")
guardar("Medeiros", "TAM_ln_milhoes", resumo(log(cfo$ativo_total / 1e6)))
guardar("Medeiros", "ALV", resumo(cfo$div_r))
guardar("Medeiros", "ROA", resumo(cfo$lucro_liquido / cfo$ativo_total))
guardar("Medeiros", "TANG", resumo(cfo$imobilizado / cfo$ativo_total))

## Gravação ----------------------------------------------------------------------
resultados <- bind_rows(linhas)
utils::write.csv(resultados, file.path(saida, "validacao-artigos-resultados.csv"),
                 row.names = FALSE)
utils::write.csv(cvm_fontes(p), file.path(saida, "validacao-artigos-fontes.csv"),
                 row.names = FALSE)
print(resultados, digits = 4)

## Valores publicados (para comparação) --------------------------------------------
# Viana e Lourenço (2022), Tabela 3 (N = 1.387): |Acc| média 0,0653; mediana
#   0,0471; p25 0,0222; p75 0,0861; DP 0,0626. Medianas: Size 6,5452; Leverage
#   0,6049; Growth 0,0751; EBIT 0,0591; Turn 0,6535. Loss: 0,3172.
# Dias et al. (2023), Tabela 4: 1/A 5.832,36 (2.437,53), com o ativo em R$ mil;
#   (ΔREC - ΔCR) 0,084 (0,033); IMOB 0,034 (0,098); ROA 0,120 (0,070);
#   constante -0,077 (0,030); R² 0,259; N 2.070. Tabela 5: GRKT média 0,075 e
#   DP 0,133; END 0,800; ROA -0,000; FCO 0,058; TAM 14,87 (máximo 20,711).
# Medeiros et al. (2019), Tabela 1 (médias dos coeficientes anuais): PROD:
#   V 0,831; ΔV -0,104; ΔV(t-1) -0,020; constante -0,078; R² 0,919; N 1.500.
#   DD: V(t-1) 0,139; constante 0,060; R² 0,218. FCO: V 0,020; ΔV -0,013;
#   constante 0,060; R² 0,350. Regressores: V 0,751 (0,644); V(t-1) 0,677
#   (0,571); ΔV 0,040 (0,289). Tabela 3 (Q1, mediana, Q3): APROD -0,051,
#   0,019, 0,072; AFCO -0,058, -0,004, 0,0538; ADD -0,077, -0,038, 0,004.
#   Tabela 5: TAM 7,392 (mediana 7,52); ALV mediana 0,289; ROA mediana 0,029;
#   TANG 0,279 (mediana 0,234).
