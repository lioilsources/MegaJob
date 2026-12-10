# Nasazení na NAS (JODA)

Backend MegaJob běží na NAS v docker compose (`deploy/`): Postgres s PostGIS, SeaweedFS (S3 pro fotky
a hlasové poznámky), API, worker (zámek šicht, pozdní příchody, přepis), konzole koordinátora, Caddy
a Cloudflare Tunnel. Na hostu není publikovaný žádný port. CI job `images` obrazy postaví a spustí
smoke test (health, konzole, `typst`, přihlášení testovacím číslem).

## Adresy
- API: `https://<API_HOST>`. Tuhle adresu dostane mobilní release jako proměnnou repa `API_URL`.
- Konzole: `https://<CONSOLE_HOST>`. Na ni vedou i odkazy v pozvánkách (`PUBLIC_URL`).

Navržené jméno je `megajob-api.ol1n.com` a `megajob.ol1n.com`, stejně jako u ostatních služeb za tunelem.

## Poprvé
1. Na NAS zkopíruj repo do `~/deploy/megajob` (rsync z Macu).
2. V `deploy/`: `cp .env.example .env` a `cp s3.json.example s3.json`. Vyplň hesla a klíče
   (`POSTGRES_PASSWORD` i v `DATABASE_URL`; S3 klíče stejné v `.env` i `s3.json`), adresy a `TEST_LOGINS`.
3. Tunel: `cloudflared tunnel create megajob`, `cloudflared tunnel route dns megajob <API_HOST>`
   a totéž pro `<CONSOLE_HOST>`. Pověření `<tunnel-id>.json` dej do `deploy/cloudflared/`
   a z `config.yml.example` udělej `config.yml`. Pověření musí mít práva 644: `cloudflared` v kontejneru
   neběží jako vlastník souboru a s 600 ho nepřečte (chyba 1033 u adresy).
4. `docker compose up -d --build`. Služba `migrate` proběhne před API i workerem.
5. Ověř `https://<API_HOST>/v1/health` a přihlášení do konzole.
6. Mobilní release: `gh variable set API_URL --repo lioilsources/MegaJob --body "https://<API_HOST>"`.

## Přihlášení bez SMS brány
SMS brána zatím není. Zprávy (kódy a odkazy pozvánek) jdou do logu API: `docker logs megajob-api`.
Testeři se přihlašují **testovacími čísly**: `TEST_LOGINS=+420…:123456,+420…:654321`. Číslo
z tohoto seznamu dostane pevný kód, nic se neposílá a kód se neloguje. Kódy jsou tajné a žijí jen v `.env`
na NAS. Testovací číslo s kódem patří i do App Store Connect (přihlášení pro recenzi).

Pozvánky: koordinátor pozve řemeslníka nebo zákazníka v konzoli, odkaz pozvánky pak přečteš v logu
API a pošleš ho testerovi sám.

## Aktualizace
`git pull` (nebo rsync) v `~/deploy/megajob`, pak `docker compose up -d --build`. Nasazenou migraci
nikdy neměň, přidej novou.

## Zálohy
Data jsou ve svazcích `megajob_db` a `megajob_s3`; zálohuj je spolu. Obsahují fotky, hlas a telefonní
čísla uživatelů, souřadnice ne.

## Paměť
JODA má 3,8 GB RAM. MegaJob si bere zhruba 0,6–1 GB (Postgres, SeaweedFS, dvě Go služby, Node).
