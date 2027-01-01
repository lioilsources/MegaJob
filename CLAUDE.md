# MegaJob

## Účel
Nástroj pro koordinátory rekonstrukcí: osnova zakázky, šichty nabídnuté řemeslníkům, deník s fotkami a ověřená přítomnost bez sledování. Zákazník všechno sleduje na dálku.

Plán je v `Prompts/01-MEGAJOB_PLAN.md` (v5). Rozhodnutí ke STOP bodům a přírůstky jsou v `Prompts/02+`; při rozporu platí novější. Stavíme JEN fázi uvedenou v plánu (teď Fáze 1, přírůstky 1.x).

## Build a test
```
make setup
make gen          # Go server + TS/Dart klienti z packages/contracts/openapi.yaml
make gen-check
make lint
make test         # integrační testy jen s TEST_DATABASE_URL (PostGIS); CI má postgis/postgis:17-3.5
make migrate      # migrace MegaJob, pak migrace ol1n_platform_kit
```

## Mapa
- `packages/contracts/openapi.yaml`: zdroj pravdy API; `ts/` a `dart/` jsou generované klienty.
- `services/api/`: Go (chi, pgx, oapi-codegen), `cmd/{api,migrate}`.
- `apps/mobile`: appka řemeslníka (Flutter, `com.ol1n.megajob`, texty v ARB cs/uk/en, klient z `packages/contracts/dart`). Gate: `make test-mobile`. Vydání (TestFlight, Firebase) a ruční kroky: `docs/release.md`.
- `apps/console`: konzole koordinátora (SvelteKit 3, paraglide cs/uk/en v `messages/`); volá API jen ze serveru, token v HttpOnly cookie.
- `services/api/internal/app`: migrace a RLS (`app.RLS.AsUser`).
- `services/api/migrations`: goose migrace MegaJob, které plní smlouvu knihovny.
- `services/api/queries` → sqlc → `internal/db` (generované, needitovat).
- `services/api/internal/auth`: přihlášení kódem na e-mail nebo telefon (`Address`; SMS brána není a rozhraní se ptá jen na e-mail; `TEST_LOGINS` dává pevný kód adresám na vyhrazené doméně, případně telefonu), relace; odhlášení relaci na serveru ruší (`POST /v1/auth/logout`, audit `auth.logout`). E-mail dostane kód, jen když patří uživateli, čeká na něj platná pozvánka, nebo je v `SIGNUP_EMAILS`; odesílání `config.Sender` (`SMTP_*`), šablony e-mailů mají klíč s `_email`. Jméno člověka (`name.go`): z pozvánky při přijetí, když žádné nemá, nebo vlastní změnou `PATCH /v1/me`; audit `user.name` jméno neobsahuje. `internal/idem`: `Idempotency-Key`.
- `services/api/internal/workspaces`: pracovní prostory, pozvánky odkazem na e-mail nebo telefon (právě jedno; přijme je jen ten, kdo se tou adresou přihlásil); odkaz jde vydat i v konzoli k ručnímu předání (`IssueInviteLink`, audit `invite.link`). Texty zpráv v `internal/messages/sms`.
- `services/api/internal/network`: síť řemeslníků, řemesla (`trade_tags`), místa zakázek, hledání adres v RÚIAN.
- `services/api/internal/projects`: zakázky a kontakty zákazníka; role a výchozí notifikace v `internal/contacts`.
- `services/api/internal/outline`: osnova zakázky (strom uzlů, vložení, přesun, předání partě); B6 hlídá i RLS `project_nodes`.
- `services/api/internal/shifts`: šichty nabídnuté řemeslníkům (vznik `offered`, úpravy, nové nabídnutí, zrušení s důvodem).
- `services/api/internal/craft`: strana řemeslníka (šichty napříč prostory, Beru/Nemůžu/Uvolnit, soukromí, zámek held→firm). Řemeslník není členem prostoru: dotazy běží systémově s filtrem na volajícího. `cmd/worker` (River) spouští zámek každou minutu. Přítomnost (`presence.go`): okruh místa ověří PostGIS v jednom dotazu, souřadnice nejdou do DB, logu, auditu ani odpovědi; `presence_events` nemá sloupce polohy (test A4 to hlídá).
- `services/api/internal/media`: co prostor vidí z fotek a deníku (shoda s fotkou jiné šichty, A6; otisky v `internal/phash`). Zápis řemeslníka v `craft/media.go` a `craft/diary.go` jen ke dni šichty (A5); uzavření zápisu hlídá A7. Hlas se uloží hned, přepis dělá worker (`craft/transcribe.go`, `TRANSCRIBE_*`, prázdné = vypnuto). Objekty přes `storage` z knihovny (`S3_*`, prázdné = paměť).
- Zákazník (kontakt zakázky): `media/customer.go` (dny, fotky, přepisy; jen časy, nikdy poloha, A8), souhrn dne po odchodu (`craft/presence.go`, A9). Notifikace v `internal/inbox`.
- Nástěnka (`internal/board`) a upozornění na pozdní příchod (`craft.LateDue`, worker každou minutu, A10). Konzole nástěnku sama obnovuje každých 15 s.
- Export deníku do PDF (`internal/export`, šablona `diary.typ`, popisky v `internal/messages/pdf`, A11). Vykresluje CLI `typst` (v CI instalovaný, v obrazu API musí být).
- Audit a export prostoru (`internal/archive`): výpis auditu pro koordinátory (A12), ZIP všech dat pro vlastníka (B7). `audit_events` je tabulka knihovny, dotazy jsou přímo v pgx.
- Nasazení na NAS (`deploy/`, compose + Caddy + Cloudflare Tunnel, SeaweedFS): `docs/deploy.md`. Testovací přihlášení s pevným kódem (`TEST_LOGINS`) v `internal/auth/testlogins.go`.
- Demo zakázka (`internal/demo`, `cmd/demo`, scénář `koupelna.json`, postup `docs/demo.md`, navazující pilot `docs/pilot-runbook.md`): zapisuje přes služby jako konzole a appka, jen přidává. Jména lidí zapisuje sama (`queries/demo.sql`).
- Zálohy (`internal/backup`, `cmd/backup`, služba `backup` v compose, obraz s `pg_dump` serveru): noční dump a kopie objektů S3, `restore-test`, `restore` (výměna jmen databází, nic nemaže). Postup: `docs/deploy.md`, Zálohy.
- `docs/ADR/`: závazná rozhodnutí.

## Tvrdá pravidla
1. Souřadnice se NIKDY neukládají ani nelogují. Server ověří okruh a zahodí je.
2. Poloha se sbírá jen během šichty (příchod, odchod, řídké kontroly).
3. Média jen z fotoaparátu a mikrofonu appky, žádná galerie.
4. Každý zápis má `Idempotency-Key` a `captured_at`. Klient je offline-first.
5. `openapi.yaml` se mění první, pak `make gen`. Generovaný kód (`internal/api/gen`, `internal/db`, `ts/schema.d.ts`, `dart/`) se needituje.
6. Každá změna stavu a ruční zásah → auditní záznam s důvodem (`ol1n_platform_kit/audit`).
7. Výpadek AI workeru nesmí blokovat žádnou akci uživatele.
8. Systém řemeslníkovi práci nabízí, nepřiděluje. Odmítnutí nemá žádný dopad.
9. Texty v ARB (cs, uk, en). Žádné řetězce v kódu.
10. Jeden přírůstek = jedna izolovaná funkce s testem akceptačního kritéria.

## Invarianty
- Pracovní prostor je v DB `organizations` a jeho členové jsou `memberships`, protože to vyžaduje smlouva knihovny (ADR 0002). V kódu a UI se jim říká workspace a pracovní prostor.
- Tabulka s daty pracovního prostoru má RLS `org_id IN (SELECT app_user_org_ids())`. Kód s daty pracovního prostoru běží přes `app.RLS.AsUser`.
- Tabulky knihovny (`audit_events`, `feature_flags`, `push_devices`, `ruian_*`) mění jen migrace knihovny.
- Nasazenou migraci needituj; přidej novou.
- Role v produktu se jmenuje **koordinátor** (`coordinator`), ne architekt.

## Kam dál
`Prompts/`, `docs/ADR/`, knihovna: github.com/lioilsources/ol1n_platform_kit.
