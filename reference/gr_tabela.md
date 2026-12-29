# Tabela dos modelos com erros-padrão agrupados por firma

Gera, com o pacote modelsummary, a tabela dos modelos agrupados (pooled)
de
[`gr_estimar_todos()`](https://alexsandroprado.github.io/mager/reference/gr_estimar_todos.md)
ou do modelo de
[`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md).
Os erros-padrão são agrupados por firma, porque num painel a mesma
companhia aparece em vários anos e os erros comuns de MQO subestimam a
incerteza. Efeitos fixos de setor e ano são omitidos da exibição. As
estrelas seguem os níveis usuais de 10%, 5% e 1% (`*`, `**` e `***`), e
não o padrão do modelsummary.

## Usage

``` r
gr_tabela(resultado, arquivo = NULL, ...)
```

## Arguments

- resultado:

  Objeto de
  [`gr_estimar_todos()`](https://alexsandroprado.github.io/mager/reference/gr_estimar_todos.md)
  ou
  [`gr_dllp()`](https://alexsandroprado.github.io/mager/reference/gr_dllp.md).

- arquivo:

  Caminho de saída (`.html`, `.docx`, `.tex`, `.md`...) ou `NULL` para
  exibir na tela.

- ...:

  Argumentos adicionais para
  [`modelsummary::modelsummary()`](https://modelsummary.com/man/modelsummary.html);
  os informados aqui (por exemplo, `stars`, `title` ou `coef_map`)
  substituem os padrões do pacote.

## Value

Objeto do modelsummary (ou o caminho do arquivo).

## Details

Em Word (`.docx`), a tabela é montada pelo próprio pacote e convertida
pelo pandoc, que acompanha o RStudio e o Positron; não é preciso o
pacote R `pandoc`.

## Examples

``` r
res <- gr_estimar_todos(gr_dados_exemplo())
#> Kang-Sivaramakrishnan: 0 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
if (requireNamespace("modelsummary", quietly = TRUE)) {
  gr_tabela(res)
}

    
      // The table is complete without scripts. Only adapt rules to live theme changes.
      if (window.TinyTableRules) {
        window.TinyTableRules.tables.add("tinytable_xr7v19kdorlqtia2xdkj");
        window.addEventListener("load", window.TinyTableRules.watch, { once: true });
      }
    

    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_1, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_1 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center }
    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_2, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_2 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center }
    #tinytable_xr7v19kdorlqtia2xdkj td.tt-s3, #tinytable_xr7v19kdorlqtia2xdkj th.tt-s3 { position: relative; text-align: center }
    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_4, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_4 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: center }
    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_5, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_5 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.08em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_6, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_6 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 0; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.1em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    #tinytable_xr7v19kdorlqtia2xdkj td.tt-s7, #tinytable_xr7v19kdorlqtia2xdkj th.tt-s7 { position: relative; text-align: left }
    #tinytable_xr7v19kdorlqtia2xdkj td.tinytable_css_8, #tinytable_xr7v19kdorlqtia2xdkj th.tinytable_css_8 {  position: relative; --border-bottom: 1; --border-left: 0; --border-right: 0; --border-top: 1; --line-color-bottom: var(--tt-line-color); --line-color-left: var(--tt-line-color); --line-color-right: var(--tt-line-color); --line-color-top: var(--tt-line-color); --line-width-bottom: 0.05em; --line-width-left: 0.1em; --line-width-right: 0.1em; --line-width-top: 0.08em; --line-type-bottom: solid; --line-type-left: solid; --line-type-right: solid; --line-type-top: solid; --trim-bottom-left: 0%; --trim-bottom-right: 0%; --trim-left-bottom: 0%; --trim-left-top: 0%; --trim-right-bottom: 0%; --trim-right-top: 0%; --trim-top-left: 0%; --trim-top-right: 0%; ; text-align: left }
    

      
Modelos de accruals discricionários (amostra agrupada; efeitos fixos de setor e ano omitidos; erros-padrão agrupados por firma entre parênteses)
        
 
```
