# Pilot: od dema k první ostré zakázce

Postup pro jednoho koordinátora a jednu zakázku: demo, rozhovor, první ostrá zakázka. Navazuje na
`docs/demo.md` (demo) a `docs/deploy.md` (stack, testovací přihlášení, zálohy). U každého kroku je, kdo ho dělá.

Pilot má odpovědět na tři otázky:

1. Naplánuje koordinátor týden v MegaJobu rychleji než po telefonu a ve zprávách?
2. Projdou řemeslníci sami celý den: Beru, Jsem na místě, fotky, zápis, Odcházím?
3. Stačí zákazníkovi appka, nebo dál volá koordinátorovi?

## Co pilot zatím neumí

Řekni to koordinátorovi předem, ať ho to nepřekvapí.

| Co chybí | Co s tím v pilotu |
|---|---|
| SMS | SMS se neposílají a posílat nebudou. Každý se přihlašuje **e-mailem**: kód i pozvánka přijdou na adresu, kterou koordinátor zadal. Konzole i appka se ptají jen na e-mail. Kdo e-mail nepoužívá, toho Olin zapíše s telefonem do `TEST_LOGINS` (pevný kód): číslo pak napíše do pole E-mail a pozvánku mu koordinátor předá odkazem z konzole. |
| Push notifikace | Oznámení jsou jen v appce (Oznámení) a na nástěnce v konzoli. Telefon sám neupozorní. |
| Android | Build chodí testerům přes Firebase (skupina `alfa`), v Google Play appka není (`docs/release.md`). |
| Přepis hlasu | Na NAS vypnutý. Hlasová poznámka zůstane jako nahrávka. |
| Import řemeslníků z tabulky | Není. Koordinátor zve po jednom. |

## Kdo co dělá

| Krok | Koordinátor | Olin |
|---|---|---|
| Demo | dívá se, zkouší si appku | připraví a vede (`docs/demo.md`) |
| Rozhovor | odpovídá | ptá se a zapisuje |
| Adresy lidí | pošle e-maily: svůj, řemeslníků a zákazníka | e-mail koordinátora zapíše do `SIGNUP_EMAILS`; ostatní pozve koordinátor |
| Appka v telefonech | pošle e-maily lidí k pozvánce do testování | pozve je do TestFlightu (externí skupina) |
| Pracovní prostor, místo, zakázka, osnova | zadá v konzoli | sedí u toho napoprvé |
| Pozvánky řemeslníků a zákazníka | pozve, odkaz zkopíruje a pošle | nic |
| Šichty | nabízí | nic |
| Provoz: stack, zálohy, chyby | nic | hlídá každý den |

## 1. Před demem (Olin, den předem)

1. Stack běží: `https://<API_HOST>/v1/health` vrací 200 a `ssh <nas> 'docker ps --filter name=megajob'`
   ukazuje všechny služby, `megajob-backup` jako `healthy`.
2. Záloha z dnešní noci existuje: `ssh <nas> 'ls -l ~/deploy/megajob/deploy/backups/db | tail -3'`.
3. V `TEST_LOGINS` je sedm přihlášení pro demo (`docs/deploy.md`, Testovací přihlášení). Pro živou pozvánku
   měj po ruce vlastní e-mail, který v MegaJobu ještě není.
4. Ráno v den dema: `docker compose run --rm api demo` (`docs/demo.md`, Příprava).
5. Na telefonech je appka z TestFlightu a jde se přihlásit 2. a 7. testovacím přihlášením.

## 2. Demo (30 minut)

Podle `docs/demo.md`. Nech koordinátora, ať si v appce sám projde den řemeslníka: je to část, kterou bude
vysvětlovat svým lidem.

## 3. Rozhovor (30 až 45 minut, hned po demu)

Cílem je rozhodnout, jestli a na které zakázce pilot začne. Ptej se na to, co dělá dnes, ne na názor na appku.

**Jak pracuje dnes**
- Kolik zakázek vede naráz a kolik řemeslníků střídá? Jsou to jednotlivci, nebo party?
- Čím plánuje týden (papír, tabulka, zprávy, telefon)? Kolik času to zabere?
- Jak se dozví, že řemeslník přišel, a že je práce hotová?
- Jak dává vědět zákazníkovi? Jak často zákazník volá?
- Kdy naposledy někdo nepřišel nebo přišel jindy? Co ho to stálo?

**Co si odnesl z dema**
- Co z toho by použil hned zítra? Co je navíc?
- Co by jeho řemeslníci nepřijali? (Poloha při příchodu, fotky, zápis.)
- Co mu chybí, aby na tom vedl ostrou zakázku?

**Podmínky pilotu** (všechny musí platit)
- Má zakázku, která začne do tří týdnů a potrvá aspoň dva týdny.
- Na zakázce jsou dva až pět řemeslníků, kteří mají iPhone a jsou ochotní appku zkusit.
- Zákazník souhlasí, že bude zakázku sledovat v appce.
- Koordinátor zadá šichty do MegaJobu sám a první týden povede zakázku souběžně po svém, jako pojistku.
- Řemeslníci i zákazník vědí, co appka sbírá: poloha jen při příchodu a odchodu, fotky jen z fotoaparátu,
  hlas jen při nahrávání. Odkaz: `https://lioilsources.github.io/MegaJob/privacy.html`.

Zapiš si: počet zakázek a lidí, čím plánuje, tři věci, které mu vadí nejvíc, a doslovné věty.
Když některá podmínka neplatí, pilot nezačínej a domluv se, kdy se ozveš.

## 4. Příprava ostré zakázky (do týdne po rozhovoru)

### Olin
1. **Adresy.** Koordinátor pošle e-maily: svůj, řemeslníků a zákazníka (pro appku z TestFlightu to
   musí být adresa, kam jim dojde pozvánka do testování). E-mail koordinátora
   přidej do `SIGNUP_EMAILS` v `deploy/.env` na NAS a `docker compose up -d api worker`
   (`docs/deploy.md`, E-mail). Ostatní pozve koordinátor sám, do `.env` nepatří.
   Kdo e-mail nemá: jeho telefon přidej do `TEST_LOGINS` s vlastním šestimístným kódem
   (`docs/deploy.md`, Testovací přihlášení); číslo pak píše do pole E-mail. Kód je heslem toho čísla:
   předej ho každému zvlášť a nikam ho nepiš.
2. **Appka.** Pozvi koordinátora, řemeslníky a zákazníka do testování appky (`docs/release.md`).
   Interní skupina TestFlightu je jen pro lidi z našeho vývojářského účtu. Lidé zvenku potřebují externí
   skupinu a ta chce jednorázovou beta recenzi Applu s přihlašovacím číslem a kódem pro recenzenta.
   Zařiď ji hned po rozhovoru, recenze může trvat i několik dní.
3. **Záloha.** Ověř, že noční záloha běží (krok 1.1 a 1.2). Před první ostrou zakázkou pusť jednou
   `docker compose run --rm backup restore-test` (`docs/deploy.md`, Zálohy).
4. Demo prostory nech být. Koordinátor je nevidí, patří demo číslům.

### Koordinátor (v konzoli `https://<CONSOLE_HOST>`, napoprvé s Olinem)
1. Přihlásí se svým e-mailem a kódem, který mu přijde. Vpravo nahoře klepne na svou adresu a vyplní **Vaše jméno**. **Pracovní prostory** → **Nový pracovní prostor**: název firmy.
2. **Místa** → **Nové místo**: adresu vyhledá, okruh pro ověření příchodu nechá 150 m (ve dvoře nebo
   u velkého domu víc). Do pole Přístup napíše, jak se dostat dovnitř; řemeslník to uvidí u šichty.
3. **Zakázky** → **Nová zakázka** na tomto místě. Stav **Běží**, až bude připravená.
4. Na zakázce **osnova**: vrstvy (Příprava, Bourání, …) a v nich práce. Stačí hrubě, jde ji měnit za chodu.
5. **Síť řemeslníků** → pozvat každého řemeslníka e-mailem a jménem, vybrat řemesla. Pozvánka mu přijde
   e-mailem. Jméno z pozvánky uvidí všichni místo adresy, jakmile ji řemeslník přijme; změnit si ho
   může sám v appce (Já → Vaše jméno). Když e-mail nedorazí, nebo je pozvánka na telefon: **Pozvánky** →
   **Odkaz** → **Kopírovat** a poslat zprávou.
6. Na zakázce **Pozvat kontakt**: e-mail zákazníka, jméno a role (Obyvatel dostává příchody a odchody).
7. **Nabídnout šichtu** na první týden. Řemeslník ji uvidí v appce a potvrdí **Beru**.

### Řemeslník a zákazník
1. Nainstalují appku z pozvánky do testování.
2. Otevřou odkaz z e-mailu s pozvánkou, přihlásí se toutéž adresou a kódem, který jim na ni přijde,
   a pozvánku přijmou.
3. V appce se přihlásí stejnou adresou. Řemeslník vidí nabídky v Kalendáři, zákazník zakázku v Zakázkách.

Ostrá zakázka začíná, až každý řemeslník potvrdil aspoň jednu šichtu a zákazník zakázku v appce vidí.

## 5. První dva týdny

### Každý den
| Kdo | Co |
|---|---|
| Řemeslník | **Jsem na místě** → dvě fotky před → práce → dvě fotky po → **Zápis** (kolik je hotovo, poznámka) → **Uzavřít zápis** → **Odcházím** |
| Koordinátor | ráno **Nástěnka**: kdo je na místě, kdo nepřišel, upozornění; večer deník dne |
| Zákazník | appka: Dnes, Deník, Oznámení |
| Olin | `docker ps` (služby běží, `megajob-backup` je `healthy`), `docker logs megajob-api --since 24h` na chyby |

### Jednou týdně (Olin s koordinátorem, 15 minut)
- Kolik šichet prošlo celé (příchod, fotky, uzavřený zápis, odchod) a kolik ne. Proč ne?
- Kolik příchodů bylo neověřených a kolik odeslaných později. Sedí okruh místa?
- Kolikrát koordinátor volal, protože v appce něco nebylo?
- Co říkají řemeslníci a zákazník. Doslovné věty.
- Podklady: zakázka → **Deník v PDF**, **Audit**, vlastník prostoru → **Exportovat všechna data**.

## 6. Když něco nejde

| Co se stalo | Proč | Co udělat |
|---|---|---|
| Kód nepřišel, nejde se přihlásit | adresu nikdo nepozval (kód chodí jen pozvaným), v adrese je překlep, nebo zpráva skončila ve spamu | koordinátor pozve správnou adresu; jinak Olin zkontroluje log API |
| Odkaz pozvánky nefunguje | byl vydán novější, nebo se přihlašuje jiná adresa, než byla pozvána | koordinátor vydá nový **Odkaz** a pošle ho znovu |
| Pozvánka vypršela | platí 14 dní | koordinátor pozve znovu |
| Příchod je „neověřený“ | telefon byl mimo okruh místa nebo neměl polohu | nic se neztratilo, čas platí; koordinátor zváží větší okruh místa |
| Řemeslník neměl signál | příchod, fotky i zápis čekají v telefonu | odešlou se samy, až signál bude; v konzoli je správný čas a značka pozdního odeslání |
| Zápis nejde uzavřít | chybí dvě fotky před, dvě po, nebo procenta | dofotit a doplnit |
| Fotku nejde vybrat z galerie | appka bere jen fotoaparát | je to záměr |
| Šichtu nejde uvolnit | 48 hodin před začátkem je zamčená | jde to jen s důvodem; koordinátor to vidí |
| Konzole nebo API neodpovídá | stack na NAS | Olin: `docs/deploy.md`; obnova dat tamtéž v části Zálohy |

## 7. Konec pilotu

1. Vyhodnocení s koordinátorem podle tří otázek z úvodu a týdenních zápisů.
2. Rozhodnutí: pokračovat další zakázkou, upravit a zkusit znovu, nebo skončit.
3. Data patří koordinátorovi: vlastník prostoru si je kdykoli stáhne (**Exportovat všechna data**).
4. Testovací přihlášení, která už nemají platit, Olin vypne (`docs/deploy.md`, Testovací přihlášení).
