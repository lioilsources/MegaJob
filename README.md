# MegaJob

Nástroj pro koordinátory rekonstrukcí. Koordinátor má osnovu zakázky, nabízí šichty svým řemeslníkům a vede deník s fotkami. Přítomnost na stavbě se ověří bez sledování. Zákazník vidí na dálku, kdo je na místě a co se udělalo.

Popis produktu: [olin.now/megajob](https://olin.now/megajob.html). Plán: `Prompts/01-MEGAJOB_PLAN.md`, rozhodnutí v `Prompts/02-MEGAJOB_ROZHODNUTI.md`.

## Stav (18. 12. 2026)

Fáze 1 je na `main` celá: přírůstky 1.0–1.11 z plánu (kap. 22.2) a nasazení na NAS s testovacími čísly (1.12). Každé akceptační kritérium má test a ten běží v CI.

| # | Přírůstek | Kritéria | Test |
|---|---|---|---|
| 1.0 | Společná knihovna `ol1n_platform_kit` | — | `services/api/go.mod` (v0.2.0) |
| 1.1 | Kostra repa, generování z `openapi.yaml` | — | `make gen-check lint test`, CI |
| 1.2 | Přihlášení telefonem a kódem | — | `TestPhoneSignInShowsRoles`, `TestSignInLimits` |
| 1.3 | Pracovní prostory a pozvánky | B1, B5 | `TestWorkspaceIsolation`, `TestInviteCraftsmanBySMS`, `TestInviteByEmail` |
| 1.4 | Konzole: síť, místa, zakázky, kontakty, osnova, šichty | B3, B4, B6, C4 | `TestOutlineInsertAndMove`, `TestTradesAndNetwork`, `TestOutlineDelegation`, `TestProjectContacts`, `TestShifts` |
| 1.5 | Appka řemeslníka: Dnes, detail, kalendář, Beru / Nemůžu / Uvolnit | B2, C1–C3 | `TestCraftsmanShifts`, appka „B2“, „C1, C2“, „C3“ |
| 1.6 | Přítomnost s frontou bez signálu | A1–A4 | `TestPresence`, appka „A3“ |
| 1.7 | Fotky jen z fotoaparátu, otisky a shoda | A5, A6 | `TestMedia`, appka „A5“ |
| 1.8 | Deník a hlasová poznámka | A7 | `TestDiary`, appka „A7“ |
| 1.9 | Zákazník v appce | A8, A9 | `TestCustomer`, appka „A8, A9“ |
| 1.10 | Nástěnka a upozornění, koordinátor v appce | A10 | `TestBoard`, appka „A10“ |
| 1.11 | Export PDF, export dat prostoru, audit | A11, A12, B7 | `TestExport`, `TestAuditAndExport` |
| 1.12 | Nasazení na NAS, testovací přihlášení s pevným kódem | — | `TestTestLogins`, `TestTestLoginByEmail`, CI job `images` |

Přírůstky pro pilot (nad plán fáze 1):

| Přírůstek | Test |
|---|---|
| Odkaz pozvánky v konzoli: koordinátor ho zkopíruje a předá sám, s auditem | `TestInviteLinkByHand` |
| Zálohy: noční dump databáze a kopie fotek a hlasu, obnova jedním příkazem (`docs/deploy.md`, Zálohy) | `internal/backup` (jednotkové), CI job `images`, krok Backup and restore: záloha, ztráta svazků, obnova |
| Demo zakázka „Koupelna Vinohrady“: příkaz `demo` založí prostor s lidmi, osnovou, šichtami a deníkem (`docs/demo.md`) | `TestKoupelnaVinohrady` (`internal/demo`), CI job `images`, krok Demo job |

Testy `Test…` jsou v `services/api/internal/api`, pokud u nich není jiný balík; testy appky v `apps/mobile/test/app_test.dart`.

Co běží:

- **Testovací stack na NAS:** API `https://megajob-api.ol1n.com`, konzole `https://megajob.ol1n.com`. Viz `docs/deploy.md`. Od 31. 12. 2026 tam běží `main` s přihlášením a pozvánkami e-mailem (schéma 15), k tomu odkaz pozvánky, příkaz `demo`, noční zálohy a limity paměti z 18. 12. E-maily se zatím neposílají, chybí odesílací účet. Databáze je prázdná: testovací čísla nejsou vyplněná a nikdo se nepřihlásil.
- **Appka** `apps/mobile` (`com.ol1n.megajob`): řemeslník, zákazník i nástěnka koordinátora v jedné appce. Od 31. 12. 2026 je venku tag `v0.1.0-alpha.1`: iOS build 0.1.0 (5) v TestFlightu pro interní skupinu `Alfa`, Android build 0.1.0 (3) ve Firebase pro skupinu `alfa`. Viz `docs/release.md`.

Postup pilotu od dema přes rozhovor k první ostré zakázce: `docs/pilot-runbook.md` (demo samo: `docs/demo.md`).

Co do pilotu chybí:

- **Odesílací účet pro e-maily.** Přihlašovací kódy a pozvánky jdou e-mailem (`TestEmailSignIn`, `TestInviteByEmail`), ale relay ještě není nastavený: `docs/deploy.md`, E-mail. Do té doby se přihlásí jen čísla z `TEST_LOGINS` a odkaz pozvánky koordinátor kopíruje v konzoli.
- **Push notifikace.** Oznámení jsou ve schránce v appce, telefon sám neupozorní.
- **Kopie záloh mimo NAS.** Noční záloha leží na stejném stroji jako data.
- **Appka pro lidi z pilotu.** Interní skupina TestFlightu je jen pro náš účet; lidé z pilotu potřebují externí skupinu a Beta App Review (`docs/release.md`). Android build dostanou přes Firebase.

## Spuštění

Potřebuješ Go 1.26, Node 24, Javu 21 (generátor Dart klienta), Flutter (stable) a PostgreSQL 17 s PostGIS.

```
make setup
cp .env.example .env      # DATABASE_URL atd.
make migrate
make api                  # GET http://localhost:8080/v1/health
make worker               # zámek šicht, pozdní příchody, přepis hlasu
make console              # konzole na http://localhost:5173 (API_URL)
make demo                 # demo zakázka „Koupelna Vinohrady“ (docs/demo.md)
```

## Vývoj

```
make gen          # po změně packages/contracts/openapi.yaml
make gen-check lint test
```

Integrační testy potřebují `TEST_DATABASE_URL` (PostGIS). Bez ní se přeskočí; v CI běží vždy.

Sdílená platforma (RLS, audit, notifikace, úložiště, RÚIAN, PDF) je v [ol1n_platform_kit](https://github.com/lioilsources/ol1n_platform_kit).
