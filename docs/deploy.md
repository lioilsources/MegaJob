# Nasazení na NAS (JODA)

Backend MegaJob běží na NAS v docker compose (`deploy/`): Postgres s PostGIS, SeaweedFS (S3 pro fotky
a hlasové poznámky), API, worker (zámek šicht, pozdní příchody, přepis), konzole koordinátora, Caddy
a Cloudflare Tunnel, k tomu služba `backup` (noční záloha). Na hostu není publikovaný žádný port.
CI job `images` obrazy postaví a spustí smoke test (health, konzole, `typst`, přihlášení testovacím
číslem), založí demo zakázku, zálohuje ji a obnoví.

## Stav (1. 1. 2027)
Stack `megajob` běží: osm kontejnerů (`megajob-db`, `-s3`, `-api`, `-worker`, `-console`, `-backup`,
`-caddy`, `-cloudflared`). Kód na NAS je kopie repa bez gitu, obrazy jsou z 1. 1. 2027: `main`,
kde se konzole ptá jen na e-mail a `TEST_LOGINS` bere i e-mailovou adresu, schéma databáze 15.
Předchozí obrazy zůstaly na NAS pod značkou `prev-20270101`. Limity paměti a rotace logů platí,
noční záloha běží každý den od 18. 12.

Pošta běží od 1. 1. 2027 (oddíl E-mail): API po startu hlásí `e-mail relay configured` se jménem
odesílatele v poli `from_name` a `sign-up by e-mail enabled`. První člověk se přihlásil e-mailem 1. 1.
`TEST_LOGINS` je prázdné, dokud neproběhne `make test-logins NAS=<nas>` (oddíl Testovací přihlášení).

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

## Přihlášení: kód e-mailem, testovací přihlášení
SMS brána není a nebude (rozhodnutí z 19. 12. 2026). Přihlašovací kód chodí **e-mailem**: člověk zadá
svou adresu, dostane šestimístný kód a tím se přihlásí. Konzole i appka se ptají jen na e-mail.
Recenze v obchodech a demo mají adresy s pevným kódem v `TEST_LOGINS`.

### E-mail
Kód dostane jen adresa, která se přihlásit smí: patří už existujícímu uživateli, čeká na ni
platná pozvánka, nebo je v `SIGNUP_EMAILS`. Jiná adresa dostane stejnou odpověď, ale žádnou zprávu,
takže server nejde zneužít k rozesílání pošty a nejde z něj zjistit, kdo účet má.

- `SIGNUP_EMAILS=a@…,b@…`: adresy, které se přihlásí bez pozvánky. Sem patří první koordinátoři.
  Po prvním přihlášení už adresa v seznamu být nemusí.
- `SMTP_ADDR` (`host:port`), `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM`, `SMTP_TLS`: odesílací relay.
  S uživatelem je šifrování povinné: `starttls` (výchozí, port 587) nebo `implicit` (port 465).
  `SMTP_FROM` musí být adresa na doméně, za kterou relay smí posílat, například
  `MegaJob <noreply@…>`. Heslo je tajemství a žije jen v `.env` na NAS.
- Po změně `.env`: `docker compose up -d api worker`. V logu API je po startu řádek
  `e-mail relay configured` (šifrování, přihlášení a jméno odesílatele; bez adres a hesel), nebo
  varování `SMTP_ADDR is empty`.
- Zpráva se posílá přímo v požadavku, s limitem 5 s a jedním opakováním. Když relay neodpoví, člověk
  uvidí „E-mail teď nejde odeslat“ a zkusí to znovu.
- Limity: jeden kód za 30 s a pět za hodinu na adresu, pět pokusů na kód, platnost 5 minut.

- Jméno před adresou v `SMTP_FROM` čte příjemce jako autora zprávy. **Při sdílené poště zkopíruj adresu,
  ne jméno**: `SMTP_FROM` převzatý z jiného produktu nese jeho jméno a kód z MegaJobu pak přijde
  jakoby od něj. Jaké jméno běží, ukáže log API po startu (`from_name`, bez adresy). Předmět i text
  každé zprávy MegaJob jmenují sami (`TestEveryEmailNamesMegaJob`).

**Pošta běží od 1. 1. 2027** přes relay sdílený s jiným naším produktem (rozhodnutí Olina z 1. 1. 2027):
STARTTLS na portu 587 s přihlášením, `SMTP_TLS` prázdné. V `.env` na NAS jsou `SMTP_ADDR`, `SMTP_USER`,
`SMTP_PASSWORD`, `SMTP_FROM` a `SIGNUP_EMAILS`. Adresa odesílatele je společná, takže platí její SPF a DKIM.
Zkouška po každé změně pošty: přihlásit se v konzoli adresou ze `SIGNUP_EMAILS` a podívat se, od koho
zpráva přišla a jestli neskončila ve spamu. Bez `SMTP_ADDR` se e-maily nedoručují a v logu API po nich
zůstane řádek `message (not delivered)` s maskovaným příjemcem a názvem šablony, bez kódu.

### Testovací přihlášení
`TEST_LOGINS=klara.…@example.com:123456,petr.…@example.com:654321`. Adresa z tohoto seznamu má pevný
kód: nepotřebuje pozvánku, nic se jí neposílá a kód se neloguje. Slouží demu a recenzi v obchodech
(`docs/release.md`). Kódy jsou tajné a žijí jen v `.env` na NAS a ve formuláři recenze.

- **E-mailová adresa musí být na vyhrazené doméně:** `example.com`, `example.net`, `example.org` nebo
  cokoli pod `.test`, `.example` a `.invalid` (RFC 2606 a 6761). Tyhle domény nikomu nepatří a pošta
  na ně nejde doručit, takže pevný kód nikdy nesedí na schránce skutečného člověka. Jinou adresu
  API při startu odmítne.
- Zprávu pro vyhrazenou doménu (třeba pozvánku pro adresu z dema) ostrý relay nedostane; v logu API
  po ní zůstane `message for a reserved domain not sent`.
- Telefonní číslo API v seznamu vezme dál (`+420…:123456`), rozhraní ho ale nenabízí: člověk ho napíše
  do pole E-mail. Jen pro někoho, kdo e-mail nemá, a jen jeho vlastní číslo.
- Pevný kód je heslo, které se samo nemění. Platí pro něj stejné limity jako pro kód z e-mailu:
  pět pokusů na kód a pět kódů za hodinu na adresu.
- Jestli jsou testovací přihlášení zapnutá, poznáš po startu API: v logu je řádek `test logins enabled`
  s počtem. Chybu v seznamu API při startu ohlásí pořadím položky (adresu ani kód nevypíše) a nenaběhne.

**Příkazy** (z Macu, z kořene repa; `NAS` je ssh jméno serveru, nástroj je `services/api/cmd/testlogins`):

| Příkaz | Co udělá |
|---|---|
| `make test-logins NAS=<nas>` | Naplní `TEST_LOGINS` sedmi adresami dema (`klara.<6 náhodných znaků>@example.com` …) s náhodnými šestimístnými kódy, restartuje api a worker, počká na `test logins enabled` a pustí `demo`. Když už sedm přihlášení je, nechá je být a jen obnoví demo. |
| `make test-login NAS=<nas>` | Ukáže jedno přihlášení (výchozí 2.: účet pro recenzi; jiné `N=1` až `N=7`) **jen na terminálu** a po Enteru ho z obrazovky smaže. Do souboru, roury ani přepisu ho nenapíše. |
| `make test-logins-rotate NAS=<nas>` | Stejné adresy, nové kódy. Zařízení přihlášená starým kódem odhlásí. |
| `make test-logins-off NAS=<nas>` | Vyprázdní `TEST_LOGINS` a odhlásí zařízení, která se jimi přihlásila. Demo data zůstanou. |

První tři příkazy nikdy nevypíšou adresu ani kód: výstup jde bez obav vložit kamkoli. Před zápisem si
nástroj uloží kopii `.env.bak-testlogins-<čas>` vedle `.env` (stejná práva; je v ní totéž tajemství,
po ověření ji smaž). Když api s novým seznamem nenaběhne, vrátí `.env` z kopie a služby pustí znovu.

**Riziko pevného kódu** a co s ním:

- Kód má šest číslic a API dovolí pět pokusů na kód a pět kódů za hodinu na adresu: nejvýš 25 pokusů
  za hodinu, 600 denně. Kdo zná adresu, má za den soustavného zkoušení šanci 0,06 %. To je stejné jako
  u kódu z e-mailu; rozdíl je, že pevný kód se nemění a ke schránce se nikdo dostat nemusí.
- Adresu proto nejde uhodnout: má šest náhodných znaků (asi miliarda možností) a API na každou adresu
  odpovídá stejně, ať existuje nebo ne. Zná ji jen `.env`, databáze a formulář recenze.
- Limit podle IP adresy API nemá; limity jsou na adresu.
- Účet dema vidí jen vymyšlený prostor „Koupelna Vinohrady“: cizí prostory odděluje databáze
  (`TestWorkspaceIsolation`). Řemeslník (účet recenze) vidí své šichty, adresu místa a deník.
  Koordinátorka dema (1. přihlášení) může zvát e-mailem, nejvýš 100 pozvánek denně na prostor: kdo by získal
  její kód, rozesílal by pozvánky naším jménem. Kódy koordinátorky a zákaznice nikomu nedávej.
- Po recenzi nebo po demu: `make test-logins-rotate` (demo pokračuje s novými kódy), nebo
  `make test-logins-off`. Obojí ukončí i relace přihlášené starým kódem; jinak by vydržely až 90 dní.

Při vývoji: `SMTP_ADDR` na Mailpit a `SMS_VIA_SMTP=true`; e-maily i SMS jsou pak čitelné ve vývojové
schránce.

Demo zakázka „Koupelna Vinohrady“ potřebuje sedm testovacích přihlášení a zakládá ji
`docker compose run --rm api demo`. Postup a scénář na 30 minut: `docs/demo.md`.

### Pozvánky
Koordinátor pozve řemeslníka, kolegu nebo zákazníka v konzoli **e-mailem**: odkaz pozvánky odejde na
zadanou adresu. Pozvaný odkaz otevře, přihlásí se toutéž adresou (kód mu přijde e-mailem; čekající
pozvánka je to, co adrese přihlášení dovolí) a pozvánku přijme. Stejnou adresou se pak přihlásí v appce.

Pozvánka na telefonní číslo se nikam neposílá. Odkaz si koordinátor vezme v konzoli: Síť řemeslníků
→ Pozvánky → **Odkaz** → Kopírovat, a pošle ho sám. Totéž udělá, když e-mail nedorazí. Číslo se ale
přihlásí jen z `TEST_LOGINS` a konzole se na něj neptá: pole pozvánky je „E-mail“.

- Odkaz platí jen pro pozvanou adresu nebo číslo a do konce platnosti pozvánky (14 dní).
- V databázi je jen otisk odkazu, proto ho nejde ukázat znovu. Každé stisknutí vydá nový a dřívější
  odkazy téže pozvánky (i ten z e-mailu) přestanou platit.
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

Opatrnější postup, kterým šly aktualizace 18. 12., 31. 12. a 1. 1.:

1. Dump databáze stranou (`docker exec megajob-db pg_dump …` do `backups/pre-update/`) a počty řádků.
2. Staré obrazy označit **před** buildem: `docker tag megajob-api:latest megajob-api:prev-<datum>`,
   stejně `megajob-console` a `megajob-backup`. Build značku `latest` přepíše.
3. `rsync` a `docker compose build`; staré kontejnery běží dál.
4. `docker compose --dry-run up -d` ukáže, které kontejnery se vymění. Databáze, úložiště, Caddy
   a tunel mají zůstat `Running`.
5. `docker compose up -d`. Služba `migrate` pustí nové migrace před API i workerem.
6. Kontrola: `/v1/health` zvenku (verze schématu), počty řádků proti kroku 1 a zkouška obnovy.
   Zkouška obnovy čte poslední noční dump: když se první člověk přihlásil až po něm, skončí hláškou
   `the restored dump has no users` a projde až po další noční záloze. Dump z kroku 1 ho už obsahuje.

Návrat: označení vrátit zpět na `latest` a znovu `up -d`; migrace se zpět nevrací samy, k tomu je dump
z kroku 1. Nikdy `down -v`: smazalo by svazky s daty.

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
Bez dalšího kontejneru udělá totéž `docker exec megajob-backup backup restore-test`.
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
(prázdné svazky), potom kroky 2 a 3. Role serveru, které dump jmenuje, ale nenese, si obnova i zkouška
obnovy založí samy, když chybí: `megajob_app` (řádkové zabezpečení) a `pilotboard_ro` (soukromý přehled
pilotů čte touhle rolí počty; její práva jsou od založení v každém dumpu). `pilotboard_ro` vznikne bez
přihlášení: na novém serveru pusť znovu nastavení přehledu (`pilotboard setup-db megajob`,
DevConventions `docs/pilotboard.md`). Roli, která existuje, obnova nemění.

Chybí jen fotky a databáze je v pořádku: `docker compose run --rm backup restore-objects`.

Obnovu zkouší CI při každém běhu (job `images`, krok Backup and restore): zálohuje stack s demo zakázkou,
smaže oba svazky, obnoví podle těchto kroků a ověří, že se zákaznice přihlásí a fotka z deníku se načte.
Dump v CI nese i práva role `pilotboard_ro`; zkouška obnovy i obnova běží na serveru, kde role chybí.

## Fotky bez metadat
Server z každé nahrané fotky před uložením vyndá všechno, co do souboru zapsal fotoaparát telefonu: EXIF
s polohou GPS, značku a typ telefonu, čas, náhled, XMP, IPTC, komentáře i data za koncem obrázku (druhý
snímek, video). Obraz se nepřekódovává, kvalita zůstává. Jediné, co se přenese, je natočení. Čistí server
(`internal/photoclean`, `craft.UploadMedia`), takže to platí pro každý build appky, i pro už rozeslané.
Fotku, kterou vyčistit nejde, server odmítne (`unsupported_media`) a původní soubor neuloží. Otisk `sha256`
a velikost v tabulce `media` patří uloženému souboru; stejný snímek s jinými metadaty je proto shoda „exact“.
PDF si fotky zmenšuje a překódovává zvlášť, natočení při tom převede do obrazu.

Fotky uložené před touto verzí server nemění. Kolik jich metadata má, spočítá příkaz, který jen čte:

```
ssh <nas> 'docker exec megajob-backup backup photos'
```

Vypíše počet fotek, kolik z nich nese metadata, a jejich klíče; s nenulovým počtem skončí chybou.
Oprava starých fotek je ruční rozhodnutí, nástroj na ni záměrně není: vyčištěný soubor patří pod nový klíč
(záloha bere objekt jako neměnný a starou kopii by si nechala), řádek v `media` dostane nový klíč, otisk
a velikost, starý objekt se smaže ze skladu i z `backups/s3` a změna se zapíše do záznamu změn.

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
