# MegaJob — plán projektu, verze 5 (handoff pro Opus)

> Verze 5 · 26. 11. 2026 · dřívější pracovní název: UberJobs
> **Nahrazuje** všechny verze `UBERJOBS_PLAN.md` i `UBERJOBS_ARCHITEKT_PLAN.md`. Staré soubory smaž, tento je jediný zdroj.
> Web produktu má vlastní plán: `MEGAJOB_WEB_PLAN.md`.
> Až Opus začne stavět, další změny půjdou jako přírůstky (`MEGAJOB_<TÉMA>_PLAN.md`) a tento soubor se už přepisovat nebude.

## 0. Jak dokument číst

- **Část A (kap. 1–19)** je produkt a byznys. Rozhodnutí v ní dělá Ol1n.
- **Část B (kap. 20–26)** je stavební specifikace pro Opus.
- Opus staví **jen Fázi 1** (kap. 22.2), a to až po odškrtnutí STOP 1–6 a 13 (kap. 25).
- Značky: **[FAKT]** ověřeno rešerší (zdroje v kap. 27) · **[HYPOTÉZA]** můj odhad k ověření v terénu · **[PRÁVNÍK]** potvrdit s právníkem nebo daňovým poradcem.
- Pojmy: **poptávka** = zákazník („chci koupelnu"), **nabídka** = to, co zákazník dostane ke schválení (rozsah, tým, cena, termín), **zakázka** = přijatá nabídka.

Co je nového proti verzi 1 a přírůstku:

- Dvě cesty jedním systémem: **Cesta A** (zakázku řídí architekt) a **Cesta B** (přímý tok bez architekta) — kap. 7.
- Závazek řemeslníka má **tři stupně**: nabídnuto → drženo → závazné, se zámkem před začátkem. Základ je už ve Fázi 1.
- Zakázka může mít **víc kontaktů zákazníka** (správce, obyvatel, důvěrník).
- **Třídy složitosti** A, B, C a role **mistr zakázky**.
- **Verze 3:** žádné platby za práci přes systém. Platí se přímo; systém vede jen platební kalendář a potvrzení.
- **Verze 3:** monetizace přes placené doplňky — topování, urychlení, priorita, kvalita (kap. 14). Fáze 4 má nový obsah.
- **Verze 4:** platby jsou na očích podle vzoru TerraReality — QR Platba, párování z banky, tři úrovně ověření (kap. 14.1).
- **Verze 4:** platby jako hodnocení plátce — platební profil (kap. 9.6).
- **Verze 4:** stack a konvence srovnané s TerraReality; seznam modulů k převzetí (kap. 20.1).
- **Verze 5:** název MegaJob; „platí víc" u spotřebitelů jen jako poloha ceny nabídky; společná knihovna s TerraReality (kap. 20.2); web má vlastní plán.

---

# ČÁST A — PRODUKT A BYZNYS

## 1. Shrnutí

MegaJob vede rekonstrukci od poptávky po předání: rozloží ji na kroky, obsadí je řemeslníky, hlídá harmonogram a drží nad ní dozor — deník s fotkami před a po a ověřenou přítomností na místě.

```
              ┌─ Cesta A: zakázku řídí ARCHITEKT naším nástrojem ─┐
Zákazník ─────┤                                                   ├─► Tok zakázky ─► Šichty ─► Deník a Dozor
              └─ Cesta B: PŘÍMÝ TOK, plán sestaví systém ─────────┘        ▲
                                                                            │
                       POOL ověřených řemeslníků ──────────────────────────┘
```

- **Cesta A rozjíždí produkt.** Architekti přivedou své řemeslníky i zakázky. Z jejich práce vzniknou ověřené reference a data o trváních a cenách.
- **Pool** vzniká z řemeslníků, kteří se rozhodnou být vidět i mimo síť svého architekta.
- **Cesta B je cíl.** Zákazník podá „přihlášku", systém připraví plán s řemeslníky z poolu, zákazník a řemeslníci si ho odsouhlasí.

### Pět věcí, které určují návrh

1. **Úzké hrdlo jsou řemeslníci, ne poptávka.** Dobrý řemeslník má diář plný na měsíce [FAKT]. Neprodáváme mu „víc práce", ale méně ježdění, žádné nacenění zadarmo, jistotu zaplacení a lepší skladbu týdne. Nováčkovi rychlou reputaci.
2. **Systém nabízí, nepřiděluje.** Řemeslník má vlastní ceník, vlastní dostupnost a právo odmítnout. Je to i právní nutnost (kap. 19).
3. **Plán zakázky není dispečink jízd.** Je to projekt s návaznostmi, pauzami, kontrolními body a nejistým trváním.
4. **Volné přeskládání potřebuje zámek.** Řemeslník může vzít lepší nabídku, ale jen do určité chvíle. Rozbouranou koupelnu opustit nejde (kap. 7.3).
5. **Peníze za práci systémem netečou, ale jsou vidět.** Zákazník platí řemeslníkovi přímo QR kódem; systém platbu spáruje a ukáže dluh (kap. 14.1). Z plateb vzniká hodnocení plátce (kap. 9.6). Platforma vydělává na placených doplňcích: viditelnost, rychlost, přednost, nadstandard. Reputace se koupit nedá.

### Co je lehké a co těžké

| Lehké (software) | Těžké (provoz a právo) |
|---|---|
| Deník, fotky, ověření přítomnosti | Získat a udržet dobré řemeslníky |
| Osnova, kalendář, nabídky, notifikace | Odpovědnost za vady a škody |
| Rozpad podle bloků | Plánování při skluzech a změnách |
| Hodnocení a řazení | Objem: model doplňků vydělá až při hodně zakázkách |
| | Kdo rozhoduje na místě, když není architekt |

## 2. Trh a konkurence

### 2.1 Fakta

- Za 30 let ubylo kolem 300 tisíc řemeslníků, chybí jich zhruba 100 tisíc (data ČSÚ, 2026) [FAKT].
- 87 % lidí nedostatek pociťuje, hlavně na cenách a čekacích lhůtách [FAKT].
- Čekací lhůty jsou v měsících; lidé chybějí v 60 % stavebních firem; přibývá podvodných nabídek [FAKT].
- Rekonstrukce koupelny stojí 50–300 tisíc Kč [FAKT].
- Dvě recenze, které popisují naše bolesti [FAKT]: malá koupelna za 106 300 Kč slíbená na 20 dní a předaná o tři týdny později; jiná skončila na více než trojnásobku nabídky po přidání požadavků.
- Zákazníci nejvíc chválí člověka, který za řemeslníky ručí a hlídá návaznost, a to, že nemuseli brát dovolenou na hlídání bytu [FAKT].

### 2.2 Kdo už co dělá

| Hráč | Co dělá | Co nedělá |
|---|---|---|
| **NejŘemeslníci** — 17 let, 30+ tisíc firem, 450 tisíc zakázek [FAKT] | Tržiště poptávek; řemeslník platí za poptávky; zákazník vybírá sám; hodnocení jen ze zakázek přes portál [FAKT] | Koordinace víc řemesel, plán, dozor |
| **Stavario** a další deníkové aplikace (StavX, STAVEE, Construct.io, Buildo) [FAKT] | Elektronický stavební deník, docházka, majetek. Stavario propaguje i portál NejŘemeslníci [FAKT] | Podle popisů míří na jednu firmu a její zaměstnance; síť samostatných řemeslníků napříč firmami neřeší (ověřit, spike S12) |
| Zahraniční nástroje (Buildertrend, Fieldwire) [FAKT] | Řízení staveb s klientským portálem | Český trh, síť řemeslníků |
| Rekonstrukční firmy a architekti s realizací | Osobní ručení, vlastní okruh lidí | Kapacita jednoho člověka, průhlednost na dálku |

### 2.3 Mezera

Hledání řemeslníků i samotný deník jsou obsazené. Volné je spojení: **tok zakázky přes víc řemesel + jeden kalendář samostatného řemeslníka napříč zadavateli + průkazný dozor pro zákazníka** [HYPOTÉZA].

Skutečný soupeř v terénu jsou skupinové chaty a telefon. Pro řemeslníka musí být appka jednodušší než poslat fotku do chatu.

### 2.4 Varování

Made Renovation (USA): koupelny na klíč s pevnou cenou a „tech" koordinací, 32 mil. USD od investorů, konec v říjnu 2023 [FAKT]. Zákazníci popisovali půlroční zpoždění a platby, které se nedostaly k lidem, co práci dělali [FAKT]. Poučení: peníze nikdy přes vlastní účet, žádná pevná cena bez dat, růst jen s ověřenou kapacitou.

## 3. Klíčová rozhodnutí

| # | Rozhodnutí | Důvod |
|---|---|---|
| **D1** | **Dvě cesty, jedno jádro.** Cesta A první, Cesta B až na jejích datech | Architekti řeší studený start; přímý tok bez dat a poolu nejde |
| **D2** | První zákazník nástroje je **„architekt"** (kap. 6) | Má zakázky i řemeslníky, brzdí ho režie |
| **D3** | V přímém toku je **koordinace uzel jako každý jiný** a obsazuje se z poolu (mistr zakázky, u složitých zakázek architekt) | Někdo musí rozhodovat na místě |
| **D4** | **Autonomie řemeslníka**: vlastní ceník a dostupnost, odmítnutí bez sankce, zastoupení deklarovaným členem party | Zákon o platformové práci [PRÁVNÍK] |
| **D5** | **Tři stupně závazku** se zámkem: nabídnuto → drženo → závazné | Umožní přeskládání a přitom ochrání zákazníka |
| **D6** | Síť architekta je **soukromá**; do poolu vstupuje řemeslník **sám** | Bez toho architekti nepřijdou |
| **D7** | Reputace **jen z ověřených zakázek**, s průzkumným bonusem pro nováčky | Zadání; odolnost proti falešným recenzím |
| **D8** | **Platforma nikdy nedrží peníze za práci.** Vytváří platební pokyny (QR), čte účet příjemce jen ke čtení a páruje platby se závazky — jako TerraReality | Odpadá platební regulace i důvod systém obcházet; platby jsou přesto vidět |
| **D9** | Smlouvy: Cesta A — smluvní stranou je architekt. Cesta B — každý dodavatel uzavírá smlouvu se zákazníkem přímo a ručí za svůj balíček; platforma je zprostředkovatel a nástroj, garanci nedává | Omezuje odpovědnost [PRÁVNÍK] |
| **D10** | Produkt se jmenuje **MegaJob** | Rozhodnuto. Před zveřejněním ověřit ochrannou známku a doménu |
| **D11** | **s.r.o. před spuštěním přímého toku** (doporučení) | Bez plateb a garance je riziko menší, ale OSVČ ručí celým majetkem [PRÁVNÍK] |
| **D12** | **Architektům říct o přímém toku předem** | Plán postavený na zamlčení se rozbije při prvním dotazu (kap. 7.9) |
| **D13** | **Platí se za viditelnost, rychlost, přednost a nadstandard — nikdy za hodnocení.** Placené je vždy označené | Důvěra je to, co nás odliší od inzertního portálu; označení je i zákonná povinnost |
| **D14** | **Platby jsou hodnocení plátce.** Profil vzniká z faktů, je vysvětlitelný a nikdy sám nerozhoduje | Řemeslník ví, do čeho jde; dobrý plátce obsadí zakázku rychleji |

## 4. Role a slovník

| Pojem | Význam |
|---|---|
| **Zákazník** | Objednává rekonstrukci. Zakázka může mít víc kontaktů: **správce** (schvaluje a platí), **obyvatel** (je na místě), **důvěrník** (spoluschvaluje změny) |
| **Dodavatel** | OSVČ nebo firma; smluvní strana |
| **Člen** | Konkrétní člověk, který přijde na místo |
| **Parta** | Dodavatelé, kteří spolu běžně dělají; má vedoucího |
| **Architekt** | Zákazník nástroje, který řídí zakázky. V produktu „Koordinátor" (STOP 4), v kódu `coordinator` |
| **Mistr zakázky** | Řemeslník z poolu, který v přímém toku za příplatek rozhoduje na místě a přebírá práci ostatních |
| **Podpora** | Člověk platformy: spory, výjimky, zásahy do účtů |
| **Pool** | Ověření řemeslníci, kteří chtějí dostávat nabídky i mimo síť svého architekta |
| **Pracovní prostor** | Oddělený svět jednoho architekta: jeho lidé, síť, zakázky |
| **Zakázka → Vrstva → Balíček → Šichta** | Rekonstrukce → etapa → práce jednoho řemesla → jedna návštěva na místě |
| **Blok** | Uložená, znovupoužitelná vrstva nebo balíček |
| **Brána** | Kontrolní bod, bez kterého se nepokračuje |
| **Předávka** | Převzetí práce dalším řemeslem, s kontrolním seznamem |
| **Nález** | Výstup prohlídky, který může změnit rozsah |
| **Verze nabídky** | Stav rozsahu, ceny a termínu, který zákazník schvaluje |
| **Držení / Zámek / Uvolnění / Náhrada** | Předběžné přijetí / okamžik, kdy se stává závazným / vrácení přijaté práce / obsazení uvolněného místa |
| **Deník** | Denní záznam: časy, fotky, co se udělalo, problémy |

## 5. Tok zakázky

Platí pro obě cesty. Liší se jen tím, kdo tok skládá: architekt, nebo systém.

### 5.1 Strom uzlů

Zakázka je strom: Zakázka → Vrstva → Balíček → (podúkol). Uzel jde vložit kdykoli a kamkoli, i do rozjeté zakázky.

**Rozděl a panuj:** hrubé vrstvy se dají předat partě a její vedoucí si je rozpadne na vlastní kroky a lidi.

### 5.2 Druhy uzlů

Druh určuje chování. Řemeslo je jen štítek.

| Druh | Příklad | Chování |
|---|---|---|
| `layer` | „Bourání", „Podlahy" | Kontejner: pořadí, souhrn termínu a ceny |
| `package` | „Hydroizolace" | Šichty, deník, předávka |
| `inspection` | Statik, revize elektro, stoupačky, požární specialista | Výstup je nález, který navrhne změny osnovy |
| `delivery` | Dodávka obkladů | Dodavatel, termín, místo složení, potvrzení fotkou |
| `service` | Stěhování, kontejner, lešení, úklid, **koordinace** | Termín, dodavatel, potvrzení |
| `approval` | SVJ, úřad, odstávka vody, souhlas zákazníka | Kdo, do kdy, příloha; blokuje následníky |
| `gate` | Foto rozvodů před zakrytím | Kontrolní bod |
| `wait` | Schnutí 24 h | Pauza bez lidí |

### 5.3 Otevřený číselník řemesel

Řemesla jsou data. Kdokoli s právem úprav přidá nové a hned ho použije; platforma slučuje duplicity. Výchozí seznam:

instalatér, topenář, elektrikář, revizní technik, plynař, zedník, bourací práce, obkladač, podlahář, malíř, sádrokartonář, štukatér, truhlář, tesař, pokrývač, klempíř, zámečník, sklenář, kamnář, kominík, fasádník, izolatér, statik, projektant, požární specialista, geodet, montáž kuchyní, montáž nábytku, okna a dveře, stínění, klimatizace a vzduchotechnika, stěhování, úklid, odvoz suti a kontejnery, lešení, zahradník, koordinace.

### 5.4 Verze nabídky

1. **Verze 0 — orientační**: hrubé vrstvy, cena a termín jako rozpětí.
2. **Vrstva Prohlídky** (účtuje se zvlášť).
3. **Nálezy** → návrh změn: přidat vrstvu, změnit rozsah, zastavit.
4. **Verze 1 — závazná** pro známé vrstvy, rozpětí pro neznámé.
5. **Zakázka** = přijatá verze.
6. **Dodatky**: nová vrstva nebo vícepráce = další verze.

Zákazník u každé verze vidí rozdíl proti minulé a schvaluje v appce. Vícepráce se vždy schvalují předem.

### 5.5 Bloky a asistent

- **Bloky**: soukromá knihovna architekta, sdílená knihovna sítě, ověřené bloky platformy (ty používá přímý tok).
- **Asistent rozpadu (LLM)**: ze zadání hlasem, textem, fotkami a videem navrhne vrstvy z bloků, balíčky, vazby, obvyklá trvání, materiál a otázky k vyjasnění. Vždy jen návrh.

### 5.6 Třídy složitosti

| Třída | Co | Kdo rozhoduje na místě | V přímém toku |
|---|---|---|---|
| **A** | Jedno řemeslo, do dvou dnů (malování pokoje, výměna baterie) | Nikdo navíc | První |
| **B** | Standardní sada bloků, 3–8 řemesel, bez povolení a zásahu do nosných konstrukcí (koupelna, kuchyň, podlahy) | Mistr zakázky z poolu | Po kalibraci bloků |
| **C** | Celý byt nebo dům, změny dispozic, statika, povolení | Koordinátor z poolu (architekt, stavbyvedoucí) jako placený uzel | Poslední |

### 5.7 První sada bloků: koupelna v bytovém domě (třída B)

Trvání jsou výchozí odhady [HYPOTÉZA]. Sloupce „Pauza po" a „Brána" se při načtení stanou uzly `wait` a `gate`.

| # | Balíček | Řemeslo | Trvání | Závisí na | Pauza po | Brána |
|---|---|---|---|---|---|---|
| 1 | Prohlídka a upřesnění rozsahu | technik / mistr | 2 h | — | — | Zákazník schválí verzi 1 |
| 2 | Demontáž, bourání, odvoz suti | bourací práce | 1–2 dny | 1 | — | Foto po vybourání |
| 3 | Hrubé rozvody vody a odpadu | instalatér | 1 den | 2 | — | Tlaková zkouška, foto před zakrytím |
| 4 | Hrubá elektroinstalace | elektrikář | 0,5–1 den | 2 | — | Foto tras před zakrytím |
| 5 | Jádro, omítky, vyrovnání podlahy | zedník | 2–3 dny | 3, 4 | 1–7 dní | Rovinnost (předávka) |
| 6 | Hydroizolace | obkladač | 0,5 dne | 5 | 12–24 h | Foto celé plochy |
| 7 | Obklady, dlažba, spárování | obkladač | 3–5 dní | 6 | 24 h | — |
| 8 | Strop: SDK, malba | malíř, sádrokartonář | 0,5–1 den | 7 | schnutí | — |
| 9 | Kompletace sanity | instalatér | 1 den | 7, 8 | — | Zkouška těsnosti |
| 10 | Sprchová zástěna na míru | sklenář | 1 h + 3 h | 7 + dodací lhůta | — | — |
| 11 | Kompletace elektro, revize | elektrikář, revizní technik | 0,5 dne | 8 | — | Revizní zpráva |
| 12 | Dveře, prahy, silikony | truhlář, podlahář | 0,5 dne | 9 | 24 h | — |
| 13 | Úklid a předání | úklid, mistr | 0,5 dne | 9–12 | — | Předávací protokol |

Příklad třídy C (celý byt) [ilustrace]: Prohlídky → Projekt a souhlasy → Vyklizení a stěhování → Bourání a suť → Hrubé instalace → Zednické práce → Podlahy → Obklady → Malby → Truhlář a kuchyně → Kompletace → Úklid → Stěhování zpět → Předání.

## 6. Cesta A: nástroj pro architekty

### 6.1 Kdo je „architekt"

Člověk, který dnes rekonstrukci řídí sám z telefonu, tabulky a skupinových chatů.

| Segment | Proč sedí |
|---|---|
| **Interiéroví designéři a architekti s realizací** | Víc zakázek naráz, žádná vlastní parta, zákazník chce zprávy. Doporučený začátek [HYPOTÉZA]. Tuto službu na trhu běžně nabízejí [FAKT] |
| **Investoři a správci bytů** | Zákazník i architekt v jednom, zakázky se opakují. Druhý doporučený segment [HYPOTÉZA] |
| Stavbyvedoucí na volné noze, technický dozor | Řízení je jejich řemeslo |
| Majitelé malých firem, vedoucí part | Mají vlastní lidi; tady už jsou zavedené deníkové aplikace |
| Realizační manažeři studií | Hodně souběžných montáží |

Chráněné je označení „autorizovaný architekt" [FAKT] a většina uživatelů architekty není — proto v produktu neutrální název role.

### 6.2 Co mu nástroj slibuje

**„Zvládneš víc zakázek najednou."** Ubírá režii: obvolávání (kalendář, potvrzení), kontrolu přítomnosti (ověřený check-in), dotazy zákazníka (dívá se sám), dokládání (deník), přeskládání plánu (osnova), materiál (nákupní seznam), hlídání plateb (závazky, QR, párování; od Fáze 4).

### 6.3 Pracovní prostory a soukromí

| Data | Vlastní architekt | Jiný architekt | Řemeslník | Zákazník |
|---|---|---|---|---|
| Zakázka, adresa, zákazník | ano | ne | jen své šichty | své |
| Šichty řemeslníka u jiného zadavatele | jen „obsazeno" | jen „volno / obsazeno", pokud řemeslník sdílí | vše | — |
| Soukromé poznámky a hodnocení | ano | ne | ne | ne |
| Dohodnuté ceny | ano | ne | své | ne (vidí cenu zakázky) |
| Síťová reputace | ano | ano | svou | po přiřazení |

Řemeslník má jeden účet a jeden kalendář u všech zadavatelů. Export všech dat prostoru jedním úkonem.

### 6.4 Co architektovi přinese síť

Volné kapacity cizích řemeslníků (Fáze 3), poptávky třídy C z přímého toku a placenou roli koordinátora v něm (Fáze 5).

## 7. Cesta B: přímý tok bez architekta

### 7.1 Průběh

1. **Přihláška.** Zákazník (nebo příbuzný za něj) popíše, co chce: průvodce, hlas, fotky, video. Uvede kontakty: kdo schvaluje, kdo je na místě, kdo je důvěrník.
2. **Verze 0.** Asistent složí osnovu z ověřených bloků, určí třídu, dá rozpětí ceny a termínu.
3. **Prohlídka.** Placený uzel obsazený technikem nebo mistrem z poolu. Nálezy zpřesní rozsah.
4. **Plán se skupinami.** Systém sestaví harmonogram a ke každému balíčku navrhne **skupinu 2–4 řemeslníků** z poolu, ne jednoho člověka.
5. **Souhlas zákazníka.** Schvaluje rozsah, cenu, termín a skupiny. Kohokoli může ze skupiny vyřadit.
6. **Souhlas řemeslníků.** Nabídka jde nejlepšímu ze skupiny; přijetím ji **drží** (kap. 7.3). Odmítne-li, jde dalšímu.
7. **Kontrola před startem.** Tři pracovní dny před prvním bouracím krokem všichni držitelé potvrdí závazně. Zakázka nezačne s dírou.
8. **Platební kalendář.** Nabídka říká, kdy a kolik zákazník zaplatí kterému dodavateli. Platí se přímo QR kódem; platba se spáruje z banky nebo ji potvrdí příjemce (kap. 14.1).
9. **Průběh** jako v Cestě A: šichty, deník, předávky, brány, verze při změnách. Na místě rozhoduje mistr zakázky.
10. **Předání, doplatek, hodnocení, záruka.**

### 7.2 Kdo nahradí architekta

| Funkce architekta | V přímém toku |
|---|---|
| Pochopit zákazníka, sepsat rozsah | Průvodce, asistent, ověřené bloky, prohlídka |
| Sestavit tým a plán | Systém (kap. 8) |
| Rozhodovat na místě | **Mistr zakázky** (třída B), koordinátor z poolu (třída C) |
| Hlídat kvalitu | Předávky mezi řemesly, brány s fotkami, namátkové kontroly |
| Řešit spory | Deník jako důkaz, mediace podporou, dopad do reputace obou stran |
| Peníze | Přímo mezi zákazníkem a dodavatelem podle platebního kalendáře |
| Ručit | Každý dodavatel za svůj balíček; platforma za software a zprostředkování [PRÁVNÍK] |

Mistr zakázky je obvykle řemeslo s největším podílem práce nebo vedoucí party. Dostává za to příplatek jako položku nabídky a má vlastní rozměr reputace.

### 7.3 Tři stupně závazku a zámek

| Stupeň | Co znamená | Co vidí zákazník |
|---|---|---|
| **Nabídnuto** | Čeká se na řemeslníka | „Oslovujeme" |
| **Drženo** | Řemeslník předběžně přijal; může bez následků uvolnit | „Předběžně" |
| **Závazné** | Po zámku; uvolnit jde jen výměnou nebo z vážného důvodu | „Potvrzeno" |

**Zámek** (výchozí hodnoty [HYPOTÉZA], v konfiguraci):

| Typ šichty | Zámek před začátkem |
|---|---|
| Mikro | 24 h |
| Půlden, den | 3 pracovní dny |
| Blok | 7 dní |

**Zámek zakázky:** jakmile začne první bourací krok, všechny navazující balíčky jsou závazné. Rozjetou zakázku opustit nejde.

Po zámku: uvolnění jen **výměnou** (řemeslník sám přivede náhradu se stejnou nebo vyšší reputací a zákazník souhlasí) nebo z vážného důvodu. Jinak se započítá do spolehlivosti; případné storno je věc smlouvy mezi dodavatelem a zákazníkem. To není sankce za odmítnutí, ale následek zrušení uzavřené dohody.

### 7.4 Přeskládání: uvolnění a náhrada

Řemeslník může drženou práci pustit kvůli lepší. Co je „lepší", rozhoduje on; appka mu ukáže srovnání: výdělek za den po odečtení dojezdu, délka bloku, vzdálenost, návaznost v kalendáři, kdo dělá před ním a po něm.

Pravidla držení:

- Dvě časově se kryjící nabídky držet nejde. Přijetím nové se stará uvolní.
- Uvolněné místo se hned nabídne dalšímu.

Postup náhrady:

1. **Stejný termín, další ze schválené skupiny.** Přijme-li, zákazník jen dostane oznámení — tuhle skupinu už schválil.
2. **Stejný termín, někdo mimo skupinu.** Zákazník rozhoduje (7.5).
3. **Nikdo na stejný termín.** Systém navrhne nejmenší možný posun a spočítá dopad na navazující balíčky.

**Tlumení kaskád:**

- Nejdřív stejný slot, posun jen v rámci rezervy zakázky.
- Přeplánování běží v dávkách (dvakrát denně), ne po každé změně.
- Zákazník dostává jedno souhrnné oznámení denně; hned jen to, co vyžaduje jeho rozhodnutí.

Je to princip **odloženého přijetí**: řemeslník drží nejlepší nabídku, kterou zatím má, ostatní vrací dál, a v okamžiku zámku se držení stane závazkem.

### 7.5 Co vidí a může zákazník

Při každé změně: **kdo odchází, kdo přichází** (karta s hodnocením a fotkami práce), **od kdy**, dopad na termín a cenu.

Možnosti:

- **Přijmout**
- **Chci jiného** → hledá se dál
- **Počkat** na původní kvalitu nebo termín
- **Zatraktivnit zakázku**: rozšířit termínové okno, zvýšit cenu práce (jde dodavateli, jako nová verze nabídky), nebo koupit urychlení či topování (jde platformě, kap. 14.2)

Zákazník může předem zapnout automatický souhlas: stejná nebo vyšší reputace, stejný termín, stejná nebo nižší cena.

### 7.6 Ochrana málo atraktivních zakázek

Volné přeskládání znamená, že zakázky v pátém patře bez výtahu budou řemeslníci pouštět první. Proto:

- Každé uvolnění zvyšuje prioritu zakázky: dřív se nabídne nejlepším kandidátům a v širším dojezdu.
- Po dvou uvolněních téhož balíčku se další držitel zavazuje hned (zámek se pro ten balíček ruší).
- Systém zákazníkovi otevřeně řekne, proč je zakázka málo atraktivní a co pomůže.

Tato ochrana je zdarma. Placená priorita (kap. 14.2) ji neruší: zakázka, která už dvakrát přišla o řemeslníka, má přednost i před zaplacenou.

### 7.7 Zranitelní zákazníci

Babička je pro přímý tok nejtěžší zákazník: nepozná kvalitu a snadno podlehne tlaku. Trh přitom hlásí víc podvodných nabídek [FAKT]. Ochrana je zároveň hlavní prodejní argument:

- **Důvěrník**: změny nad nastavenou částku musí potvrdit druhá osoba.
- Platební kalendář je součást nabídky: platí se až po splněné bráně, doporučená záloha má strop a platbu nad nastavenou částku potvrzuje i důvěrník. Appka upozorní na požadavek mimo kalendář.
- Přihlášku může podat a zakázku spravovat příbuzný na dálku — původní scénář „jsem 100 km jinde".
- Přihláška jde podat i hlasem nebo po telefonu.

### 7.8 Podmínky spuštění přímého toku

Přímý tok se nezapne dřív, než platí všechno [HYPOTÉZA u čísel]:

- v zóně je v poolu aspoň 60 řemeslníků a aspoň 5 na každé jádrové řemeslo
- bloky jsou zkalibrované na datech z aspoň 30 dokončených zakázek
- platební kalendář a potvrzení plateb běží (Fáze 4)
- je hotový právní posudek k zákonu o platformové práci a k roli zprostředkovatele; s.r.o. doporučeno (D11)
- podporu dělá konkrétní člověk

Pořadí: třída A → třída B → třída C.

### 7.9 Vztah k architektům

Přímý tok používá řemeslníky a zkušenosti, které do systému přivedli architekti. Kdyby to zjistili až zpětně, odejdou a vezmou lidi s sebou. Proto D12 a tato pravidla:

- Do poolu vstupuje řemeslník sám. Síť architekta, jeho poznámky, ceny, soukromá hodnocení ani soukromé bloky se v přímém toku nepoužijí.
- Přímý tok míří na zakázky, které architekt nechce (třídy A a B). Třída C se nabízí architektům jako placená koordinace.
- Architekt z toho má: poptávky, kapacity z poolu, veřejný profil s ověřenými zakázkami.

## 8. Plánování a matching

### 8.1 Tři vrstvy

Zakázka (pořadí a termíny uzlů) · den řemeslníka (pořadí šichet, dojezdy, prostoje) · přeplánování.

### 8.2 Algoritmus (Fáze 2 jako návrh architektovi, Fáze 5 samostatně)

Deterministický, v čistém Go, bez solveru.

```
vstup: zakázka s uzly a vazbami, okno zákazníka, kandidáti
1. seřaď uzly topologicky
2. pro každý balíček v pořadí:
   a. nejdřív = max(konec předchůdců včetně pauz, materiál na místě, okno zákazníka)
   b. kandidáti = filtr(řemeslo, ověření, dojezd ≤ limit, kapacita)
      Cesta A: síť architekta, pak sdílené kapacity. Cesta B: pool.
   c. pro kandidáta najdi první volný slot ≥ nejdřív
      (kalendář + dojezd z předchozí a na další šichtu toho dne)
   d. spočti skóre (8.3); nech skupinu 2–4 nejlepších
3. sestav návrh: skupina na balíček, konec zakázky, rezerva
4. Cesta A: architekt upraví a potvrdí. Cesta B: schvaluje zákazník.
```

### 8.3 Skóre kandidáta (váhy v konfiguraci)

```
skóre = 0.35 · reputace        (vzorek z rozdělení, kap. 9.3)
      + 0.20 · fit_termínu     (1 − zpoždění proti „nejdřív" / 7 dní, ořez 0..1)
      + 0.15 · fit_trasy       (1 − přidaný dojezd / 60 min, ořez 0..1)
      + 0.10 · afinita_týmu    (předávkové skóre se sousedními řemesly)
      + 0.10 · cena            (pozice v cenovém pásmu úkonu)
      + 0.10 · férovost        (méně práce za 30 dní → vyšší)
```

### 8.4 Nabídka řemeslníkovi

- Obsah: čtvrť (plná adresa až po přijetí), rozsah, termín, cena podle jeho ceníku, kdo dělá před ním a po něm, dojezd z předchozí šichty, platební profil plátce a poloha ceny proti obvyklému pásmu (kap. 9.6).
- Odpovědi: **Beru** (→ drženo) · **Nemůžu** · **Navrhuji jiný termín**.
- Platnost 4 pracovní hodiny, urgentní 30 minut. Pak jde dalšímu.
- Odmítnutí nic nestojí (D4).
- **Burza**: volné balíčky v dojezdu, o které se řemeslník přihlásí sám.

### 8.5 Typy šichet

| Typ | Délka | Příklad |
|---|---|---|
| Mikro | 1–3 h | Silikony, výměna baterie, zaměření |
| Půlden | 4 h | Hydroizolace, kompletace elektro |
| Den | 8 h | Hrubé rozvody |
| Blok | víc dní na jednom místě | Obklady, zednické práce |

Technologické pauzy a okraje dne jsou prostoje — sem appka nabízí mikro-šichty poblíž. Blok se neštěpí.

### 8.6 Přeplánování

- Spouštěče: odchod s nižším % než plán, nahlášený problém, nepříchod, zpožděná dodávka, nesplněná brána, uvolnění.
- Vejde-li se skluz do rezervy, jen informuj. Jinak navrhni dotčeným nové termíny (potvrzují) a zákazníkovi nový konec s důvodem.
- Rezerva: jeden pojistný den na každý týden zakázky.

### 8.7 Plánování po vlnách

Do úrovně šichet se plánují jen nejbližší jedna až dvě vrstvy. Vzdálenější mají hrubý termín po týdnech a obsazují se průběžně.

### 8.8 Parta jako celek

Parta může přijmout celou vrstvu nebo zakázku; vedoucí ji rozdělí. Reputace se počítá partě i jednotlivcům.

### 8.9 Optimalizace (Fáze 7)

Matice dojezdů, vyplňování prostojů, výjezdní dny, vyrovnání vytížení, solver jako samostatná služba.

## 9. Pool a reputace

### 9.1 Vstup do poolu

Ověřená totožnost a živnost, pojištění odpovědnosti, aspoň tři ověřené zakázky (z práce pro architekty nebo z programu pro nováčky), síťová reputace nad prahem, vlastní souhlas.

### 9.2 Z čeho se reputace skládá

Každý dokončený balíček dá signál `q` v rozsahu 0–1:

```
Cesta A:  q = 0.35 · architekt + 0.25 · předávka + 0.20 · zákazník + 0.20 · objektivní data
Cesta B:  q = 0.35 · předávka a mistr + 0.35 · zákazník + 0.30 · objektivní data
```

- **Předávka od dalšího řemesla** je signál, který katalogy nemají: obkladač pozná špatně vyrovnanou stěnu líp než zákazník.
- **Objektivní data**: příchody v čase, úplnost deníku, reklamace, uvolnění po zámku.
- Hodnocení architekta je v jeho prostoru soukromé. Do síťové reputace vstupuje souhrnně a až od **tří nezávislých architektů**.
- Odložené hodnocení: po 6 měsících dotaz, jestli něco neprasklo nebo neteče.

### 9.3 Výpočet

```
R = (k · μ0 + Σ wᵢ · qᵢ) / (k + Σ wᵢ)

μ0 = průměr řemesla (start 0.8) · k = 3
wᵢ = váha hodnoty balíčku × stáří (poločas 12 měsíců) × nezávislost hodnotitele
```

Pro řazení se bere **náhodný vzorek z rozdělení kolem R**. Kdo má málo zakázek, má široké rozdělení a občas vyjde vysoko — dostane šanci. Tři silné ověřené zakázky rozdělení zúží kolem vysoké hodnoty a nováček předběhne dlouholetý průměr. Poločas zajistí, že stará průměrná práce náskok nedrží.

### 9.4 Program pro nováčka

- První tři zakázky nepocházejí od „vlastního" zákazníka: dává je architekt hledající kapacitu, nebo platforma.
- Začíná na méně rizikových balíčcích nebo v zavedené partě.
- Zákazník ví, že jde o nového řemeslníka, a souhlasí.
- Na vodu a elektro až po ověření kvalifikace.

### 9.5 Průhlednost

Řemeslník vidí, z čeho se jeho skóre skládá a co ho zlepší. Zákazník vidí, že hodnocení pochází jen z ověřených zakázek a jak se řadí. Hodnocení ani pořadí řemeslníků v návrhu týmu se koupit nedá (D13).

### 9.6 Platební profil plátce

Platby jsou hodnocení zákazníka, které nikdo nepíše: vzniká z faktů v knize závazků (kap. 14.1). Týká se každého, kdo platí — zákazníka i architekta, který platí řemeslníkům.

| Otázka | Ukazatel | Z čeho |
|---|---|---|
| **Platí?** | Podíl uhrazených ze splatných závazků; dluh k dnešku | Kniha závazků |
| **Platí včas?** | Obvyklý počet dní po splatnosti; počet eskalací za 12 měsíců | Splatnost proti dni platby |
| **Platí dobře?** | Podíl plateb v plné výši bez krácení; zálohy včas; spory uzavřené v jeho neprospěch | Kniha a spory |
| **Platí víc, než je obvyklé?** | Cena jeho zakázek proti obvyklému pásmu úkonu | Nabídky a data sítě |

Pravidla (stejný přístup jako skóre rizika v TerraReality, její ADR 0010):

- **Deterministické a vysvětlitelné.** Ukazatele s vahami v konfiguraci; u každého jsou čísla, z nichž vznikl. Verze modelu se ukládá s výsledkem.
- **Nikdy samo nerozhoduje.** Profil informuje řemeslníka. Systém kvůli němu zákazníka neodmítne ani mu nezhorší řazení.
- **Pásma místo čísel**: „platí včas / se zpožděním / s upomínkami". Váha podle úrovně ověření (kap. 14.1).
- **Práh**: profil se ukáže až od tří uzavřených závazků. Do té doby „nový plátce", což je neutrální.
- **Průhlednost**: plátce vidí svůj profil i každou položku za ním a může ji rozporovat.
- **Sporné závazky se nepočítají.**

Kde se ukazuje: v nabídce řemeslníkovi před přijetím (kap. 8.4), v burze a na veřejném profilu architekta.

Co to dělá s trhem:

- U jedné zakázky vzniká profil už během ní. Koupelna má šest až deset závazků, takže pozdější řemesla vidí, jak zákazník zaplatil těm prvním.
- Nejvíc z něj těží opakovaní plátci: architekti, investoři, správci [HYPOTÉZA]. Dobrý plátce obsadí zakázku rychleji. Je to přednost, která se nedá koupit (D13), jen zasloužit.
- Je to protějšek reputace řemeslníka: obě strany hodnotí fakta.
- Profil je přenosný mezi zakázkami, podobně jako Tenant Passport v TerraReality.

„Platí víc, než je obvyklé" [rozhodnuto]:

- U firem a architektů jako vlastnost profilu — chtějí, aby byla vidět.
- U spotřebitelů jen jako poloha ceny **konkrétní nabídky** proti obvyklému pásmu, ne jako štítek člověka. Jinak by „štědrým" zákazníkům všichni zdražovali.
- Systém umí poradit: „zvýšení ceny o X % obvykle zkrátí obsazení o Y dní".

Právo [PRÁVNÍK]: jde o profilování a o sdílení platební morálky mezi dodavateli. Vzájemné informování prodávajících o platební morálce spotřebitelů má vlastní zákonný režim s podmínkami [FAKT]. TerraReality má stejnou otevřenou otázku (profilování, informační povinnost, posouzení vlivu), takže stačí jedna konzultace pro oba projekty.

## 10. Mobilní flow zákazníka

| Krok | Cesta A | Cesta B |
|---|---|---|
| Zadání | Řeší s architektem; do appky je pozván | Přihláška: průvodce, hlas, fotky; kontakty a role |
| Nabídka | Verze od architekta: rozsah, cena, termín | Verze od systému; po prohlídce závazná |
| Doplňky | Kupuje architekt | Volitelně: urychlení, topování, priorita náhrad, kvalita, Dozor Plus (kap. 14.2) |
| **Tým** | Vidí, koho architekt nasadil | Schvaluje **skupinu** ke každému balíčku; karty s hodnocením, fotkami práce, odznaky; může vyřadit |
| Smlouva a platba | S architektem, mimo systém | Smlouvy s dodavateli ze šablony; platí se přímo QR kódem podle platebního kalendáře; platba se spáruje z banky nebo ji potvrdí příjemce |
| **Průběh** | Dnes: kdo je na místě a od kdy. Osnova: kde jsme. Deník po dnech. Večerní souhrn. | Totéž + stavy obsazení (oslovujeme / předběžně / potvrzeno / hledáme náhradu) |
| Souhlasy | Nové verze, brány | Nové verze, brány, **náhrady** (7.5), potvrzení plateb |
| Chat | S architektem | S mistrem a podporou, s překladem |
| Předání | Protokol, nedodělky | Protokol, nedodělky, doplatek přímo dodavatelům |
| Hodnocení | Každý řemeslník zvlášť; souhlas s fotkami v portfoliu | Totéž |
| Záruka | Export deníku do PDF | Totéž + hlášení vady, dotaz po 6 měsících |

Zákazník neschvaluje jednotlivé šichty. Správce, obyvatel a důvěrník vidí totéž; schvaluje správce, u větších změn i důvěrník.

## 11. Mobilní flow řemeslníka

### 11.1 Vstup

- **Pozvánkou od architekta**: odkaz v SMS, první šichta do dvou minut, IČO až později.
- **Vlastní registrací do poolu** (od Fáze 3): telefon → IČO a kontrola v rejstříku → řemesla a doklady ke kvalifikaci → ověření totožnosti → pojištění → základna a dojezd v minutách → ceník → členové party → dostupnost → portfolio.

### 11.2 Získávání práce

Šichty od svých architektů · nabídky z poolu · burza · celá vrstva pro partu · vlastní zákazník, kterého pozve do deníku.

### 11.3 Kalendář

Týden a měsíc, jeden pro všechny zadavatele. Bloky jako pruhy, mikro-šichty jako body, pauzy šedě, vlastní zaneprázdnění šrafovaně. Držené šichty čárkovaně, závazné plně. Večer předem připomínka zítřka.

### 11.4 Den s více šichtami

1. **Dnes**: šichty v pořadí, dojezdy, přístup (klíče, kód, parkování, domovní řád), stav materiálu.
2. **Vyrážím** → zákazník vidí čas příjezdu.
3. **Jsem na místě** → ověření polohy serverem.
4. **Fotky před** (jen fotoaparát v appce).
5. Práce; úkoly k odškrtnutí.
6. **Zápis**: % hotovo, hlasová poznámka, materiál, **Problém** (foto → nález nebo vícepráce).
7. **Fotky po** → **Odcházím**.
8. Appka nabídne další šichtu a navigaci.

Velká tlačítka, hlas, minimum psaní. Funguje bez signálu.

### 11.5 Dlouhodobá práce na jednom místě

Blok je série šichet na stejném místě. Každý den check-in, deník, check-out; večer **Zítra pokračuji** nebo **Zítra nemůžu** (→ přeplánování). Týdenní souhrn pro zákazníka. Platba po etapách nebo týdnech.

### 11.6 Držení a uvolnění

U každé držené šichty tlačítko **Uvolnit** a datum zámku. Při přijetí kryjící se nabídky srovnání obou. Po zámku jen **Navrhnout výměnu**.

### 11.7 Předávka mezi řemesly

Odcházející vyplní kontrolní seznam s fotkami. Přicházející potvrdí **Přebírám** nebo **Přebírám s výhradou** (foto). Výhrada jde mistrovi nebo architektovi a do reputace předchůdce.

### 11.8 Peníze a soukromí

Přehled zakázek a potvrzených plateb, podklady pro doklady, platební profil plátce před přijetím nabídky, vysvětlení skóre. Nastavení, kdo vidí, kdy má obsazeno, a jestli je v poolu.

## 12. Deník rekonstrukce a Dozor na dálku

- **Obsah**: jeden zápis za šichtu — časy ověřené serverem, fotky před a po, splněné úkoly, % hotovo, poznámka, materiál, problémy. Brány mají povinnou fotodokumentaci před zakrytím. Export do PDF pro záruku, pojišťovnu i prodej bytu.
- **Názvosloví** [PRÁVNÍK]: úřední stavební deník je u staveb s povolením nebo ohlášením povinný [FAKT] a „stavební dozor" je pojem stavebního práva. Navenek proto **Deník rekonstrukce** a **Dozor na dálku**; úřední deník v první verzi nenahrazujeme.
- **Ověření přítomnosti** (vzor z PMTrackeru: zachyť, potom ověř):
  - Klient pošle polohu jen při příchodu, odchodu a v řídkých kontrolách během šichty.
  - Server ověří okruh místa (výchozí 150 m), uloží **jen výsledek ano/ne a přesnost** a souřadnice zahodí.
  - Mimo šichtu se nesbírá nic. Trasa se neukládá. „Vyrážím" spouští jen odhad příjezdu.
  - Bez signálu jde událost do fronty s časem zachycení.
- Zákazník vidí „na místě od 7:42 do 15:10", ne tečku na mapě. Sedí to i na zákaz sběru dat mimo práci v návrhu zákona o platformové práci [FAKT].
- **Kontrola člověkem**: deník říká, kam jet; nenahrazuje kontrolu u rizikových bran.

## 13. Znalosti, materiály, dodavatelé

Jedna osa spojuje „jak se to dělá", „z čeho" a „kde to koupit":

```
Úkon → Postup → Kusovník → Produkty → Dodavatelé
```

- **Postupy**: krátké ověřené návody u balíčku, s odkazem na technické listy výrobců.
- **Kusovník**: materiál, spotřeba na jednotku, prořez. Množství = výměra × spotřeba × (1 + prořez).
- **Nákupní seznam** se dělí podle toho, kdo kupuje (zákazník, architekt, parta). Dodávka je uzel v toku.
- **Tři vrstvy cen**: orientační z dat sítě · smluvní ceny architekta nebo řemeslníka (soukromé; slevy a bonusy u dodavatelů už mají [FAKT], nástroj je respektuje) · skutečné z dokladů.
- **Katalog dodavatelů** podle kategorie; hodnotí je řemeslníci (dostupnost, doprava včas, reklamace).
- **Zpětná vazba**: deník zapisuje, co se použilo; reklamace se vážou na materiál → „osvědčilo se na N zakázkách".
- **Komunita**: dotazy z terénu s fotkou, poučení z reklamací, mentor pro nováčky, asistent nad těmito podklady.

Pravidla: doporučení vycházejí z dat o použití, ne z plateb. Sponzorované je označené. Zadavatel vidí, co platforma z jeho objednávek dostává.

Po krocích: **M1** (Fáze 2) kusovníky, nákupní seznam, dodávka jako uzel · **M2** (Fáze 6) postupy, katalog, hodnocení · **M3** (Fáze 8) objednávky, datové zdroje cen, provize.

## 14. Peníze

### 14.1 Platby za práci: mimo systém, ale na očích

Převzato z TerraReality (její ADR 0002 a 0009). Platforma peníze nepřijímá, nedrží, nepřeposílá a nebere z nich podíl. Dělá tři věci:

1. **Vytváří platební pokyny.** Každý závazek má QR Platbu: účet příjemce, částka, splatnost a variabilní symbol = kód závazku. Volitelně platební odkaz na vlastním obchodním účtu příjemce.
2. **Čte účet příjemce**, pokud si ho připojí — jen ke čtení a přes licencovaného poskytovatele.
3. **Páruje platby se závazky** a ukazuje dluh.

Jak to běží:

- **Závazky.** Platební kalendář z přijaté nabídky se rozpadne na závazky: kdo, komu, kolik, kdy. Splatnost se váže na splněnou bránu nebo předávku. Každý závazek jde do podvojné knihy; dluh je to, co je po splatnosti a neuhrazené.
- **Tři úrovně ověření platby:**

| Úroveň | Jak vznikne | Váha v profilu [HYPOTÉZA] |
|---|---|---|
| **Ověřeno bankou** | Shoda variabilního symbolu a přesné částky se spáruje sama. Symbol s jinou částkou, nebo jen částka a datum, je návrh, který příjemce potvrdí | 1,0 |
| **Potvrzeno příjemcem** | Příjemce klepne na „Přišlo" | 0,7 |
| **Tvrzení plátce** | Plátce označí „Zaplaceno", příjemce zatím nepotvrdil | 0 — nepočítá se pro ani proti |

- **Upomínky**: 3 dny před splatností, den po ní, eskalace po 7 dnech. Lhůty si zadavatel může upravit.
- **Sporné závazky.** Závazek pozastavený kvůli reklamaci nebo nesplněné bráně je „sporný" a do profilu plátce se nepočítá, dokud se spor neuzavře. Zadržet platbu za vadnou práci je legitimní.
- **Záznam událostí** je řetězený otisky a nejde měnit. Spolu s deníkem je to export pro případný spor.
- **Kdo komu platí**: Cesta A — zákazník architektovi a architekt řemeslníkům. Cesta B — zákazník přímo řemeslníkům.
- **Podklady**: smlouva o dílo ze šablony, předávací protokoly, podklady pro doklad. Doklady si vystavuje dodavatel sám.

Tvrdé pravidlo: kód, který by vytvořil zůstatek patřící platformě, je chyba.

Z plateb vzniká hodnocení plátce — kap. 9.6.

| Získáváme | Ztrácíme |
|---|---|
| Žádná platební regulace, žádné cizí peníze | Ochranu úschovou: zádržné a automatické uvolnění |
| Není důvod systém obcházet — nebereme podíl | Výnos z každé zakázky |
| Menší odpovědnost a skoro žádný provoz kolem peněz | Finanční garanci pro zákazníka |
| Platby jsou přesto vidět a hodnotí plátce | Jistotu u plateb, které příjemce nepotvrdí ani nespáruje banka |

### 14.2 Placené doplňky

Základ je pro všechny zdarma. Platí se za čtyři věci: **viditelnost, rychlost, přednost a nadstandard**.

Úzké hrdlo jsou řemeslníci, takže o jejich pozornost soutěží zakázky. Platí proto hlavně strana poptávky — zákazník a architekt — stejně jako na inzertním portálu platí ten, kdo chce být vidět.

| Doplněk | Kdo kupuje | Co dostane |
|---|---|---|
| **Topování zakázky** | zákazník, architekt | Zakázka nahoře a zvýrazněná v burze po N dní |
| **Urychlení** | zákazník, architekt | Plán do několika hodin; nabídky řemeslníkům jako urgentní: okamžitá notifikace, širší dojezd, kratší lhůta na odpověď |
| **Priorita náhrad** | zákazník, architekt | Při uvolnění jde jeho místo k obsazení první |
| **Kvalita: výběr** | zákazník | Do skupin jen řemeslníci nad zvoleným prahem reputace nebo s daným počtem ověřených zakázek |
| **Kvalita: druhý názor** | zákazník | Nezávislá kontrola brány nebo předání řemeslníkem z poolu; jemu se platí přímo, platformě za zprostředkování |
| **Dozor Plus** | zákazník | Víc bran, týdenní zpráva v PDF, delší uchování deníku, sdílení s dalšími lidmi |
| **Architekt Pro** | architekt | Víc kolegů v prostoru, zprávy pro zákazníka s vlastním logem, pokročilé přehledy, topovaný veřejný profil |
| **Řemeslník Pro** | řemeslník | Portfolio stránka s QR, statistiky, podklady pro doklady, dřívější přístup do burzy |
| **Rychlé ověření** | řemeslník | Přednostní vyřízení dokladů a úvodního hovoru; laťka zůstává stejná |
| **Sponzorovaný profil** | dodavatel materiálu | Místo v katalogu dodavatelů |

Nákup jako v TerraReality (její ADR 0011): doplňky jsou produkty z katalogu, na časové okno (7 nebo 30 dní) nebo na jednu zakázku. Platí se kartou na webu přes Stripe Checkout, který slouží jen pro služby platformy. Jediný zdroj pravdy o zaplacení je podepsaný webhook; ke každému nákupu vzniká daňový doklad. Nákup z mobilní appky: spike S1.

### 14.3 Zásady (D13)

1. **Reputace se koupit nedá.** Hodnocení a pořadí řemeslníků v návrhu týmu určuje jen kap. 9.
2. **Placené je označené** — pro zákazníka i pro řemeslníka v burze. Kdo si zaplatí místo ve výsledcích, musí být označen jako reklama [FAKT].
3. **Bezplatné minimum**: každá zakázka se dostane k vhodným řemeslníkům i bez nákupu. Zakázka, která dvakrát přišla o řemeslníka, má přednost i před zaplacenou (kap. 7.6).
4. **Strop**: urgentních a topovaných smí být v burze jen omezený podíl, jinak ztratí smysl.
5. **Řemeslníci neplatí za práci.** Řemeslník Pro prodává nástroje a pohodlí; dřívější přístup platí jen pro otevřenou burzu, ne pro nabídky ze schválených skupin. Zpoplatnění přístupu k práci je i právně citlivé [PRÁVNÍK].

Otevřená volba (STOP 10): topování řemeslníků přímo v nabídce zákazníkovi. Doporučuji ne. Pokud ano, pak jen jako zvlášť označený pruh „Sponzorováno" mimo řazení.

### 14.4 Ekonomika [HYPOTÉZA]

Orientační ceny: topování 190 Kč na týden · urychlení 190 / 490 / 990 Kč podle třídy · priorita náhrad 290 Kč · kvalita 390 Kč · Dozor Plus 290 Kč měsíčně · Architekt Pro 490 Kč měsíčně · sponzorovaný profil 2 000 Kč měsíčně.

| Měsíčně | Střední provoz | Velký provoz |
|---|---|---|
| Přímých zakázek | 200 | 1 000 |
| Z toho s nákupem (40 %) | 80 | 400 |
| Průměrný nákup 900 Kč | 72 tis. Kč | 360 tis. Kč |
| Architekt Pro (20 / 100) | 9,8 tis. Kč | 49 tis. Kč |
| Sponzorované profily (5 / 25) | 10 tis. Kč | 50 tis. Kč |
| **Celkem měsíčně** | **~92 tis. Kč** | **~459 tis. Kč** |

Pro měřítko: největší český portál zpracoval za rok 74 tisíc poptávek z celé republiky [FAKT, starší údaj]. Tisíc přímých zakázek měsíčně je tedy hodně ambiciózní cíl; dvě stovky v Praze jsou dobrý výsledek.

Závěr: je to ekonomika inzertního portálu. Na zakázku vydělá stovky korun místo tisíců, zato skoro bez provozu, bez odpovědnosti za peníze a bez důvodu platformu obcházet. Stojí a padá s objemem.

## 15. Jak se systém rozjede

| Krok | Co | Fáze |
|---|---|---|
| 1 | 3–5 architektů převede své zakázky a pozve své řemeslníky: 15 zakázek, 50–75 řemeslníků bez marketingu [HYPOTÉZA] | 0–1 |
| 2 | 20+ architektů, tok zakázky, bloky | 2 |
| 3 | Řemeslníci zapínají sdílení a vstup do poolu; architekti hledají kapacity; nováčci sbírají první reference | 3 |
| 4 | Placené doplňky a platební kalendář | 4 |
| 5 | Přímý tok: třída A → B → C | 5 |

Další zdroje řemeslníků: vedoucí part, stavebniny a studia, učiliště, řemeslníci bez českých referencí (automatický překlad), zkušení řemeslníci před koncem kariéry jako mistři a mentoři, zákazník, který přivede vlastního řemeslníka do Dozoru.

Zdroje poptávky pro přímý tok: příbuzní seniorů a majitelé na dálku, investoři a správci bytů, SVJ při výměně stoupaček (desítky koupelen v jednom domě), koupelnová studia, místní vyhledávání.

Zásada: nenabírat řemeslníky do zásoby. Bez práce odejdou.

## 16. Fakes a podvody

| # | Podvod | Obrana |
|---|---|---|
| 1 | **Práci dělá někdo jiný** než hodnocený řemeslník | Profil vázaný na člověka; deklarovaní členové party jsou povolení a viditelní; fotka člena u šichty; namátkové kontroly |
| 2 | **Nabral si toho moc** | Jeden kalendář napříč zadavateli; strop podle velikosti party; spolehlivost v reputaci |
| 3 | Falešné recenze | Hodnocení jen ze zakázky s přítomností a deníkem; váha podle nezávislosti; první tři zakázky nejsou od vlastního zákazníka |
| 4 | Sleva za pět hvězd, nátlak | Hodnocení až po potvrzení platby oběma stranami; kanál pro nahlášení |
| 5 | Dohody mimo nabídku („zbytek na ruku") | Platformu to o příjem nepřipraví, ale práce mimo nabídku nemá deník ani hodnocení; vícepráce jsou v appce snadné |
| 6 | Podvržená poloha, telefon nechaný na stavbě | Ověření na serveru; kontrola integrity zařízení; důkazem je postup v deníku |
| 7 | **Falešné fotky** | Jen fotoaparát v appce; otisk a porovnání; vazba na šichtu a čas |
| 8 | Nafouknuté vícepráce | Fotodůkaz, schválení předem, důvěrník, srovnání s obvyklými cenami |
| 9 | Levnější materiál než účtovaný | Doklady a fotky dodávky; standardní kusovníky |
| 10 | Zákazník neplatí, vymýšlí vady | Platební kalendář a potvrzení; deník a fotky jako důkaz; platební profil plátce viditelný dodavatelům |
| 11 | Falešná poptávka kvůli kontaktům nebo cenám | Kontakty až po schválení; placená prohlídka |
| 12 | Kradená identita, neexistující živnost | Rejstřík, ověření totožnosti (bankovní identita), úvodní hovor |
| 13 | **Blokování slotů**: přijmout hodně nabídek a pak je pouštět | Kryjící se nabídky držet nejde; sleduje se podíl uvolnění |
| 14 | **Vydírání uvolněním**: „zůstanu, když připlatíte" | Žádný přímý kontakt před zámkem; změna ceny jen jako nová verze nabídky |
| 15 | Mistr zakázky nadržuje známým při předávkách | Předávku potvrzuje přebírající řemeslo; namátková kontrola; reputace mistra |
| 16 | Architekt podhodnotí „svého" řemeslníka nebo nadhodnotí známé | Síťová reputace až od tří architektů; objektivní data |
| 17 | Architekt síť jen využívá a vlastní lidi nesdílí | Reciprocita (STOP 5) |
| 18 | Fiktivní zakázky na nafouknutí reputace | Počítá se jen zakázka se zákazníkem v appce, přítomností a potvrzenou platbou |
| 19 | Zvýhodňování ze strany podpory | Auditní záznam každého ručního zásahu s důvodem |
| 20 | Krádež nebo škoda v bytě | Fotky stavu před začátkem, evidence klíčů, pojištění |
| 21 | Spor „zaplatil / nezaplatil", falešné potvrzení platby | QR Platba se symbolem závazku, párování z banky, tři úrovně ověření (kap. 14.1) |
| 22 | Urychlení si koupí všichni a ztratí smysl | Strop na podíl urgentních a topovaných (kap. 14.3) |
| 23 | Kupování viditelnosti místo kvality | Reputace a pořadí řemeslníků nejsou na prodej; placené je označené |
| 24 | Příjemce platbu schválně nepotvrdí, aby plátci zhoršil profil | Nepotvrzená platba se nepočítá proti plátci; ověření bankou má přednost; plátce může položku rozporovat |
| 25 | Nafouknutý profil plátce přes spřátelené příjemce | Váha podle ověření bankou a nezávislosti příjemců; práh tří závazků |
| 26 | Štítek „platí víc" jako záminka ke zdražování | U spotřebitelů jen poloha ceny nabídky, ne štítek člověka (kap. 9.6) |

Biometrické ověřování proti databázi více lidí návrh zákona o platformové práci zakazuje [FAKT]. Totožnost řešíme fotkou v profilu a lidským potvrzením.

## 17. Rizika

| Riziko | Zmírnění |
|---|---|
| **Dobří řemeslníci platformu nepotřebují** | Hodnota mimo „víc práce"; vstup přes architekty; nováčci |
| **Architekti odmítnou sdílet nebo odejdou kvůli přímému toku** | D6, D12, kap. 7.9 |
| **V přímém toku nikdo nerozhoduje na místě** | Mistr zakázky; třídy složitosti; podpora |
| **Přeskládání rozbije zákazníkovi plán** | Zámek, skupiny, tlumení kaskád (7.3–7.6) |
| **Zákon o platformové práci** | D4; právní posudek před Fází 3 a 5 |
| **Zákazník v Cestě B nemá finanční ochranu** (žádná úschova ani garance) | Platební kalendář vázaný na brány, deník, důvěrník, doporučený strop záloh |
| **Šedá ekonomika**: platby mimo systém nevidíme | Platforma dává podklady pro doklady a nic neobchází; ohlašovací povinnost ověřit (kap. 19) |
| Kaskáda skluzů | Rezervy, brány, plánování po vlnách |
| Deník jako funkce už na trhu je | Odlišení sítí a tokem (2.3); spike S12 |
| Řemeslník si appku nenainstaluje | Pozvánka odkazem; lehký režim (STOP 6) |
| **Model doplňků vydělá až s objemem** | Třída A jako častá služba, B2B, materiál a dodavatelé |
| Placená přednost podkope důvěru | D13 a zásady v kap. 14.3 |
| **Platební profil spotřebitele je profilování** | Pásma místo čísel, práh, průhlednost, nikdy nerozhoduje; právní posudek společně s TerraReality |
| Příjemci nepřipojí účet ke čtení | Ruční potvrzení jako záloha; spike S15 |
| Jeden vývojář a velký rozsah | Fáze 1 malá a samostatně užitečná; další až po ověření |
| Nízká frekvence u jednoho zákazníka | Třída A jako opakovaná služba; B2B |
| Kolize názvu MegaJob s cizí značkou | Ověřit rejstřík ochranných známek a doménu před zveřejněním |

## 18. Příležitosti a expanze

- **Líp využitý vzácný zdroj**: méně ježdění a nacenění zadarmo = víc placených hodin bez nových lidí.
- **Data, která nikdo nemá**: skutečná trvání, ceny, kvalita podle předávek.
- **Deník jako servisní knížka bytu.**
- **Mimo velká města**: trh je dojezdová oblast (Praha + Středočeský kraj, 60–80 km). Dojezd se počítá v minutách a promítá do ceny. Na venkově převažují bloky. **Výjezdní dny** skládají zakázky v jednom městě na stejné dny. Chalupy: majitel daleko → Dozor je hlavní argument.
- **Další kroky**: Brno, Plzeň, Ostrava → Slovensko.
- **Další obory**: kuchyně → celý byt → drobné opravy → údržba pro správce → SVJ → provozovny → fasády, střechy, zahrady (počasí jako nový prvek plánování).

## 19. Právní přehled [PRÁVNÍK]

| Téma | Cesta A | Cesta B |
|---|---|---|
| **Zákon o platformové práci** | Práci organizuje architekt, platforma dodává nástroj → nižší riziko | Systém sám skládá plán a oslovuje → plné riziko; rozhodují D4 a D5 |
| Smlouva se zákazníkem, odpovědnost | Architekt | Dodavatelé přímo; platforma jako zprostředkovatel |
| Platby za práci | Mimo systém | Mimo systém; platební regulace se netýká |
| DAC7 | Ověřit | Ověřit: systém peníze nevidí, ale zná dohodnuté ceny |
| GDPR | Platforma je zpracovatel, architekt správce | Platforma je správce |

K zákonu o platformové práci (transpozice směrnice EU 2024/2831) — poslední dohledaný stav: vládní návrh ve Sněmovně, plánovaná účinnost 1. 1. 2027; aktuální stav ověřit [FAKT]:

- Týká se platforem, které organizují práci lidí za odměnu a používají automatizované sledování nebo rozhodování [FAKT].
- Vyvratitelná domněnka pracovního vztahu: platforma musí prokázat, že aspoň jeden znak závislé práce chybí [FAKT].
- Zákazy: zpracování emočního stavu, sběr dat mimo práci, citlivé kategorie, biometrické ověřování proti databázi více osob [FAKT].
- Povinnosti: posouzení vlivu na ochranu údajů, průhlednost automatizovaných systémů, lidský dohled, zásah do účtu smí rozhodnout jen člověk, právo na vysvětlení a přezkum, evidence platforem [FAKT].
- Volné přeskládání (řemeslník si vybírá lepší nabídku) samostatnost spíš dokládá. Rozhodující je, aby systém nikdy nepřiděloval a neřídil způsob práce. Pomáhá i to, že cenu určuje řemeslník a platí se mu přímo.

Další body:

1. **DAC7**: provozovatel platformy hlásí ročně finanční správě údaje o dodavatelích a jejich příjmech; pokuta až 1,5 mil. Kč [FAKT]. Vyňatý je jen software, který práci pouze inzeruje, zpracovává platby nebo přesměrovává [FAKT]. Náš systém plánuje a páruje, takže na výjimku nespoléhat.
2. **Platební služby**: netýká se, peníze za práci systémem netečou (D8).
3. **Živnosti a kvalifikace**: řemeslné živnosti; elektro a plyn mají zvláštní způsobilost a revize.
4. **Stavební právo a dům**: kdy úprava vyžaduje povolení; souhlas SVJ; domovní řád, odstávky vody, výtah, suť, parkování.
5. **Spotřebitel**: smlouva o dílo, vady a záruka, odstoupení u smlouvy na dálku. U recenzí uvést, zda a jak se ověřují; u řazení hlavní parametry.
6. **GDPR**: poloha, fotky domácností, hlas; lhůty uchování; souhlas s fotkami v portfoliu.
7. **DPH a účetnictví**: sazba na stavební práce pro bydlení, hranice obratu; doklady jménem dodavatele vyžadují dohodu.
8. **Pojištění**: odpovědnost platformy; minimální limit u dodavatelů.
9. **Nelegální práce a bezpečnost práce**: odpovědnost dodavatele za členy party.
10. **Placený obsah**: topování a sponzorované profily musí být zřetelně označené [FAKT] a hlavní parametry řazení zveřejněné. Zpoplatnění přístupu k práci pro řemeslníky je citlivé, kdyby byli posouzeni jako pracovníci platformy.
11. **Název MegaJob**: před zveřejněním ověřit ochrannou známku a doménu (D10). Chráněné označení „autorizovaný architekt" [FAKT].
12. **Platební profil plátce**: profilování podle GDPR — informační povinnost, posouzení vlivu, žádné automatické rozhodování. Vzájemné informování prodávajících o platební morálce spotřebitelů má vlastní zákonný režim s podmínkami [FAKT]; ověřit, jestli a jak se na nás vztahuje.
13. **Čtení účtu příjemce** jen přes licencovaného poskytovatele a jen ke čtení; platforma sama platby neiniciuje.

---

# ČÁST B — SPECIFIKACE PRO OPUS

## 20. Architektura

| Vrstva | Volba | Poznámka |
|---|---|---|
| Backend | **Go**, modulární monolit: `chi`, `pgx v5`, `sqlc`, `goose`, `oapi-codegen` | Binárky `api`, `worker`, `migrate` z jednoho modulu |
| Práce na pozadí | **River** (fronta v PostgreSQL); **Temporal** až pro dlouhé procesy od Fáze 4 | Zámek šichty a připomínky běží v River |
| Databáze | **PostgreSQL 17 + PostGIS**, row-level security podle pracovního prostoru | Ověření okruhu `ST_DWithin`; ID jsou UUID v7; peníze v haléřích + měna |
| Mobil | **Flutter**, jedna appka, role zákazník / řemeslník / architekt | Riverpod, `go_router`, Drift (lokální fronta) |
| Konzole | **SvelteKit**, nejdřív mobilní rozložení | Živá nástěnka přes Centrifugo |
| Web | **Astro** | Úvodní stránka, později veřejné profily |
| AI | **Python** workery jen pro LLM a přepis řeči | Lokální stack na Sparku, s cloudovou zálohou |
| Úložiště médií | Kompatibilní se S3 | Vývoj: SeaweedFS na JODA. Produkce: Hetzner Object Storage |
| Nákup doplňků (Fáze 4) | Stripe Checkout na webu, jen pro služby platformy | Převzít z TerraReality. Nákup z appky: spike S1. Platby za práci systémem netečou |
| Platby za práci (Fáze 4) | QR Platba, čtení účtu příjemce přes licencovaného poskytovatele, párování | Převzít z TerraReality; platforma nic nedrží |
| Dojezdy (Fáze 2+) | OSRM nad OpenStreetMap, adresy z RÚIAN | Spike S3 |
| Notifikace | FCM / APNs, SMS záloha | |
| Úlohy v repu | **Makefile** se stejnými cíli jako TerraReality (`gen`, `test`, `lint`, `e2e`) | Aby šla převzít kostra a CI |
| Kontrakt | `packages/contracts/openapi.yaml` → generovaný Go server, Dart a TS klient | Zdroj pravdy |

Zásady:

- **Produkční jádro neběží na domácím hardwaru.** Spark dělá jen asynchronní obohacení a jeho výpadek nic neblokuje.
- **Offline-first** u řemeslníka: každá akce jde do lokální fronty s idempotenčním klíčem a časem zachycení.
- **Auditní záznam** jen na přidávání.
- **Izolace pracovních prostorů** na každém dotazu, vynucená row-level security.
- **Lokalizace** od začátku: cs, uk, en.

```
megajob/
  CLAUDE.md
  Makefile
  packages/contracts/openapi.yaml
  services/
    api/                  # Go: cmd/{api,worker,migrate}
      internal/{auth,identity,workspaces,invites,providers,sites,projects,nodes,
                shifts,presence,diary,media,notify,audit,flags,realtime,export}
      migrations/
      queries/
    ai/                   # Python workery (od Fáze 2)
  apps/
    mobile/               # Flutter
    web/                  # SvelteKit konzole
    site/                 # Astro
  docs/{plans,ADR}
```

### 20.1 Co převzít z TerraReality

Stejný vlastník, stejný stack. Konvence TerraReality (její ADR 0001 a 0004 a `CLAUDE.md`) platí i tady; kde se tento plán v technické věci liší, má přednost TerraReality.

| Z TerraReality | K čemu tady | Fáze |
|---|---|---|
| Kostra repa, `Makefile`, CI, generování serveru a klientů z `openapi.yaml` | Start projektu | 1 |
| Identita, relace, row-level security podle organizace (ADR 0004) | Pracovní prostor = organizace; přihlášení telefonem doplnit | 1 |
| `audit`, `flags`, `notify`, `storage`, `realtime`, `ruian` | Audit, přepínače funkcí, notifikace, média, živá nástěnka, adresy | 1 |
| Úlohy v River | Zámek šichty (`held → firm`), připomínky | 1 |
| Šablony Typst a jejich vykreslení | Export deníku do PDF; později smlouva o dílo a protokoly | 1, 4 |
| `leasing/spayd.go` | QR Platba se symbolem závazku | 4 |
| `leasing/bank.go` (rozhraní `BankProvider`, adaptér, mock) | Čtení účtu příjemce | 4 |
| Párování a kniha v `leasing/payments.go`, řetězený záznam událostí | Párování plateb, dluh, export pro spory | 4 |
| Workflow upomínek | Upomínky závazků | 4 |
| `billing` (Stripe Checkout, mock, podepsaný webhook, idempotence, daňové doklady) | Prodej doplňků | 4 |
| Propagace jako časová okna, štítek „Topováno" v každém řazení | Topování zakázek v burze | 4 |
| `portfolio/risk.go` (deterministický model s faktory a vahami) | Platební profil plátce; vzor i pro reputaci | 3, 4 |

### 20.2 Společná knihovna [rozhodnuto]

Sdílený kód se nekopíruje. Vytáhne se z TerraReality do samostatného Go modulu, který používají oba projekty. Pracovní název repa: `lioilsources/ol1n_platform_kit` (STOP 13).

| Řez | Balíčky | Z čeho v TerraReality | Kdy |
|---|---|---|---|
| **K1 — platforma** | `tenancy` (relace, row-level security, transakce za uživatele), `audit`, `flags`, `notify`, `storage`, `realtime`, `ruian`, `typstdoc` | `platform/db`, `identity`, `auth` a stejnojmenné balíčky | Před Fází 1 |
| **K2 — platby** | `spayd`, `bank`, `ledger` (závazky, kniha, párování), `eventlog` | `leasing/spayd.go`, `bank.go`, `payments.go`, záznam událostí | Před Fází 4 |
| **K3 — obchod a skóre** | `billing` (Stripe, doklady, DPH), `promo`, `scoring` | `billing`, propagace, `portfolio/risk.go` | Před Fází 4 |

Pravidla:

- **Knihovna nezná nájem ani zakázku.** Doménové typy zůstávají v aplikacích; knihovna pracuje s obecnými pojmy: závazek, plátce, příjemce, organizace.
- **Balíček s tabulkami nese vlastní migrace a dotazy.** Názvy tabulek zůstávají stejné jako dnes v TerraReality, aby se její data nemusela stěhovat.
- **TerraReality se nesmí rozbít.** Každý řez je PR do TerraReality, který nahradí její balíčky knihovnou. Hotovo je, až jí projde `make test`, `make lint`, `make gen-check` a `make e2e`.
- **Verze.** Knihovna má značky verzí a obě aplikace si verzi připínají; pro místní vývoj `go.work`.
- **Po malých řezech.** Fázi 1 blokuje jen K1. K2 a K3 přijdou až před Fází 4.

Cena tohoto rozhodnutí: před první řádkou MegaJob proběhne refaktor fungujícího systému. Zmírňuje to pořadí řezů a testy TerraReality.

## 21. Datový model

### 21.1 Fáze 1 (závazné)

```sql
users(id uuid pk, phone text unique, name text, locale text, created_at)
user_roles(user_id fk, role text check in ('admin'))          -- jen globální role

workspaces(id uuid pk, name, kind text check in ('architect','firm','platform'),
           owner_user_id fk, shift_freeze_hours int default 48, created_at)
workspace_members(workspace_id fk, user_id fk,
                  role text check in ('owner','coordinator','viewer'))
workspace_providers(workspace_id fk, provider_id fk,
                    status text check in ('invited','active','archived'),
                    private_note text, private_rating int, agreed_rates jsonb, added_at)
invites(id uuid pk, workspace_id fk, kind text check in ('provider','member','customer'),
        phone text, project_id fk null, contact_role text null,
        token text unique, accepted_at)

providers(id uuid pk, legal_name, ico text null, kind text check in ('osvc','firma'),
          verified_at, created_at)
provider_members(id uuid pk, provider_id fk, user_id fk, display_name,
                 photo_media_id, is_lead bool,
                 busy_visible_to_my_coordinators bool default true,
                 share_availability_network bool default false)

trade_tags(slug text pk, label_cs text, synonyms text[],
           merged_into text null, created_by_workspace_id fk null)

sites(id uuid pk, workspace_id fk, address_text, ruian_id,
      geog geography(Point,4326), geofence_radius_m int default 150,
      access_note, building_note)
projects(id uuid pk, workspace_id fk, site_id fk, title,
         origin text check in ('workspace','direct') default 'workspace',
         complexity text check in ('A','B','C') null,
         status text, starts_on date, ends_on date)
project_contacts(project_id fk, user_id fk,
                 role text check in ('manager','resident','trusted'), notify jsonb)

project_nodes(id uuid pk, project_id fk, parent_id fk null,
              kind text check in ('layer','package','inspection','delivery',
                                  'service','approval','gate','wait'),
              title text, trade_tags text[], position int,
              status text check in ('planned','ready','in_progress','done','cancelled'),
              planned_start date, planned_end date,
              delegated_provider_id fk null, data jsonb)
node_dependencies(node_id fk, depends_on_node_id fk)

shifts(id uuid pk, workspace_id fk, project_id fk, node_id fk null,
       provider_id fk, member_id fk,
       planned_date date, window_start time, window_end time,
       kind text check in ('micro','half','day','block_day'),
       task_summary text, tasks jsonb,
       status text check in ('offered','held','firm','en_route','checked_in',
                             'checked_out','declined','released','no_show','cancelled'),
       firm_at timestamptz null, release_reason text null)

presence_events(id uuid pk, shift_id fk, member_id fk,
       kind text check in ('en_route','check_in','check_out','ping'),
       captured_at timestamptz, received_at timestamptz,
       within_geofence bool, accuracy_m int,
       distance_bucket text check in ('in','near','far'),
       mock_location bool, attestation_ok bool, late_sync bool,
       idempotency_key text unique)
       -- ŽÁDNÉ sloupce lat/lon. Souřadnice se po ověření zahazují.

diary_entries(id uuid pk, shift_id fk, member_id fk, percent_done int,
       tasks_done jsonb, note_text, note_audio_media_id, transcript_status,
       materials jsonb, issues jsonb, captured_at, created_at)

media(id uuid pk, workspace_id fk, project_id fk, shift_id fk, owner_user_id fk,
       kind text check in ('before','after','progress','covered','issue',
                           'handover','profile','audio'),
       sha256 text, phash text, bytes int, captured_at,
       capture_source text check in ('in_app_camera','in_app_mic'),
       storage_key, status text check in ('pending','committed','rejected'),
       consent_portfolio bool default false)

notifications(id uuid pk, user_id fk, type, payload jsonb, sent_at, read_at)
audit_events(id bigserial pk, workspace_id fk null, actor_user_id, entity, entity_id,
             action, reason text, data jsonb, at timestamptz)      -- jen INSERT
```

Co je ve Fázi 1 jen připravené:

- `project_nodes` je **osnova**: řazený strom s názvem, druhem, štítky, daty a stavem. Chování druhů přijde ve Fázi 2.
- `workspaces.kind = 'platform'`, `projects.origin = 'direct'` a `complexity` jsou pro přímý tok (Fáze 5). Ve Fázi 1 se nepoužívají.
- Stavy `offered / held / firm / released` fungují už teď, ale náhradu po uvolnění hledá architekt ručně.

### 21.2 Pozdější fáze (orientačně)

`blocks`, `task_types`, `offer_versions`, `findings` · `availability_blocks`, `service_areas`, `price_items`, `certifications`, `pool_memberships` · `package_groups` (schválené skupiny), `offers`, `release_events` · `handover_checks` · `contract_templates`, `payment_obligations`, `ledger_entries`, `payment_events`, `bank_connections`, `bank_transactions`, `payer_profiles`, `payer_profile_history` · `promo_products`, `orders`, `promotions`, `invoices`, `invoice_counters`, `stripe_events` · `reviews`, `peer_reviews`, `reputation_snapshots` · `procedures`, `bom_templates`, `material_classes`, `products`, `suppliers`, `supplier_offers`, `shopping_lists` · `disputes`.

## 22. Fáze

### 22.1 Přehled

| Fáze | Obsah | Výsledek |
|---|---|---|
| **0** | Rozhovory, první tři architekti, právní konzultace | Rozhodnutí STOP 1–6 |
| **1** | **Nástroj pro architekty**: prostory, pozvánky, osnova, šichty se třemi stupni závazku, deník, dozor | Použitelné na reálné zakázce |
| 2 | **Tok**: chování uzlů, bloky, verze nabídky, nálezy, vazby a přeplánování, asistent rozpadu, návrh týmu architektovi, předávky, nákupní seznam (M1), chat s překladem | Architekt řídí celou zakázku v systému |
| 3 | **Síť a pool**: sdílená dostupnost, burza, síťová reputace, registrace do poolu, program pro nováčky | Řemeslník dostává práci od víc zadavatelů |
| 4 | **Platby na očích a doplňky**: závazky a platební kalendář, QR Platba, potvrzení, párování z banky, upomínky, platební profil plátce, šablona smlouvy; katalog doplňků, Stripe Checkout, daňové doklady, topování a urychlení v burze | Je vidět, kdo platí a jak; první příjmy; peníze přes systém nejdou |
| 5 | **Přímý tok**: přihláška, plán se skupinami, odložené přijetí, zámek, náhrady, mistr zakázky, podpora, doplňky pro zákazníka; třídy A → B → C | Zákazník bez architekta |
| 6 | Znalosti a materiály (M2) | |
| 7 | Optimalizace dne a vytížení | |
| 8 | Objednávky a provize (M3), další regiony a obory | |

### 22.2 Fáze 1 — detailní zadání pro Opus

**Cíl:** architekt si založí pracovní prostor, pozve své řemeslníky a zákazníka, sestaví osnovu zakázky a šichty. Řemeslník šichty přijímá, dělá check-in, fotky a zápis i bez signálu. Zákazník vidí přítomnost, deník a osnovu. Žádný matching, žádné platby, žádný přímý tok.

#### Přírůstky (každý samostatně testovatelný)

| # | Přírůstek | Hotovo, když |
|---|---|---|
| 1.0 | Společná knihovna, řez K1 (kap. 20.2), a PR do TerraReality | TerraReality projde `make test`, `lint`, `gen-check` a `e2e` nad knihovnou |
| 1.1 | Kostra repa nad společnou knihovnou: Makefile, CI, `openapi.yaml`, generování serveru a klientů | `make gen test lint` projde |
| 1.2 | Přihlášení telefonem a kódem | Uživatel se přihlásí a vidí své role |
| 1.3 | Pracovní prostory a pozvánky | B1, B5 |
| 1.4 | Konzole: síť řemeslníků, místa, zakázky, kontakty zákazníka, **osnova**, šichty | B3, B4, B6, C4 |
| 1.5 | Appka řemeslníka: Dnes napříč prostory, detail, kalendář, **přijetí / odmítnutí / uvolnění** | B2, C1–C3 |
| 1.6 | Přítomnost: zachyť → ověř, lokální fronta | A1–A4 |
| 1.7 | Média: fotoaparát v appce, nahrávání, otisky | A5–A6 |
| 1.8 | Zápis do deníku, hlasová poznámka | A7 |
| 1.9 | Appka zákazníka: stav dnes, deník, osnova, notifikace | A8–A9 |
| 1.10 | Nástěnka, upozornění, architekt v appce | A10 |
| 1.11 | Export PDF, export dat prostoru, audit | A11–A12, B7 |

#### API (v1, JSON, všechny zápisy s hlavičkou `Idempotency-Key`)

```
POST /v1/auth/otp/request               POST /v1/auth/otp/verify
GET  /v1/me

# pracovní prostor (role owner, coordinator)
POST /v1/workspaces                     GET /v1/workspaces
POST /v1/w/{ws}/invites                 POST /v1/invites/{token}/accept
GET/POST/PATCH /v1/w/{ws}/providers
GET/POST/PATCH /v1/w/{ws}/sites
GET/POST/PATCH /v1/w/{ws}/projects
GET/POST/DELETE /v1/w/{ws}/projects/{id}/contacts
GET/POST/PATCH/DELETE /v1/w/{ws}/projects/{id}/nodes
POST /v1/w/{ws}/projects/{id}/nodes/{nid}/move
GET/POST/PATCH /v1/w/{ws}/projects/{id}/shifts
GET  /v1/w/{ws}/board/today             POST /v1/realtime/token       (Centrifugo)
GET  /v1/w/{ws}/alerts                  GET /v1/w/{ws}/export
GET/POST /v1/trade-tags

# řemeslník
GET  /v1/shifts?from=&to=               # napříč prostory
POST /v1/shifts/{id}/accept             POST /v1/shifts/{id}/decline
POST /v1/shifts/{id}/release            # {reason}
POST /v1/shifts/{id}/presence           # {kind, lat, lon, accuracy_m, captured_at, attestation}
POST /v1/shifts/{id}/diary
POST /v1/media/presign                  POST /v1/media/{id}/commit
GET/PATCH /v1/me/privacy

# zákazník
GET  /v1/projects/{id}/today            GET /v1/projects/{id}/feed?day=
GET  /v1/projects/{id}/outline          GET /v1/projects/{id}/export.pdf
POST /v1/devices
```

#### Závazek šichty (Fáze 1)

```
architekt vytvoří šichtu          → offered
řemeslník Beru                    → held
řemeslník Nemůžu                  → declined   (bez dopadu na cokoli)
čas window_start − shift_freeze_hours → held se změní na firm, zapíše se firm_at
řemeslník Uvolnit z held          → released, upozornění architektovi
řemeslník Uvolnit z firm          → released, povinný důvod, upozornění, audit
```

Zákazník vidí u šichty „oslovujeme", „předběžně", „potvrzeno" nebo „hledáme náhradu".

#### Ověření přítomnosti (server)

```
vstup: shift_id, kind, lat, lon, accuracy_m, captured_at, attestation
1. ověř, že volající je člen přiřazený k šichtě, šichta je přijatá
   (held, firm nebo už rozběhnutá) a je na dnešek (± 1 den kvůli frontě)
2. d = vzdálenost(bod, sites.geog)
3. within = d ≤ geofence_radius_m + min(accuracy_m, 100)
4. bucket = in (within) | near (≤ 500 m) | far
5. late_sync = received_at − captured_at > 10 min
6. ulož presence_event BEZ lat/lon; aktualizuj shifts.status
7. within = false při check_in → upozornění architektovi,
   zákazník vidí „příchod neověřen"
8. souřadnice se nezapisují ani do logů
```

#### Obrazovky

- **Řemeslník:** R01 Přihlášení · R02 Dnes (šichty všech zadavatelů) · R03 Detail šichty (Beru / Nemůžu / Uvolnit, datum zámku, „Vyrážím", „Jsem na místě") · R04 Stav ověření · R05 Fotky před · R06 Zápis · R07 Fotky po a „Odcházím" · R08 Kalendář · R09 Fronta odeslání · R10 Soukromí
- **Zákazník:** C01 Přihlášení · C02 Moje rekonstrukce (kdo je na místě) · C03 Deník po dnech · C04 Detail dne · C05 Notifikace · C06 Osnova se stavy obsazení
- **Architekt v appce:** A01 Dnes napříč zakázkami · A02 Upozornění
- **Konzole:** K01 Dnes · K02 Zakázky · K03 Detail zakázky · K04 Síť řemeslníků · K05 Upozornění · K06 Osnova (strom, vložit, přesunout, předat partě) · K07 Pozvánky a kontakty zákazníka

Návrhy vybraných obrazovek jsou v `MEGAJOB_WEB_PLAN.md`, kap. 6. Slouží jako vodítko pro rozložení, ne jako závazný design.

#### Akceptační kritéria

Přítomnost a deník:

- **A1** Check-in v okruhu → `within_geofence = true`, zákazník dostane notifikaci do 60 s.
- **A2** Check-in 2 km od místa → `false`, „příchod neověřen", upozornění v konzoli.
- **A3** Bez signálu: check-in, 6 fotek, zápis, check-out. Po připojení se vše odešle ve správném pořadí, bez duplicit, s `late_sync = true`.
- **A4** V databázi ani v logu nejsou souřadnice (test nad schématem + integrační test logů).
- **A5** Fotku z galerie nahrát nejde. Každé médium má `sha256`, `phash`, `captured_at`, vazbu na šichtu.
- **A6** Druhé nahrání stejné fotky k jiné zakázce označí shodu v konzoli.
- **A7** Bez dvou fotek „před", dvou „po" a vyplněného % nejde šichtu uzavřít. Hlasová poznámka je hned jako zvuk, přepis později; výpadek AI workeru nic neblokuje.
- **A8** Zákazník vidí jen své zakázky a jen časy, ne polohu. API žádnou polohu nevrací.
- **A9** Po check-outu dostane zákazník souhrn dne.
- **A10** Šichta bez check-inu 20 min po začátku okna → upozornění. Nástěnka se aktualizuje bez obnovení stránky.
- **A11** Export PDF obsahuje všechny dny, časy, fotky, zápisy.
- **A12** Každá změna šichty a každý ruční zásah má auditní záznam s autorem a důvodem.

Prostory a osnova:

- **B1** Architekt A nevidí zakázky, zákazníky ani soukromé poznámky architekta B. Test izolace pro každý koncový bod.
- **B2** Řemeslník pozvaný dvěma architekty má jeden účet a v „Dnes" vidí šichty obou. Architekt vidí u cizí šichty jen „obsazeno", a jen pokud to řemeslník nevypnul.
- **B3** Architekt vloží novou vrstvu mezi dvě existující i v rozjeté zakázce; pořadí a vazby šichet zůstanou správně; změna je v auditu.
- **B4** Architekt přidá řemeslo, které v číselníku není, a hned ho použije.
- **B5** Od kliknutí na pozvánku v SMS vidí řemeslník první šichtu do dvou minut, bez zadávání IČO.
- **B6** Vedoucí party může přidávat a měnit uzly jen pod uzlem, který mu architekt předal.
- **B7** Export všech dat prostoru jedním úkonem.

Závazky a kontakty:

- **C1** Nová šichta je `offered`. Odmítnutí nezanechá u řemeslníka nic kromě auditního záznamu.
- **C2** Přijatá šichta je `held` a v nastaveném čase před začátkem se sama změní na `firm`. Zákazník vidí rozdíl „předběžně / potvrzeno".
- **C3** Řemeslník uvolní `held` šichtu jedním klepnutím; architekt dostane upozornění; šichta jde znovu obsadit; zákazník vidí „hledáme náhradu".
- **C4** Zakázka má víc kontaktů zákazníka s rolemi; každý vidí deník a osnovu; notifikace chodí podle role.

#### Mimo rozsah Fáze 1

Chování druhů uzlů, verze nabídky, nálezy, automatické přeplánování, návrh týmu, automatická náhrada, pool, burza, hodnocení, placené doplňky, platební kalendář, smlouvy, přímý tok, chat, překlad, materiály, optimalizace tras.

### 22.3 Další fáze — kdy je hotovo

- **Fáze 2**: architekt odřídí celou zakázku v systému; skluz jednoho uzlu správně posune ostatní; nález z prohlídky vytvoří novou verzi nabídky.
- **Fáze 3**: aspoň pětina šichet je obsazená řemeslníkem z cizí sítě [HYPOTÉZA]; nováček získá tři ověřené zakázky do měsíce.
- **Fáze 4**: platba QR kódem se sama spáruje se závazkem; řemeslník vidí před přijetím nabídky profil plátce; architekt koupí topování a jeho poptávka po kapacitě se obsadí měřitelně rychleji.
- **Fáze 5**: zakázka třídy B proběhne bez architekta; uvolnění před zámkem se obsadí ze schválené skupiny bez zásahu člověka; zákazník rozumí každé změně.

## 23. Spiky

| # | Otázka | Před fází |
|---|---|---|
| S1 | Nákup doplňků z mobilní appky: smí appka odkázat na webový nákup, nebo musí přes obchody s aplikacemi? | 4 |
| S2 | Kontrola integrity zařízení a detekce falešné polohy — co je spolehlivé? | 1.6 |
| S3 | OSRM pro ČR: přesnost dojezdů v Praze ve špičce | 2 |
| S4 | Přepis hlasu na stavbě (hluk, čeština, ukrajinština) | 1.8 |
| S5 | Návrh rozsahu z fotek a videa: přesnost výměr proti prohlídce | 2 |
| S6 | Solver z Go, nebo jako samostatná služba? | 7 |
| S7 | Synchronizace offline fronty: vlastní řešení, nebo knihovna | 1.6 |
| S8 | Veřejné rejstříky: co jde ověřit automaticky | 3 |
| S9 | Lehký režim přes odkaz bez instalace: jde vynutit focení fotoaparátem a ověřit polohu? | 1.5 |
| S10 | Kteří dodavatelé mají datové zdroje cen a provizní programy? | 6 |
| S11 | Vytěžení dokladů z fotky lokálním modelem | 6 |
| S12 | Co umí zavedené deníkové aplikace pro koordinátora se sítí cizích řemeslníků a proč je architekti nepoužívají? | 0 |
| S13 | Simulace přeskládání: jak nastavit zámky a tlumení, aby se plán při uvolněních nerozkmital? | 5 |
| S14 | Cenový test doplňků: co zákazníci a architekti skutečně koupí a za kolik? | 4 |
| S15 | Kolik příjemců (architektů, řemeslníků) připojí účet ke čtení? Bez toho stojí profil plátce na ručním potvrzení | 4 |
| S16 | Platební modul TerraReality: co jde převzít beze změny a co je svázané s nájmy? | 4 |

## 24. Co nesmí zapadnout

Materiál a logistika · technologické pauzy a brány · vícepráce jako nová verze · kdo ručí · platební kalendář a potvrzení, doklady, DPH, DAC7 · zákon o platformové práci · spory a reklamace · kdo rozhoduje na místě · dům a sousedé (SVJ, hluk, odstávky, výtah, suť, parkování) · suť a úklid jako vlastní uzly · klíče a přístup · překlad chatu a deníku · práce mimo platformu v kalendáři · storno a nepříchod · havárie během rekonstrukce · souhlas s fotkami · starší a méně zdatní uživatelé na obou stranách · financování · sezónnost.

Metriky: dokončeno v termínu bez reklamace (hlavní) · aktivní zakázky na architekta · podíl šichet z cizí sítě · podíl uvolnění před a po zámku · doba do obsazení uvolněného místa · počet změn plánu na zakázku · placené hodiny / dostupné hodiny · dojezd na placenou hodinu · podíl zakázek s nákupem doplňku a průměrný nákup · podíl plateb ověřených bankou · obvyklé zpoždění plateb · spokojenost obou stran.

## 25. Otevřené otázky pro Ol1na (STOP body)

Před Fází 1:

- **STOP 1 — Kdo jsou první tři architekti?** Jména. Otázky do rozhovoru: kolik zakázek vedou naráz a kolik lidí mají v síti; čím to řídí a co zdržuje; jak často volá zákazník, jestli se pracuje; co už zkoušeli a proč to nepoužívají; sdíleli by volnou kapacitu; jak řeší materiál a slevy; kolik by zaplatili; **co říkají na přímý tok** (D12).
- **STOP 2 — Segment**: doporučuji interiérové designéry s realizací a investory.
- **STOP 3 — Pilot**: konkrétní zakázka jednoho z architektů, kde Fáze 1 poběží naostro.
- **STOP 4 — Název role** v produktu (produkt se jmenuje MegaJob).
- **STOP 5 — Sdílení řemeslníků**: výchozí nastavení a pravidlo reciprocity.
- **STOP 6 — Lehký režim** pro řemeslníka bez instalace: ano, nebo ne?
- **STOP 13 — Název společné knihovny**: `ol1n_platform_kit`, nebo jiný?

Před Fází 4 a 5:

- **STOP 7 — Právní posudek**: role zprostředkovatele, zákon o platformové práci, ohlašovací povinnost, s.r.o. (D9, D11).
- **STOP 8 — Zámky a pravidla uvolnění**: potvrdit výchozí hodnoty z kap. 7.3; kdo dělá podporu.
- **STOP 9 — Mistr zakázky**: kolik za to dostane a kdo ho vybírá.
- **STOP 10 — Topování řemeslníků** v nabídce zákazníkovi: ne (doporučuji), nebo označený pruh mimo řazení? A potvrdit ceník doplňků z kap. 14.4.
- **STOP 11 — vyřešeno:** „platí víc, než je obvyklé" se u spotřebitelů ukazuje jen jako poloha ceny konkrétní nabídky.
- **STOP 12 — vyřešeno:** společná knihovna (kap. 20.2). Úlohy v repu: Makefile jako v TerraReality a ol1n.now, pokud Ol1n neřekne jinak.

Ostatní:

- **Automatka** (`lioilsources/Automatka`): stojí na PMTrackeru a používá stejný princip — poloha se ověří a zahodí. Pro Fázi 1 z ní plyne jedna volba: příchod mimo okruh rovnou odmítnout (jako Automatka), nebo jen označit (jak je v tomto plánu).
- Jazyky v první verzi: cs + uk + en, nebo jen cs?

## 26. `CLAUDE.md` pro repo

```markdown
# MegaJob

Čti docs/plans/MEGAJOB_PLAN.md (verze 5). Stavíme JEN fázi uvedenou v plánu.
Další změny přijdou jako přírůstky; při rozporu platí novější přírůstek.

## Stack
- Backend: Go (chi, pgx, sqlc, goose, oapi-codegen, River), PostgreSQL + PostGIS
- Mobil: Flutter (Riverpod, go_router, Drift)
- Konzole: SvelteKit · Web: Astro · AI: Python jen pro LLM a přepis
- Úlohy: Makefile se stejnými cíli jako TerraReality. Její konvence platí i tady.

## Tvrdá pravidla
1. Souřadnice se NIKDY neukládají ani nelogují. Server ověří okruh a zahodí je.
2. Poloha se sbírá jen během šichty (příchod, odchod, řídké kontroly).
3. Média jen z fotoaparátu a mikrofonu appky. Žádná galerie.
4. Každý zápis má Idempotency-Key a captured_at. Klient je offline-first.
5. packages/contracts/openapi.yaml je zdroj pravdy; server i klienti se generují.
6. Každá změna stavu a ruční zásah → audit_events s důvodem.
7. Výpadek AI workeru nesmí blokovat žádnou akci uživatele.
8. Systém řemeslníkovi práci nabízí, nepřiděluje. Odmítnutí nabídky nemá žádný dopad.
9. Texty v ARB (cs, uk, en). Žádné řetězce v kódu.
10. Jeden přírůstek = jedna izolovaná funkce s testem akceptačního kritéria.
11. Každý dotaz na data zakázek je omezený pracovním prostorem (row-level security).
    Koncový bod bez testu izolace mezi prostory se nepřijímá.
12. Řemesla jsou data (trade_tags), ne výčet v kódu.
    Druh uzlu (kind) určuje chování; nové chování = nový druh, ne podmínka na název.
13. Soukromé poznámky, hodnocení a ceny z workspace_providers
    nesmí opustit pracovní prostor v žádné odpovědi API.
14. Stavy šichty offered / held / firm / released se nemění jinak
    než přechody z kap. 22.2; každý přechod je v auditu.
15. Systém nikdy nepřijímá, nedrží ani nepřeposílá peníze za práci. Kód, který by
    vytvořil zůstatek patřící platformě, je chyba. Placený doplněk nesmí změnit
    reputaci ani pořadí řemeslníků v návrhu týmu.
16. Platební profil plátce i reputace jsou vysvětlitelné a nikdy samy nerozhodují.
17. Sdílený kód patří do společné knihovny (kap. 20.2). Změna v ní jde přes PR
    a nesmí rozbít TerraReality.

## Hotovo znamená
Projde `make test`, `make lint` a `make gen-check`, akceptační kritérium přírůstku má automatický test,
appka je vyzkoušená na reálném zařízení bez signálu.
```

## 27. Zdroje

Trh a nedostatek řemeslníků
- Seznam Zprávy — úbytek 300 tisíc, chybí zhruba 100 tisíc (data ČSÚ): https://www.seznamzpravy.cz/clanek/ekonomika-firmy-remeslniku-je-malo-krome-plnych-diaru-maji-i-vyssi-prijmy-310908
- České noviny — Ipsos pro GasNet, 87 %: https://www.ceskenoviny.cz/zpravy/2641014
- TN.cz — plné kalendáře, čekání až rok: https://tn.nova.cz/zpravodajstvi/clanek/563710-v-cesku-je-nedostatek-remeslniku-na-nektere-odborniky-lide-cekaji-temer-rok
- ČT24 — 60 % stavebních firem, podvodné nabídky (22. 3. 2026): https://ct24.ceskatelevize.cz/tema/remeslnici-23732

Konkurence a ceny
- NejŘemeslníci — model pro dodavatele: https://www.nejremeslnici.cz/page/provider_intro
- NejŘemeslníci — jak to funguje pro zákazníka: https://nejremeslnici.cz/page/user_intro
- NejŘemeslníci — čísla o portálu: https://www.nejremeslnici.cz/page/advertising
- MediaGuru — 74 tisíc poptávek za 12 měsíců (starší údaj): https://www.mediaguru.cz/kkcg-nejremeslnici-cz-se-rozsiruje-vznika-nejzona
- NejŘemeslníci — cena rekonstrukce koupelny: https://www.nejremeslnici.cz/blog/rekonstrukce-koupelny-cena/
- Recenze se skluzem termínu: https://www.nejremeslnici.cz/t/1790-rekonstrukce-male-koupelny/praha/hostivice
- Recenze s trojnásobkem ceny: https://www.nejremeslnici.cz/t/1883-rekonstrukce-zachodu/usti-nad-labem/steti
- Recenze oceňující koordinaci: https://www.nejremeslnici.cz/t/156-rekonstrukce-maleho-bytu/praha/nymburk
- BusinessInfo — Stavario: https://www.businessinfo.cz/clanky/uz-zadny-stres-na-stavbach-aplikace-vim-o-vsem-pohlida-podstatne-kroky/
- NejŘemeslníci — stránka o aplikaci Stavario: https://www.nejremeslnici.cz/chytra-aplikace-stavario
- České stavby — elektronický stavební deník a přístup investora: https://www.ceskestavby.cz/clanky/elektronicky-stavebni-denik-udela-spoustu-prace-za-vas-29214.html
- StavX: https://apps.apple.com/cz/app/stavx/id6444315620 · Construct.io: https://apps.apple.com/cz/app/construct-io/id6479893058
- ClickUp — přehled zahraničních nástrojů: https://clickup.com/cs/blog/479006/software-pro-generalni-dodavatele
- TechCrunch — konec Made Renovation (18. 10. 2023): https://techcrunch.com/2023/10/18/made-renovation-which-intrigued-then-infuriated-its-customers-is-shutting-down/
- CB Insights — Made Renovation, 32 mil. USD: https://www.cbinsights.com/company/made-renovation

Segment „architekt" a dodavatelé
- Profil interiérové designérky se zajištěním řemeslníků a dohledem: https://www.nejremeslnici.cz/reference/543012-kavarna
- ČKA — Autorizační řád, chráněné označení: https://web-api.cka.cz/++api++/komora/o-komore/samospravne-organy/autorizacni-rada/@@download/doc1_file/Autorizační%20řád.pdf
- Rockwool — partnerský klub: https://www.rockwool.com/cz/technicka-podpora/realizacni-firmy/mistr-fachman/
- Loxone — partnerský program se slevami podle obratu: https://www.loxone.com/cscz/info/partnersky-program/
- DEK.cz — provizní program (adresář, aktualizace 31. 8. 2026): https://www.revshare.so/programs/advertiser/dek-cz

Regulace
- DLA Piper — český návrh zákona o platformové práci (18. 8. 2026): https://knowledge.dlapiper.com/dlapiperknowledge/globalemploymentlatestdevelopments/2026/czech-republic-progresses-implementation-of-the-platform-work-directive
- Ekonomický deník — vláda schválila návrh: https://ekonomickydenik.cz/?p=175260
- Seznam Zprávy — domněnka a definice závislé práce: https://www.seznamzpravy.cz/clanek/314251
- Advokátní deník — projednávání ve Sněmovně (4. 9. 2026): https://advokatnidenik.cz/2026/09/04/asociace-platformovych-pracovniku-zada-o-upravy-zakona-o-platformach/
- Finanční správa — DAC7: https://financnisprava.gov.cz/assets/cs/prilohy/ms-prime-dane/89954-22-FAQs_DAC7.pdf
- epravo.cz — DAC7, sankce: https://www.epravo.cz/top/clanky/dac7-aneb-nova-oznamovaci-povinnost-pro-provozovatele-platforem-115934.html
- Rada EU — DAC7, co se za platformu nepovažuje: https://data.consilium.europa.eu/doc/document/ST-9753-2020-ADD-1/cs/pdf
- epravo.cz — označování placených výsledků vyhledávání: https://epravo.cz/top/clanky/novy-ochranny-stit-pro-spotrebitele-113476.html
- Zákon o ochraně spotřebitele, část pátá (§ 20z), informování o platební morálce spotřebitelů: https://businesscenter.podnikatel.cz/pravo/zakony/spotrebitel/f5728553/

TerraReality (vlastní repo, stav k 17. 11. 2026)
- ADR 0001 (stack), 0002 (platforma nedrží peníze), 0004 (identita a row-level security), 0009 (závazky, QR Platba, párování), 0010 (vysvětlitelné skóre), 0011 (placená propagace, Stripe): https://github.com/lioilsources/terrareality/tree/main/docs/ADR
- ESTAV — kdy je stavební deník povinný: https://www.estav.cz/cz/8454.prejdete-na-elektronicky-stavebni-denik-snizite-naklady-a-usetrite-spoustu-casu

Neověřeno rešerší: detaily stavebního práva, živností, DPH, platební regulace a spotřebitelského práva; všechna trvání balíčků; všechna čísla v kap. 7.3, 7.8, 14.4 a 15; pořadí segmentů v kap. 6.1; čím se liší zavedené deníkové aplikace (spike S12).
