# Grava painéis e resultados num banco DuckDB

Grava tabelas num arquivo DuckDB, para consultar depois com SQL ou dplyr
sem refazer o download e a estimação. Aceita data frames e objetos de
[`gr_estimar_todos()`](https://alexsandroprado.site/mager/reference/gr_estimar_todos.md)
(gravados como `<nome>_dados`, `<nome>_da`, `<nome>_aq`,
`<nome>_suavizacao` e `<nome>_diagnostico_ks`), de
[`gr_dllp()`](https://alexsandroprado.site/mager/reference/gr_dllp.md)
(`<nome>_dados`), de
[`gr_testar_modelos()`](https://alexsandroprado.site/mager/reference/gr_testar_modelos.md)
(`<nome>_especificacao` e `<nome>_poder`) ou de
[`gr_layout_estimar()`](https://alexsandroprado.site/mager/reference/gr_layout_estimar.md)
(as mesmas tabelas com `<nome>_empresas_` e `<nome>_bancos_dados`).

## Uso

``` r
gr_salvar_duckdb(arquivo, ...)
```

## Argumentos

- arquivo:

  Caminho do arquivo `.duckdb`.

- ...:

  Tabelas nomeadas (ex.: `painel = p, resultado = res`).

## Valor

Caminho do arquivo (invisível).

## Detalhes

Requer os pacotes `duckdb` e `DBI`.

## Exemplos

``` r
# \donttest{
if (requireNamespace("duckdb", quietly = TRUE) && requireNamespace("DBI", quietly = TRUE)) {
  d <- gr_dados_exemplo(n_firmas = 60)
  res <- gr_estimar_todos(d)
  gr_salvar_duckdb(tempfile(fileext = ".duckdb"), painel = d, resultado = res)
}
#> Kang-Sivaramakrishnan: 5 de 36 grupos descartados por instrumento fraco (critério: F de cada regressor >= 10 e Cragg-Donald >= 7.03).
#> Tabelas gravadas em /tmp/Rtmp5qtRdG/file18b762cb4adf.duckdb: painel, resultado_dados, resultado_da, resultado_aq, resultado_suavizacao, resultado_diagnostico_ks
# }
```
