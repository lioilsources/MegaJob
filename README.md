# MegaJob

Nástroj pro koordinátory rekonstrukcí. Koordinátor má osnovu zakázky, nabízí šichty svým řemeslníkům a vede deník s fotkami. Přítomnost na stavbě se ověří bez sledování. Zákazník vidí na dálku, kdo je na místě a co se udělalo.

Stav: Fáze 1, přírůstek 1.1 (kostra). Popis produktu: [olin.now/megajob](https://olin.now/megajob.html). Plán: `Prompts/01-MEGAJOB_PLAN.md`.

## Spuštění

Potřebuješ Go 1.26, Node 24, Javu 21 (generátor Dart klienta) a PostgreSQL 17 s PostGIS.

```
make setup
cp .env.example .env      # DATABASE_URL atd.
make migrate
make api                  # GET http://localhost:8080/v1/health
```

## Vývoj

```
make gen          # po změně packages/contracts/openapi.yaml
make gen-check lint test
```

Sdílená platforma (RLS, audit, notifikace, úložiště, RÚIAN, PDF) je v [ol1n_platform_kit](https://github.com/lioilsources/ol1n_platform_kit).
