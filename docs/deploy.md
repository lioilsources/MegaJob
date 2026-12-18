# Nasazení na NAS (JODA)

Backend MegaJob běží na NAS v docker compose (`deploy/`): Postgres s PostGIS, SeaweedFS (S3 pro fotky
a hlasové poznámky), API, worker (zámek šicht, pozdní příchody, přepis), konzole koordinátora, Caddy
a Cloudflare Tunnel, k tomu služba `backup` (noční záloha). Na hostu není publikovaný žádný port.
CI job `images` obrazy postaví a spustí smoke test (health, konzole, `typst`, přihlášení testovacím
číslem), založí demo zakázku, zálohuje ji a obnoví.

## Stav (18. 12. 2026)
Stack `megajob` běží: osm kontejnerů (`megajob-db`, `-s3`, `-api`, `-worker`, `-console`, `-backup`,
`-caddy`, `-cloudflared`). Kód na NAS je kopie repa bez gitu, obrazy jsou z 18. 12. 2026 (`main`
po přírůstcích pro pilot). Limity paměti a rotace logů platí, první záloha a zkouška obnovy proběhly
tentýž den. Databáze je prázdná: `TEST_LOGINS` není vyplněné a nikdo se ještě nepřihlásil.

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
4. `mkdir -p backups` (adresář záloh, viz Zálohy) a `docker compose up -d --build`. Služba `migrate`
   proběhne před API i workerem.
5. Ověř `https://<API_HOST>/v1/health` a přihlášení do konzole.
6. Mobilní release: `gh variable set API_URL --repo lioilsources/MegaJob --body "https://<API_HOST>"`.

## Přihlášení bez SMS brány
SMS brána zatím není a zprávy se nikam nedoručují: přihlašovací kód ani odkaz pozvánky. V logu API po
nich zůstane jen řádek `message (not delivered)` s číslem příjemce a názvem šablony. Text zprávy, tedy
kód nebo odkaz, v logu není.

Přihlásí se proto **jen testovací čísla**: `TEST_LOGINS=+420…:123456,+420…:654321`. Číslo z tohoto
seznamu má pevný kód, nic se mu neposílá a kód se neloguje. Kódy jsou tajné a žijí jen v `.env` na NAS.
Testovací číslo s kódem patří i do App Store Connect (přihlášení pro recenzi).

Kdo v `TEST_LOGINS` není, o kód požádat může, ale nedozví se ho. Každého nového člověka (koordinátora,
řemeslníka, zákazníka) proto nejdřív zapiš do `TEST_LOGINS` a pusť `docker compose up -d api worker`.
Pevný kód je do příchodu SMS brány heslem toho čísla.

Jestli jsou testovací čísla zapnutá, poznáš po startu API: v logu je řádek `test logins enabled`
s počtem čísel. Když chybí, je `TEST_LOGINS` prázdné a nepřihlásí se nikdo.

Při vývoji jde nastavit `SMTP_ADDR`: SMS pak chodí jako e-maily do vývojové schránky (například
Mailpit) a kód i odkaz jsou čitelné tam. Na NAS nastavené není.

Demo zakázka „Koupelna Vinohrady“ potřebuje sedm testovacích čísel a zakládá ji
`docker compose run --rm api demo`. Postup a scénář na 30 minut: `docs/demo.md`.

Pozvánky: koordinátor pozve řemeslníka nebo zákazníka v konzoli a odkaz si vezme tamtéž: Síť řemeslníků
→ Pozvánky → **Odkaz** → Kopírovat. Pošle ho sám, třeba zprávou. Jiná cesta k odkazu bez SMS brány není.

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
ssh <nas> 'cd ~/deploy/megajob/deploy && mkdir -p backups && docker compose up -d --build'
```

Nasazuj jen commit, na kterém prošlo CI. Nasazenou migraci nikdy neměň, přidej novou.

Opatrnější postup, kterým šla aktualizace 18. 12.: po `rsync` nejdřív `docker compose build` (staré
kontejnery běží dál), staré obrazy označit (`docker tag megajob-api:latest megajob-api:prev-<datum>`,
stejně `megajob-console`) a teprve potom `docker compose up -d`. Návrat: označení vrátit zpět na `latest`
a znovu `up -d`. Nikdy `down -v`: smazalo by svazky s daty.

## Zálohy
Služba `backup` (kontejner `megajob-backup`) každou noc ve 2:30 uloží do `deploy/backups/` na NAS:

- `db/megajob-<čas UTC>.dump`: celá databáze (`pg_dump`). Dumpy se nechávají 14 dní, nejnovější vždy.
- `s3/`: kopie každé fotky a hlasové poznámky, kterou databáze zná. Přibývají jen nové soubory a nic se
  odtud nemaže, ani když soubor z úložiště zmizí.
- `last-success.json`: kdy doběhla poslední záloha a kolik toho bylo.

První zálohu udělá hned po startu a stejně tak, když byla NAS ve 2:30 vypnutá. Nepovedenou zálohu
zkouší po pěti minutách znovu, dokud neprojde.

Záloha obsahuje telefonní čísla, fotky a hlas, souřadnice ne. Soubory mají práva 600.

Nastavení je v `deploy/.env` (výchozí hodnoty v `.env.example`): `BACKUP_DIR` (kam), `BACKUP_UID`
(komu adresář patří, `id -u`), `BACKUP_KEEP_DAYS`, `BACKUP_AT`. Adresář musí existovat dřív, než služba
poprvé nastartuje. Jinak ho Docker založí jako root a záloha do něj nezapíše (v logu `permission denied`).

Výchozí `./backups` je na systémovém disku NAS, tedy na jiném disku než data (svazky Dockeru jsou na
poolu). Místa je tam málo: až fotek přibude, dej `BACKUP_DIR` na vlastní dataset na poolu.

**Kopie mimo NAS zatím není.** Záloha chrání před smazaným svazkem a chybou v datech, ne před ztrátou NAS.

Kontrola:
- `docker ps --filter name=megajob-backup`: `healthy`, dokud je poslední záloha mladší než 26 hodin.
- `docker logs megajob-backup | tail`: `backup ok` s velikostí dumpu a počty souborů. `objects_lost`
  nad nulou znamená, že databáze zná soubor, který v úložišti není.
- `ls -l ~/deploy/megajob/deploy/backups/db`.

### Zkouška obnovy
```
docker compose run --rm backup restore-test
```
Načte nejnovější dump do pomocné databáze na témže serveru, spočítá řádky hlavních tabulek, ověří, že
kopie má všechny soubory, na které dump odkazuje, a pomocnou databázi zase zruší. Ostrá databáze se
jen čte. Pusť ji před první ostrou zakázkou a potom jednou za měsíc.

### Obnova
1. Zastav, co zapisuje: `docker compose stop api worker backup`.
2. `docker compose run --rm backup restore` vezme nejnovější dump; starší: `… restore megajob-<čas>.dump`.
   Dump se načte do nové databáze, a teprve když je celý, vymění si s ostrou jméno. Dosavadní databáze
   zůstane jako `megajob_before_<čas>`, nic se nemaže. Potom se do úložiště vrátí soubory, které v něm chybí.
3. `docker compose up -d`. Ověř přihlášení a fotku v deníku.
4. Databáze `megajob_before_<čas>` zabírá místo. Zruš ji ručně, až si budeš jistý, že ji nepotřebuješ.

Po ztrátě svazků nebo na novém stroji: adresář `backups/` na místo, `docker compose up -d db s3`
(prázdné svazky), potom kroky 2 a 3. Roli databáze, kterou dump nenese, si obnova založí sama.

Chybí jen fotky a databáze je v pořádku: `docker compose run --rm backup restore-objects`.

Obnovu zkouší CI při každém běhu (job `images`, krok Backup and restore): zálohuje stack s demo zakázkou,
smaže oba svazky, obnoví podle těchto kroků a ověří, že se zákaznice přihlásí a fotka z deníku se načte.

## Přepis hlasových poznámek
Bez `TRANSCRIBE_URL` zůstávají poznámky jen jako zvuk (worker to po startu zaloguje). Než přepis
zapneš, doplň do `docs/privacy.html`, kam nahrávky jdou: zásady dnes říkají, že zůstávají na serveru
provozovatele.

## Paměť
NAS má 16 GB RAM a dvě jádra, která sdílí všechny stacky. MegaJob si v klidu bere asi 0,3 GB
(18. 12. 2026, `docker stats`: SeaweedFS 170 MB, Postgres 50 MB, konzole 40 MB, ostatní služby do 20 MB).
Paměť úzké hrdlo není, procesor a disk ano: build obrazů na NAS trvá kolem 20 minut a zatíží obě jádra
tak, že to poznají i sousední stacky. Proto ne během dema nebo pilotu.

Každá služba má v `docker-compose.yml` limit paměti (`mem_limit`): Postgres 512 MB, SeaweedFS 384 MB,
API, worker a konzole po 256 MB, zálohy 128 MB, Caddy a cloudflared po 64 MB, dohromady 1,9 GB. Limit je pojistka
proti sousedním stackům, ne rezervace. Službu, která limit překročí, Docker ukončí a spustí znovu;
uvidíš to jako `OOMKilled` v `docker inspect <kontejner>`.

Logy služeb se točí: nejvýš tři soubory po 10 MB na službu.

Worker občas zapíše `timed out after 10s` u dotazu do fronty úloh (`Error fetching jobs`,
`Queue status update`). Příčinou je pomalý disk NAS: dotaz se v dalším kole zopakuje a úlohy ve frontě zůstávají.
