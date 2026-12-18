# Nasazení na NAS (JODA)

Backend MegaJob běží na NAS v docker compose (`deploy/`): Postgres s PostGIS, SeaweedFS (S3 pro fotky
a hlasové poznámky), API, worker (zámek šicht, pozdní příchody, přepis), konzole koordinátora, Caddy
a Cloudflare Tunnel. Na hostu není publikovaný žádný port. CI job `images` obrazy postaví a spustí
smoke test (health, konzole, `typst`, přihlášení testovacím číslem).

## Stav (18. 12. 2026)
Stack `megajob` běží: sedm kontejnerů (`megajob-db`, `-s3`, `-api`, `-worker`, `-console`, `-caddy`,
`-cloudflared`). Kód na NAS je kopie repa bez gitu, obrazy jsou z 2. 12. 2026.

Ověření zvenku: `curl https://megajob-api.ol1n.com/v1/health` vrátí `status: ok` a verze schématu;
`https://megajob.ol1n.com/login` je přihlášení do konzole. Na NAS: `docker compose ls` a
`docker stats --no-stream`.

## Adresy
- API: `https://megajob-api.ol1n.com` (`API_HOST`). Tuhle adresu má mobilní release jako proměnnou repa `API_URL`.
- Konzole: `https://megajob.ol1n.com` (`CONSOLE_HOST`). Na ni vedou i odkazy v pozvánkách (`PUBLIC_URL`).

## Poprvé
1. Na NAS zkopíruj repo do `~/deploy/megajob` (rsync z Macu, viz Aktualizace).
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

Jestli jsou testovací čísla zapnutá, poznáš po startu API: v logu je řádek `test logins enabled`
s počtem čísel. Když chybí, je `TEST_LOGINS` prázdné a přihlásit se jde jen kódem z logu.

Kdo není v `TEST_LOGINS`, bez SMS brány kód nedostane. Jeho kód musí někdo přečíst v logu API
a předat mu ho.

Demo zakázka „Koupelna Vinohrady“ potřebuje sedm testovacích čísel a zakládá ji
`docker compose run --rm api demo`. Postup a scénář na 30 minut: `docs/demo.md`.

Pozvánky: koordinátor pozve řemeslníka nebo zákazníka v konzoli a odkaz si vezme tamtéž: Síť řemeslníků
→ Pozvánky → **Odkaz** → Kopírovat. Pošle ho sám, třeba zprávou. Do logu kvůli tomu nikdo nemusí.

- Odkaz platí jen pro pozvané číslo a do konce platnosti pozvánky (14 dní).
- V databázi je jen otisk odkazu, proto ho nejde ukázat znovu. Každé stisknutí vydá nový a dřívější
  odkazy téže pozvánky (i ten z SMS) přestanou platit.
- Vydání odkazu je v auditu prostoru: kdo a kdy. Odkaz ani číslo v auditu nejsou.
- Vypršelá pozvánka odkaz nedostane, koordinátor pozve znovu.

## Aktualizace
Na NAS není git, kód se kopíruje z Macu. Soubory, které žijí jen na NAS (`deploy/.env`,
`deploy/s3.json`, `deploy/cloudflared/`), kopie nesmí přepsat ani smazat, proto bez `--delete`.
Appka, `docs/` a `Prompts/` na NAS nepatří, obrazy je nepotřebují:

```
rsync -a --exclude .git --exclude node_modules --exclude .svelte-kit --exclude apps/console/build \
  --exclude apps/mobile --exclude docs --exclude Prompts \
  --exclude deploy/.env --exclude deploy/s3.json --exclude deploy/cloudflared/ \
  ./ <nas>:deploy/megajob/
ssh <nas> 'cd ~/deploy/megajob/deploy && docker compose up -d --build'
```

Nasazuj jen commit, na kterém prošlo CI. Nasazenou migraci nikdy neměň, přidej novou.

## Zálohy
Data jsou ve svazcích `megajob_db` a `megajob_s3`; zálohuj je spolu. Obsahují fotky, hlas a telefonní
čísla uživatelů, souřadnice ne. Automatická záloha zatím není.

## Přepis hlasových poznámek
Bez `TRANSCRIBE_URL` zůstávají poznámky jen jako zvuk (worker to po startu zaloguje). Než přepis
zapneš, doplň do `docs/privacy.html`, kam nahrávky jdou: zásady dnes říkají, že zůstávají na serveru
provozovatele.

## Paměť
NAS má 16 GB RAM a dvě jádra, která sdílí všechny stacky. MegaJob si v klidu bere asi 0,3 GB
(18. 12. 2026, `docker stats`: SeaweedFS 170 MB, Postgres 50 MB, konzole 40 MB, ostatní služby do 20 MB).
Paměť úzké hrdlo není, procesor a disk ano: build obrazů na NAS trvá minuty a zatíží obě jádra,
proto ne během dema nebo pilotu.

Každá služba má v `docker-compose.yml` limit paměti (`mem_limit`): Postgres 512 MB, SeaweedFS 384 MB,
API, worker a konzole po 256 MB, Caddy a cloudflared po 64 MB, dohromady 1,8 GB. Limit je pojistka
proti sousedním stackům, ne rezervace. Službu, která limit překročí, Docker ukončí a spustí znovu;
uvidíš to jako `OOMKilled` v `docker inspect <kontejner>`.

Logy služeb se točí: nejvýš tři soubory po 10 MB na službu. Přihlašovací kód nebo odkaz pozvánky
proto v logu API nehledej po týdnech.

Worker občas zapíše `timed out after 10s` u dotazu do fronty úloh (`Error fetching jobs`,
`Queue status update`). Příčinou je pomalý disk NAS: dotaz se v dalším kole zopakuje a úlohy ve frontě zůstávají.
