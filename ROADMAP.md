# ROADMAP — MegaJob

Nástroj pro koordinátory rekonstrukcí: Go API (chi/pgx/PostGIS) + SvelteKit konzole + Flutter appka řemeslníka, nasazeno na NAS.

Rozdíl mezi plánem a skutečným stavem k **31. 12. 2026**, ověřeno proti hlavní větvi repa. Co z repa ověřit nejde, je označené „neověřeno“.

## Stav

- Stav: aktivní (pilot, `v0.1.0-alpha.1`)
- Poslední commit 2026-12-31
- Sdílené balíčky: žádost o hodnocení; chybí Ol1n Pass, telemetrie

## Zbývá

- [ ] Pilot: nastavit odesílací účet pro e-maily (kódy a pozvánky), zatím jen testovací čísla (`README.md` „Co do pilotu chybí“, `docs/deploy.md`)
- [ ] Pilot: externí skupina TestFlightu a Beta App Review pro lidi z pilotu, Android přes Firebase (`docs/release.md`)
- [ ] Push notifikace (oznámení jsou jen ve schránce v appce) a kopie záloh mimo NAS (`README.md`)
- [ ] Pilot od dema přes rozhovor k první ostré zakázce (`docs/pilot-runbook.md`)
- [ ] Fáze 0: rozhovory, první tři architekti, právní konzultace, STOP body 1–6 (`Prompts/01-MEGAJOB_PLAN.md` §22.1, §25) (neověřeno)
- [ ] Fáze 2–8: tok zakázky, síť a pool, platby, přímý tok pro zákazníka, znalosti, optimalizace, objednávky (`Prompts/01-MEGAJOB_PLAN.md` §22.1; fáze 1 přírůstky 1.0–1.12 jsou hotové)
- [ ] Stránka na olin.now `Prompts/00-MEGAJOB_WEB_PLAN.md`: existuje popis produktu `olin.now/megajob` (stav proti plánu neověřen)

## Údržba

Po milníku odškrtni hotové, doplň nové a oprav datum. Podrobnosti patří do plánů, tady je jen výtah.
