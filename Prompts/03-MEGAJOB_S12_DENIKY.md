# MegaJob — spike S12: deníkové aplikace a koordinátor sítě řemeslníků

Rešerše, 27. 11. 2026. Přírůstek k `01-MEGAJOB_PLAN.md` (kap. 2.2, 23).

Značky: **[O]** ověřeno na zdroji · **[D]** odhad. „Není uvedeno“ znamená nenalezeno na webu ani v App Store. Neznamená to jistě, že funkce chybí.

## 1. Srovnání

| Aplikace | Pro koho | Externí řemeslník | Nabídka směny, přijmout/odmítnout | Kalendář přes víc zadavatelů | Portál zákazníka | Docházka a GPS | Cena | Offline |
|---|---|---|---|---|---|---|---|---|
| **Stavario** | firma s vlastními lidmi; stavar.io pro svépomoc a OSVČ [O] | Portál subdodavatele 500 Kč/měs. + 99 Kč za subdodavatele [O] | ne (Gantt a úkoly) [O] | ne [D] | investorský portál, investoři se nepočítají do uživatelů [O] | selfie + GPS, šéf vidí kdy, kde a jak dlouho [O] | 99 Kč/uživatel/měs.; Starter 1 995, Profi 5 495 Kč/měs.; stavar.io 990–3 650 Kč/rok [O] | neověřeno |
| **StavX** | malé stavby [O] | není uvedeno | ne | ne | ne | poloha i na pozadí [O] | zdarma; web nefunguje, recenze 1★ [O] | není uvedeno |
| **STAVEE** | střední a velké firmy, právní e-deník [O] | neomezeně uživatelů [O] | ne | ne | investor podle oprávnění [O] | ne | Basic 599 Kč/měs. [O] | prohlížeč |
| **Construct.io** | firma: pracovníci, hodiny, materiál [O] | není uvedeno | ne | ne | ne | docházka bez popisu [O] | ceník nenalezen | synchronizace |
| **Buildo** (SK/CZ) | OSVČ až firma [O] | pozvání spolupracovníků [O] | ne | ne | ne | ne | Free; PRO 9,99 €/uživatel/měs.; od 6,99 €/stavba/měs. [O] | ano [O] |
| **Buildertrend** (US) | stavitel se subdodavateli [O] | Sub Portal zdarma [O] | **ano**, Confirm/Decline [O] | ne [D] | ano [O] | geofence, poloha se ukládá [O] | od ~499 $/měs. [O] | ano [O] |
| **Fieldwire** (US) | GC i specializované firmy [O] | vlastník platí i za pozvané [O] | ne | ne | ne | ne | 0–89 $/uživatel/měs. [O] | ano [O] |
| **Houzz Pro** (US) | designéři a remodeleři [O] | nejasné [O] | není uvedeno | ne | ano [O] | není uvedeno | 99–399 $/měs. [O] | není uvedeno |
| **DACH** (plancraft, Craftnote, HERO, craftboxx) | řemeslná firma [O] | zdarma jen u docu tools [O] | craftboxx: dispečink vlastní party [O] | ne | není uvedeno | HERO: evidence času [O] | ~15–300 €/měs. [O] | není uvedeno |

## 2. Poznámky

- **Stavario** je nejbližší konkurent.
  - Model je „firma řídí své lidi“ a externisté jsou placený doplněk.
  - Docházka je kontrolní nástroj (selfie, GPS, přesuny mezi stavbami), tedy opak přístupu „ověř okruh a zahoď“.
  - stavar.io převádí zprávy z **WhatsAppu** do deníku. Výrobce tím přiznává, že řemeslníci zůstávají ve WhatsAppu.
- **StavX** vypadá opuštěně.
- **STAVEE** je čistě právní e-deník a plánování lidí nemá.
- **Construct.io** a **Buildo** jsou zápisníky a docházka. Buildo je nejlevnější a má offline režim.
- **Buildertrend** jako jediný dělá potvrzení termínu subdodavatelem (podobně JobTread: RSVP). Subdodavatel nic neplatí. Nejčastější námitka stavitelů je podle podcastu Buildertrendu „my subs won't use it“.
- **Fieldwire**: s externisty se platí za místa.
- **Houzz Pro** míří na designéry. Je ale americký, drahý a bez češtiny.

### Proč to koordinátoři (pravděpodobně) nepoužívají

- Reference na NejŘemeslníci: architektka dělala návrh i dozor a se zákazníkem byla „v kontaktu mobilem nebo přes WhatsApp“ [O].
- Řemeslníci se nechtějí registrovat do aplikace každého zadavatele [O, americké zdroje].
- Ceny za uživatele trestají koordinátora, kterému nikdo nepatří [D].
- Selfie a sledování polohy jsou pro OSVČ nepřijatelné a koordinátor je k tomu nemůže přinutit [D].
- Obsazování („kdo má ve čtvrtek volno a kdo potvrdí“) neřeší nikdo [D].
- Přímá česká data o tom, proč koordinátoři tyto aplikace nepoužívají, chybějí. Je to otázka do rozhovorů (STOP 1).

## 3. Co z toho plyne pro MegaJob

**Mezery, které můžeme tvrdit:**

1. Model pro koordinátora sítě, ne pro firmu.
2. Nabídka směny s předběžným, pak závazným přijetím. Dvoustupňový model nemá nikdo.
3. **Jeden kalendář řemeslníka přes víc zadavatelů.** Nemá ho nikdo, ani v USA. Je to hlavní odlišení a motivace pro řemeslníka.
4. Ověřená přítomnost bez sledování („řemeslník není zaměstnanec“).
5. Sdílená kapacita mezi koordinátory.

**Co musíme mít aspoň stejně dobré:**

- Deník s fotkami, počasím, kopií předchozího dne a exportem do PDF.
- Offline zápis.
- Pohled zákazníka zdarma.
- Fotky podle kroků.
- Vstup rychlejší než poslat fotku do WhatsAppu.

Právní e-deník s kvalifikovaným podpisem zatím ne [D].

**Cenová kotva:**

- Řemeslník zdarma.
- Koordinátor ~300–600 Kč/měs. bez ohledu na počet řemeslníků, nebo cena za aktivní zakázku [D].
- České kotvy:
  - 990–3 650 Kč/rok (stavar.io);
  - 599 Kč/měs. (STAVEE);
  - ~2 000 Kč/měs. (Stavario Starter);
  - 9,99 €/uživatel (Buildo).

**Zbývá ověřit:** offline režim a zásady soukromí u polohy ve Stavariu, ceník Construct.io a aktuální cena Houzz Pro.

## 4. Zdroje

- Stavario: https://stavario.com/cenik · https://stavario.com/cs/sluzby/dochazkovy-system · https://stavario.com/cs/klientske-rozhrani · https://stavario.com/cs/pro-koho · https://stavar.io
- StavX: https://apps.apple.com/cz/app/stavx/id6444315620
- STAVEE: https://www.stavee.cz
- Construct.io: https://apps.apple.com/cz/app/construct-io/id6479893058 · https://bbase.cz
- Buildo: https://buildoapp.com/CZ
- Buildertrend:
  - https://buildertrend.com/pricing/
  - https://buildertrend.com/app/
  - https://buildertrend.com/help-article/advanced-schedule-overview/
  - https://buildertrend.com/communication/subcontractor-software/
  - https://buildertrend.com/podcast/the-better-way/s03ep04-sync-subs/
  - https://www.capterra.com/p/70092/Buildertrend/reviews/
- JobTread: https://www.jobtread.com/product-updates/2025-07-14-rsvp-to-schedule-tasks
- Fieldwire: https://www.fieldwire.com/pricing/ · https://help.fieldwire.com/hc/en-us/articles/115005760003
- Houzz Pro: https://houzz.com/houzz-pro/pricing · https://www.g2.com/products/houzz-pro/pricing
- DACH:
  - https://plancraft.com/en-gb/prices
  - https://omr.com/de/reviews/product/craftnote/pricing
  - https://hero-software.de/pricing
  - https://craftboxx.de/en/pricing
  - https://docu-tools.com/en/preise/
- NejŘemeslníci, reference: https://www.nejremeslnici.cz/reference/397529-navrh-bytu-a-rekonstrukce · https://www.nejremeslnici.cz/reference/1009843-rekonstrukce-bytu
- ESTAV, online deník: https://www.estav.cz/cz/6521.stavebni-denik-je-mozne-vest-i-on-line
