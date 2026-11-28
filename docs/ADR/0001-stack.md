# ADR 0001: Stack a kostra repa

Stav: přijato, 28. 11. 2026 (přírůstek 1.1). Zdroj: plán v5, kap. 20 a 26.

## Rozhodnutí

| Vrstva | Volba |
|---|---|
| Backend | Go, modulární monolit: chi, pgx v5, oapi-codegen (strict server). sqlc a River přijdou s prvním přírůstkem, který je potřebuje. |
| Databáze | PostgreSQL 17 + PostGIS, row-level security podle pracovního prostoru |
| Platforma | `github.com/lioilsources/ol1n_platform_kit`: tenancy, audit, flagy, notifikace, úložiště, realtime, RÚIAN, Typst |
| Kontrakt | `packages/contracts/openapi.yaml` → Go server, TS klient (openapi-typescript + openapi-fetch), Dart klient (openapi-generator) |
| Mobil | Flutter (přírůstek 1.5) |
| Konzole | SvelteKit (přírůstek 1.4) |
| Úlohy | Makefile se stejnými cíli jako TerraReality: `gen`, `gen-check`, `test`, `lint` |

## Proč

- Stejný vlastník a stack jako TerraReality: převezme se kostra, CI a knihovna (plán 20.1, 20.2).
- Binárka `worker` a fronta River vzniknou až s prvním plánovaným během (zámek šichty `held → firm`, přírůstek 1.5). Prázdný worker by jen přidal kód bez testu.

## Důsledky

- Verze Go, pgx a goose se drží v souladu s knihovnou a TerraReality.
- Generovaný kód hlídá `make gen-check` lokálně i na CI.
