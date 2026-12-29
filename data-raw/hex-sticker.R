# Hex-sticker do pacote MAGER, gerado com {hexSticker}
# Uso: Rscript data-raw/hex-sticker.R   (na raiz do pacote)
# install.packages(c("hexSticker", "ggplot2", "showtext", "magick", "polyclip"))
# A fonte Barlow Semi Condensed e baixada do Google Fonts (requer internet).
#
# Fonte dos dados: painel CVM (DFP 2014 a 2025) montado por cvm_painel() e
# preparado por gr_preparar(), 3.789 firmas-ano com ROA (2015 a 2025).
# ROA = lucro liquido / ativo total de t-1.
#
# Saidas (padrao tidyverse, rstudio/hex-stickers):
#   man/figures/logo.png             240 x 277, hexagono encostado nas bordas
#   man/figures/mager.png            2521 x 2911
#   man/figures/mager.svg            vetorial, mesma proporcao
#   data-raw/hex-sticker/mager-corte.png    impressao, 1,74" x 2", sem sangria
#   data-raw/hex-sticker/mager-sangria.pdf  impressao, com 1/8" de sangria

library(hexSticker)
library(ggplot2)
library(showtext)

saida   <- if (exists("saida")) saida else "man/figures"
grafica <- if (exists("grafica")) grafica else "data-raw/hex-sticker"  # impressao, fora do pacote
dir.create(saida, recursive = TRUE, showWarnings = FALSE)
dir.create(grafica, recursive = TRUE, showWarnings = FALSE)

font_add_google("Barlow Semi Condensed", "marca", regular.wt = 700, bold.wt = 800)
showtext_auto()
grDevices::pdf(NULL)          # evita criar Rplots.pdf ao montar o sticker

# Cores do ContabiliDados (laranja #F58634 e tons do cinza #4B4B4D); o amarelo
# fica reservado para a moeda do "$".
cor <- list(fundo = "#333335", filete = "#FFFFFF", moldura = "#F58634", nome = "#FFFFFF",
            laranja = "#F58634", laranja_claro = "#FFC799", laranja_escuro = "#B95A14",
            moeda = "#FFD34D", moeda_clara = "#FFE08A", moeda_escura = "#B98F2C")

# Distribuicao do ROA em onze faixas de 1 ponto percentual, de -5% a +6%.
# Logo acima de zero o numero de firmas-ano quase dobra (124 para 216): a
# descontinuidade de Burgstahler e Dichev (1997), sinal classico de gerenciamento.
roa_faixas_11 <- c(62, 97, 93, 108, 124, 216, 222, 227, 210, 206, 199)

# O subplot ocupa o hexagono inteiro: as coordenadas do desenho passam a ser
# as mesmas do hexSticker (centro em 1, 1; altura 2; largura sqrt(3)).
tela <- function(p) {
  p + coord_fixed(xlim = 1 + c(-1, 1) * sqrt(3) / 2, ylim = c(0, 2), expand = FALSE) +
    theme_void() + theme_transparent() + theme(legend.position = "none")
}

hexagono <- function(raio, preenche) {
  a <- pi / 180 * seq(30, 330, 60)
  geom_polygon(aes(x, y), data.frame(x = 1 + raio * cos(a), y = 1 + raio * sin(a)),
               fill = preenche)
}
volta <- seq(0, 2 * pi, length.out = 240)
disco <- function(raio, preenche, cx = 1, cy = 1, ...)
  geom_polygon(aes(x, y), data.frame(x = cx + raio * cos(volta), y = cy + raio * sin(volta)),
               fill = preenche, ...)

# Fundo: hexagono interno cinza sobre o filete, com dois halos discretos
fundo <- function(halos = TRUE) {
  p <- ggplot() + hexagono(.955, cor$fundo)
  if (halos) p <- p + disco(.80, "#39393B") + disco(.56, "#404042")
  p
}

montar <- function(p, y, tamanho) {
  sticker(tela(p), package = "", s_x = 1, s_y = 1, s_width = sqrt(3), s_height = 2,
          h_fill = cor$filete, h_color = cor$moldura, h_size = 1.4,
          filename = tempfile(fileext = ".png")) +
    geom_pkgname("MAGER", 1, y, color = cor$nome, family = "marca", size = tamanho)
}

# Moeda de perfil: retangulo de pontas redondas
pilula <- function(xc, yc, w, h) {
  r <- h / 2; a <- seq(-pi / 2, pi / 2, length.out = 16)
  list(x = c(xc + w / 2 - r + r * cos(a), xc - w / 2 + r - r * cos(a)),
       y = c(yc + r * sin(a), yc - r * sin(a)))
}

# Desenho: a lupa sobre as moedas conta o gerenciamento ----------------------
# Onze faixas de ROA de 1 ponto percentual (-5% a +6%), simetricas em torno da
# primeira faixa de lucro, que fica no centro da lupa. Cada moeda vale cerca de
# 25 firmas-ano (227 / 9); as contagens sao arredondadas para moedas inteiras.
# A lupa (raio r) amplia o que esta dentro dela (m vezes, em torno do seu centro).
# Ilustracao, nao dado: a moeda tracejada no topo da ultima pilha de prejuizo
# e o pontilhado que salta o zero ate o "$" representam o pequeno prejuizo que
# vira pequeno lucro (Burgstahler; Dichev, 1997).
# A moeda do "$" e desenhada km vezes maior, apoiada na mesma pilha.
artistica <- function(m = 1.12, url = TRUE, r = .38, km = 1.55) {
  cx <- 1; base <- .93
  n <- length(roa_faixas_11); passo <- 1.20 / n; x0 <- cx - passo * 5.5; x1 <- x0 + passo * n
  moedas <- round(9 * roa_faixas_11 / max(roa_faixas_11))
  w <- passo * .86; h <- .033; esp <- .040
  rm <- .058; ym <- base + esp * moedas[6] + rm + .012       # moeda do "$" (coordenadas do mundo)
  # Centro da lupa: o de uma lente de raio .30 com folga de .03 entre a moeda
  # ampliada e o aro (o traco do aro ocupa cerca de .015 para dentro), elevado
  # em .02. Com o raio maior, sobra espaco acima da moeda, e o cabo fica longe
  # do nome.
  cy <- ym + rm - (.30 - .045) / m + .02
  circ <- list(x = cx + r * cos(volta), y = cy + r * sin(volta))
  amplia <- function(q) list(x = cx + (q$x - cx) * m, y = cy + (q$y - cy) * m)
  dentro <- function(q) polyclip::polyclip(amplia(q), circ, "intersection")
  fora <- function(q) polyclip::polyclip(q, circ, "minus")
  pol <- function(p, qs, preenche, alpha = 1) {
    for (q in qs) p <- p + geom_polygon(aes(x, y), as.data.frame(q[c("x", "y")]),
                                        fill = preenche, alpha = alpha)
    p
  }
  roda <- function(x, y, raio) list(x = x + raio * cos(volta), y = y + raio * sin(volta))
  faixa <- function(xa, xb, y, e) list(x = c(xa, xb, xb, xa), y = c(y - e, y - e, y + e, y + e))

  # Moedas: borda escura e face; leve desalinhamento dentro da pilha
  pilhas <- unlist(lapply(seq_len(n), function(i) unlist(lapply(seq_len(moedas[i]), function(k) {
    xc <- x0 + passo * (i - .5) + .005 * sin(2.3 * k + 1.7 * i); yc <- base + esp * (k - .5)
    list(c(pilula(xc, yc, w, h), lucro = i > 5, face = FALSE),
         c(pilula(xc, yc + h * .14, w * .985, h * .72), lucro = i > 5, face = TRUE))
  }), recursive = FALSE)), recursive = FALSE)
  lucro <- vapply(pilhas, function(q) q$lucro, logical(1))
  face <- vapply(pilhas, function(q) q$face, logical(1))
  # Fora da lupa, cinza apagado que some para as bordas
  dx <- vapply(pilhas, function(q) abs(mean(range(q$x)) - cx), numeric(1))
  esmaece <- 1 + round(70 * pmin(1, pmax(0, (dx - (r - .05)) / .40)))
  cor_fora <- mapply(function(c0, k) colorRampPalette(c(c0, "#404042"))(100)[k],
                     ifelse(face, "#66666A", "#525255"), esmaece)
  # Dentro: prata mais discreta que o laranja, para o lucro ser o protagonista
  cor_dentro <- ifelse(lucro, ifelse(face, cor$laranja, cor$laranja_escuro),
                       ifelse(face, "#C4C4C7", "#8E8E92"))

  linha_base <- faixa(x0 - .02, x1 + .02, base - .012, .0035)
  p <- fundo()
  p <- pol(p, fora(linha_base), "#66666A")
  for (j in seq_along(pilhas)) p <- pol(p, fora(pilhas[[j]][c("x", "y")]), cor_fora[j])
  p <- p + disco(r, "#59595C", cx, cy, alpha = .55)

  # Dentro da lupa (ampliado): fio do zero, linha de base, pilhas
  xz <- x0 + passo * 5
  for (yt in seq(base - .025, base + .225, by = .024))      # tracejado
    p <- pol(p, dentro(list(x = xz + c(-.0022, .0022, .0022, -.0022), y = yt + c(0, 0, .012, .012))),
             "#FFFFFF", alpha = .5)
  p <- pol(p, dentro(linha_base), "#66666A")
  for (j in seq_along(pilhas)) p <- pol(p, dentro(pilhas[[j]][c("x", "y")]), cor_dentro[j])

  # Moeda que falta na ultima pilha de prejuizo (tracejada)
  x5 <- x0 + passo * 4.5; yg <- base + esp * (moedas[5] + .5)
  fantasma <- as.data.frame(amplia(pilula(x5, yg, w, h)))
  p <- p + geom_path(aes(x, y), rbind(fantasma, fantasma[1, ]), colour = "#E6E6E8",
                     alpha = .9, linewidth = .35, linetype = "22")

  # Moeda do "$": centro e raio finais (a base nao muda com km)
  rm2 <- rm * m * km
  ym2 <- cy + (ym - cy) * m + (rm + .006) * m * (km - 1)

  # Salto: pontilhado de pontos igualmente espacados, da moeda que falta ao "$"
  b0 <- c(cx + (x5 - cx) * m, cy + (yg + .03 - cy) * m)
  b1 <- c(cx - rm2 * 1.69, ym2 - rm2 * .47); b2 <- c(cx - rm2 * .98, ym2 + rm2 * .77)
  t <- seq(0, 1, length.out = 400)
  arco <- outer((1 - t)^2, b0) + outer(2 * (1 - t) * t, b1) + outer(t^2, b2)
  s_acum <- c(0, cumsum(sqrt(rowSums(diff(arco)^2))))
  pos <- seq(0, max(s_acum), length.out = 7)
  for (j in seq_along(pos)) {
    k <- which.min(abs(s_acum - pos[j])); f <- (j - 1) / (length(pos) - 1)
    p <- p + disco((.0062 + .0030 * f) * m, cor$laranja_claro, arco[k, 1], arco[k, 2], alpha = .45 + .50 * f)
  }

  # Moeda do "$", ampliada, com halo recortado pela lupa
  p <- pol(p, polyclip::polyclip(roda(cx, ym2, rm2 * 1.30), circ, "intersection"), cor$moeda_clara, .16)
  p <- pol(p, polyclip::polyclip(roda(cx, ym2, rm2 * 1.14), circ, "intersection"), cor$moeda_clara, .22)
  p <- p + disco(rm2, cor$moeda_escura, cx, ym2 - .006 * m * km) + disco(rm2, cor$moeda, cx, ym2) +
    geom_path(aes(x, y), as.data.frame(roda(cx, ym2, rm2 * .80)), colour = cor$moeda_escura, linewidth = .35 * km) +
    annotate("text", x = cx, y = ym2 - .001, label = "$", family = "marca",
             fontface = "bold", colour = "#5E4510", size = 3.3 * rm2 / .062)

  # Brilhos de quatro pontas ao lado da moeda
  estrela <- function(x, y, t) {
    a <- seq(0, 2 * pi, length.out = 9)[-9] + pi / 2; raio <- rep(c(t, t * .26), 4)
    geom_polygon(aes(x, y), data.frame(x = x + raio * cos(a), y = y + raio * sin(a)), fill = cor$moeda_clara)
  }
  p <- p + estrela(cx + rm2 * 1.435, ym2 + rm2 * .25, .024) + estrela(cx + rm2 * 1.56, ym2 - rm2 * .79, .014)

  # Lente: aro, anel interno claro e cabo em duas partes (pescoco e empunhadura)
  ang <- -pi / 4
  seg <- function(a, b) data.frame(x0 = cx + a * cos(ang), y0 = cy + a * sin(ang),
                                   x1 = cx + b * cos(ang), y1 = cy + b * sin(ang))
  pesc <- seg(r + .01, r + .06); cabo <- seg(r + .065, r + .175)
  p <- p +
    geom_path(aes(x, y), as.data.frame(roda(cx, cy, r - .014)), colour = cor$laranja_claro,
              alpha = .30, linewidth = .3) +
    geom_path(aes(x, y), as.data.frame(circ), colour = cor$laranja, linewidth = .95) +
    geom_segment(aes(x = x0, y = y0, xend = x1, yend = y1), pesc,
                 colour = cor$laranja, linewidth = 1.3, lineend = "round") +
    geom_segment(aes(x = x0, y = y0, xend = x1, yend = y1), cabo,
                 colour = cor$laranja, linewidth = 2.6, lineend = "round") +
    geom_segment(aes(x = x0 - .006, y = y0 + .006, xend = x1 - .006, yend = y1 + .006), cabo,
                 colour = cor$laranja_claro, alpha = .55, linewidth = .45, lineend = "round")
  s <- montar(p, y = .60, tamanho = 7.4)
  if (url) s <- s + geom_url("github.com/alexsandroprado/mager", x = 1.02, y = .09,
                             family = "marca", size = 1.15, color = "#B0B0B3", angle = 30)
  s
}

# Saidas ------------------------------------------------------------------------
s <- artistica()

# Hexagono com 2" de altura (1,732" de largura), encostado nas bordas da imagem.
# "sangria" acrescenta cor alem da linha de corte (em polegadas).
impressao <- function(s, sangria = 0, corte = 1.04, largura = sqrt(3)) {
  pol   <- corte                              # 1 polegada = "corte" unidades do desenho
  raio  <- corte + sangria * pol * 2 / sqrt(3)
  ang   <- pi / 180 * seq(30, 330, 60)
  fundo <- data.frame(x = 1 + raio * cos(ang), y = 1 + raio * sin(ang))
  fator <- (25.4 / corte) / 23.98           # 23,98 mm por unidade no sticker()
  camadas <- lapply(s$layers, function(l) {
    n <- ggproto(NULL, l)                     # copia: nao altera o sticker original
    par <- l$aes_params
    for (a in intersect(c("size", "linewidth"), names(par))) par[[a]] <- par[[a]] * fator
    n$aes_params <- par
    n
  })
  larg <- largura + 2 * sangria; alt <- 2 + 2 * sangria * 2 / sqrt(3)
  if (sangria > 0) {                          # PDF usa pontos inteiros (1/72")
    larg <- ceiling(larg * 72) / 72; alt <- ceiling(alt * 72) / 72
  }
  g <- ggplot() + geom_polygon(aes(x, y), fundo, fill = s$layers[[3]]$aes_params$colour)   # cor da moldura
  g$layers <- c(g$layers, camadas)
  g <- g + theme_void() + theme_transparent() + theme(plot.margin = margin(0, 0, 0, 0)) +
    coord_fixed(xlim = 1 + c(-1, 1) * larg / 2 * pol,
                ylim = 1 + c(-1, 1) * alt / 2 * pol, expand = FALSE)
  list(g = g, larg = larg, alt = alt)
}

# Padrao tidyverse (rstudio/hex-stickers): PNG de 2521 x 2911 sem margem
dpi <- 2911 / 2
showtext_opts(dpi = dpi)                      # deve ser igual ao dpi do arquivo
a <- impressao(s)
png_grande <- file.path(saida, "mager.png")
ggsave(png_grande, a$g, width = a$larg, height = a$alt, dpi = dpi, bg = "transparent")
img <- magick::image_resize(magick::image_read(png_grande), "2521x2911!")
magick::image_write(img, png_grande, density = "1455")
svg_arq <- file.path(saida, "mager.svg")
ggsave(svg_arq, a$g, device = grDevices::svg, width = a$larg, height = a$alt, bg = "transparent")
# svg() arredonda a pagina para pontos inteiros (124 x 144); ajusta a janela ao hexagono
x <- readLines(svg_arq)
x <- sub('width="124" height="144" viewBox="0 0 124 144"',
         'width="2521" height="2911" viewBox="0 0.4085 124 143.183"', x, fixed = TRUE)
writeLines(x, svg_arq)

# logo.png: 240 x 277, como nos pacotes do tidyverse
magick::image_write(magick::image_resize(img, "240x277!", filter = "Lanczos"),
                    file.path(saida, "logo.png"))

# Impressao: corte.png tem 1,74" x 2" sem sangria; sangria.pdf tem 1/8" de sangria
showtext_opts(dpi = 600)
a <- impressao(s, largura = 1.74)
ggsave(file.path(grafica, "mager-corte.png"), a$g, width = a$larg, height = a$alt,
       dpi = 600, bg = "transparent")
a <- impressao(s, sangria = 1 / 8)
ggsave(file.path(grafica, "mager-sangria.pdf"), a$g, device = grDevices::cairo_pdf,
       width = a$larg, height = a$alt, bg = "transparent")
invisible(grDevices::graphics.off())
