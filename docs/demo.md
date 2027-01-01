# Demo: koupelna Vinohrady

Vymyšlená rekonstrukce koupelny, na které jde za půl hodiny ukázat celý MegaJob: konzoli koordinátora,
appku řemeslníka a appku zákazníka. Všechno je smyšlené: lidé, adresa i zápisy v deníku.

Demo založí jeden příkaz. Zapisuje stejnou cestou jako konzole a appka, takže pro něj platí všechna
pravidla ostrých dat: pozvánky, zámek šichet, ověření příchodu, otisky fotek, audit. Jen přidává, nic nemaže.

## Co v demu je

Pracovní prostor „Koupelna Vinohrady (demo 18. 12.)“ s datem dne, kdy vznikl, a v něm:

| Kdo | Role | Pořadí v `TEST_LOGINS` |
|---|---|---|
| Klára Dvořáková | koordinátorka, vlastní prostor | 1. |
| Petr Novák | obkladač | 2. |
| Mykola Kovalenko | instalatér a topenář, appka ukrajinsky | 3. |
| Tomáš Marek | elektrikář | 4. |
| Jiří Bureš | zedník, bourání, odvoz suti | 5. |
| Lenka Horáková | malířka, sádrokarton | 6. |
| Jana Svobodová | zákaznice, bydlí v bytě | 7. |

- **Místo** „Ukázková 12, Praha 2 – Vinohrady“ s poloměrem 150 m a poznámkou k přístupu.
- **Zakázka** „Koupelna Vinohrady“ s osnovou o čtyřech vrstvách: Příprava, Bourání a hrubé práce,
  Hydroizolace a obklady, Dokončení. První dvě jsou hotové, třetí běží.
- **Šestnáct šichet** v pracovních dnech, od šesti dnů zpět do osmi dnů dopředu:

| Stav | Kolik | Kde ho ukázat |
|---|---|---|
| Hotovo (příchod, fotky, uzavřený zápis, odchod) | 6 | minulé dny: bourání, voda, elektro, jádro 2×, hydroizolace |
| Na místě | 1 | dnes, Petr: příchod 7:42, dvě fotky před |
| Potvrzeno, ale nepřišel | 1 | dnes, Jiří: šichta 7:30–9:30 bez příchodu |
| Potvrzeno | 1 | příští pracovní den, Mykola (v pátek a o víkendu vyjde jako Předběžně, zámek je 48 hodin před začátkem) |
| Předběžně | 1 | za tři pracovní dny, Petr |
| Nabídka | 3 | Petr 2×, Mykola |
| Odmítnuto | 1 | Lenka, strop |
| Uvolněno s důvodem | 1 | Tomáš, kompletace elektro |
| Zrušeno s důvodem | 1 | Mykola, sprchová zástěna |

- **Čtyři příběhy**, na kterých je vidět, co systém hlídá:
  1. Tomáš potvrdil příchod už ve velkoobchodě: **příchod mimo místo stavby**, koordinátorka má upozornění.
  2. Mykola odcházel ze sklepa bez signálu: odchod se **odeslal o 40 minut později**, čas je ten správný.
  3. Jiří dal druhý den jako fotku „před“ včerejší fotku „po“: **shoda s fotkou jiné šichty**.
  4. Jiří dnes ráno nepřišel: **bez příchodu 20 minut po začátku**.

Fotky jsou vygenerované obrázky dlaždic (staré hnědé „před“, světlé „po“), ne skutečné fotky. Poloha se
neukládá ani v demu: zůstává jen čas a to, jestli příchod vyšel v okruhu místa.

## Příprava

1. **Sedm testovacích přihlášení.** V `deploy/.env` na NAS musí mít `TEST_LOGINS` aspoň sedm adres
   s kódy (`docs/deploy.md`, Testovací přihlášení): adresy na `example.com`, na které nic neodchází.
   Prvních sedm hraje role z tabulky výše, v tomto pořadí. Jiné obsazení: `demo -logins a@…,b@…`
   (sedm adres, stejné pořadí). Po změně `.env`: `docker compose up -d api worker`.
   Všechno naráz z Macu: `make test-logins NAS=<nas>` (založí přihlášení, restartuje API a pustí demo);
   adresu a kód role ukáže `make test-login NAS=<nas> N=1` (1 Klára, 2 Petr, 7 Jana).
2. **Založ demo ráno v den, kdy ho ukazuješ:**

   ```
   ssh <nas> 'cd ~/deploy/megajob/deploy && docker compose run --rm api demo'
   ```

   Vypíše prostor, lidi (z čísel jen konce) a počty šichet podle stavu. „Dnešek“ dema je den spuštění.
   Co se toho dne stalo po okamžiku spuštění, v demu není: spuštěné v 9:00 má Petra na místě,
   spuštěné po 11:15 má jeho dnešní šichtu celou hotovou. Nejlíp vyjde mezi 8:00 a 11:00.
   Ostatní dny dema jsou pracovní; jen „dnešek“ je den spuštění, i kdyby to byla sobota.
3. **Druhý den znovu:** stejný příkaz založí nový prostor s novým datem. Staré prostory zůstávají
   (koordinátorka je má v seznamu). Druhé demo téhož dne: `demo -label B`.
4. **Zařízení:** notebook s konzolí `https://<CONSOLE_HOST>` (Klára, 1. přihlášení) a dva telefony s appkou
   z TestFlightu: jeden jako Petr (2. přihlášení), druhý jako Jana (7. přihlášení). S jedním telefonem se mezi
   nimi přepíná přes Já → Odhlásit. Android build zatím není (`docs/release.md`).
5. Lokálně proti vývojové databázi: `make demo` (chce `DATABASE_URL`, `S3_ENDPOINT` a `TEST_LOGINS` nebo `-logins`).

## Scénář na 30 minut

### 1. Koordinátorka v konzoli (10 min)
1. Přihlas se 1. číslem. **Pracovní prostory** → „Koupelna Vinohrady (demo …)“.
2. **Nástěnka**: dnešní den. Petr je „Na místě od 7:42“, u Jiřího svítí „Nepřišel ani 20 minut po začátku“.
   V Upozornění je i odmítnutí od Lenky, uvolnění od Tomáše, příchod mimo místo a shoda fotky.
   Řekni: nástěnka je pohled „co dnes hoří“, obnovuje se sama.
3. **Zakázky** → Koupelna Vinohrady. Osnova: vrstvy, práce, kontrolní body („Tlaková zkouška a fotky rozvodů
   před zakrytím“), technologické přestávky („Zrání hydroizolace 24 hodin“). Ukaž vložení kroku doprostřed.
4. Tamtéž **šichty**: nabídka, předběžně, potvrzeno, odmítnuto, uvolněno s důvodem, zrušeno s důvodem.
   Řekni: systém práci nabízí, nepřiděluje; odmítnutí nemá pro řemeslníka žádný dopad.
5. Tamtéž **deník**: šest uzavřených dnů s fotkami před a po, procenty, poznámkou a materiálem.
   U Jiřího druhého dne je značka shody fotky, u Tomáše neověřený příchod.
6. **Síť řemeslníků**: pět lidí, profese, soukromá poznámka a hodnocení (vidí je jen tento prostor).

### 2. Řemeslník v appce (8 min)
1. Telefon přihlášený 2. číslem (Petr). **Dnes**: šichta „Na místě“, adresa a přístup („Klíče jsou ve schránce…“).
2. Dvakrát **Fotka po** (appka fotí jen fotoaparátem, z galerie nahrát nejde), **Zápis**: kolik je hotovo,
   poznámka, **Uzavřít zápis**. Bez dvou fotek před a dvou po uzavřít nejde.
3. **Odcházím**. Telefon není na Vinohradech, takže odchod vyjde mimo okruh; v konzoli je čas, ne místo.
4. **Kalendář**: nabídka na další týden → **Beru**. Stav je Předběžně; 48 hodin před začátkem se šichta
   zamkne na Potvrzeno a uvolnit ji pak jde jen s důvodem.
5. Na Nástěnce v konzoli je změna vidět do 15 sekund, stránka zakázky se obnoví načtením.

### 3. Zákaznice v appce (5 min)
1. Druhý telefon, 7. přihlášení (Jana). **Zakázky** → Koupelna Vinohrady.
2. **Dnes**: kdo je na místě a od kdy. **Deník**: dny, fotky, poznámky, kolik je hotovo. **Osnova**: co je hotové a co přijde.
3. **Oznámení**: příchody, odchody a souhrn dne. Řekni: zákazník vidí časy a výsledek, nikdy polohu řemeslníka.

### 4. Naživo: pozvánka a nová šichta (5 min)
1. Konzole → **Síť řemeslníků** → pozvi e-mail, který v MegaJobu ještě není (třeba svůj druhý).
   Adresa z dema se nehodí: na `example.com` pošta nechodí.
2. Pozvánka přijde e-mailem. Pozvaný odkaz otevře, přihlásí se kódem z e-mailu a je v síti.
   Když e-mail nedorazí: **Pozvánky** → **Odkaz** → **Kopírovat** a pošli ho zprávou.
3. Zakázka → nová šichta pro Petra na zítřek → v appce se po obnovení seznamu objeví nabídka → **Beru**.

### 5. Závěr (2 min)
- Zakázka → **Deník v PDF**: podklad pro zákazníka nebo spor.
- **Audit**: kdo co změnil a proč. U minulých dnů dema je časem zápisu den založení dema, čas události je v záznamu.
- Vlastník prostoru → **Exportovat všechna data**: všechno jde kdykoli odnést.

Co po demu: rozhovor a první ostrá zakázka jsou v `docs/pilot-runbook.md`.

## Co demo neumí a na co si dát pozor

- **Demo běží na testovacích přihlášeních** z `TEST_LOGINS`: adresy na `example.com` s pevným kódem,
  žádné e-maily. V ostrém prostoru se lidé přihlašují svým e-mailem a pozvánka i kód jim přijdou
  na adresu (`docs/deploy.md`, Přihlášení).
- **Push notifikace nejsou.** Oznámení jsou v appce v části Oznámení; telefon sám neupozorní.
- **Jména** lidem zapsal příkaz `demo`. V ostrém prostoru jméno napíše koordinátor do pozvánky a každý si ho
  změní sám: v appce Já → Vaše jméno, v konzoli klepnutím na své jméno nebo číslo vpravo nahoře.
- **Hlasové poznámky** v demu nejsou. Nahrát ji jde naživo v Zápisu; přepis je na NAS vypnutý.
- **Ověřený příchod naživo:** založ v konzoli **Místa** → Nové místo na adrese, kde sedíte, a nabídni šichtu
  na zakázce na tomto místě. Příchod pak vyjde „Příchod ověřen“.
- **Demo data nejdou smazat** příkazem ani v konzoli. Prostory z dřívějších dnů zůstávají v seznamu.
- Když číslo hraje v demu a zároveň ho někdo používá jinak, demo mu jméno nepřepíše a jeho šichty z jiných prostorů zůstanou.
