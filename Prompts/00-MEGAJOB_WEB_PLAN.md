# MegaJob — stránka na olin.now (plán pro Opus)

> Verze 1 · 26. 11. 2026
> Repo: `lioilsources/ol1n.now` · větev `apps/megajob` · zdroj obsahu: `MEGAJOB_PLAN.md` verze 5
> Samostatný plán. Hlavní plán produktu se tímhle nemění.

## 0. Co má vzniknout

| Stránka | Co na ní je |
|---|---|
| `megajob.html` | Stránka aplikace v katalogu: popis, ukázka návrhů, stav |
| `megajob-visuals.html` | Galerie návrhů: 5 toků a 19 obrazovek |
| `megajob-features.html` | „Jak to funguje": funkce po rolích, s návrhy obrazovek |
| panel na `/business` | Nabídka pilotu pro koordinátory (krok 7, až po schválení textu) |

Aplikace zatím neexistuje. Nevznikají žádné screenshoty, odkazy do obchodů ani buildy.

Než začneš, přečti v repu `CLAUDE.md`, `docs/galleries.md`, `docs/pages.md` a `docs/apps.md`. Kde se tento plán liší od pravidel repa, platí repo.

## 1. Pravidla poctivosti (závazná)

1. **Všude je jasné, že se appka teprve staví.** Sekce „Stav" na konci každé stránky.
2. **Každý obrázek je návrh.** Má přímo v sobě pruh „NÁVRH · MegaJob", aby zůstal poctivý i vytržený ze stránky.
3. **Sekce „Screenshoty" zůstanou prázdné.** Web do nich sám napíše „Zatím bez screenshotů". Návrhy patří do galerie vizuálů, ne mezi screenshoty.
4. **Žádné recenze, počty uživatelů, loga partnerů ani odznaky obchodů.**
5. **Jména a adresy v návrzích jsou smyšlené** a stránka to říká.
6. **Žádné ceny MegaJobu.** Ceník doplňků je zatím odhad; stránka říká jen „základ zdarma, placené doplňky". Smyšlené částky zakázek uvnitř návrhů nevadí.
7. **Žádné právní sliby.** U plateb jen fakt: peníze jdou přímo řemeslníkovi.

## 2. Co kam v repu patří

```
apps/megajob/
  meta.md                      # front-matter + popis (kap. 4.1)
  icon.png                     # 512×512, prozatímní (STOP 1)
  i18n/en.md                   # anglický popis
  wireframes/                  # zdroje návrhů, build je ignoruje
    wf.css
    wireframes.tsv             # id kind cat ord label
    screens/<id>.html          # 19 obrazovek
    boards/<id>.html           # 5 toků
  visuals/
    cats.tsv                   # ručně, kap. 6.1
    assets.tsv                 # generuje skript
    toky/ remeslnik/ zakaznik/ koordinator/   # *.webp
  pages/
    features.html              # kap. 4.2
    features.en.html
scripts/render-wireframes.sh   # nový, autorský krok
Makefile                       # nový cíl `wireframes`
assets/css/store.css           # dvě nová pravidla (kap. 5.4)
docs/galleries.md, docs/apps.md  # doplnit odstavec
```

Fakta z repa, na kterých plán stojí:

- Galerie vizuálů se zapne sama, jakmile existuje `apps/<slug>/visuals/cats.tsv`. Manifesty jdou psát ručně (stejně je to u `alienmatch`).
- `cats.tsv`: `id  title  note  grid`. `assets.tsv`: `cat  ord  file  label  w  h`. Oddělovač je tabulátor.
- Čtvrtý sloupec `cats.tsv` se propíše jako třída CSS, takže nové rozložení je jen nové pravidlo v `store.css`.
- Ukázka na stránce aplikace bere začátek **první** kategorie; u rozložení `sheet` jeden kus.
- Build kopíruje celou složku `visuals/` do `dist/visuals/megajob/`.
- Podstránka `apps/<slug>/pages/<name>.html` se stane `dist/<slug>-<name>.html`. Odkaz na ni se vezme z komentářů `<!-- title: -->` a `<!-- intro: -->`. Překlad je `pages/<name>.<lang>.html`.
- Podstránka vizuálů se staví jen česky.

## 3. Kroky

| # | Krok | Hotovo, když |
|---|---|---|
| 1 | Kostra: `meta.md`, prozatímní ikona | `make build` vytvoří `megajob.html`; v sekci Ke stažení je „Buildy brzy k dispozici" |
| 2 | Sada pro návrhy: `wf.css`, `render-wireframes.sh`, cíl `make wireframes` | Jedna zkušební obrazovka se vykreslí do WebP s pruhem NÁVRH |
| 3 | Návrhy: 19 obrazovek a 5 toků podle kap. 6 | `make wireframes APP=megajob` vyrobí 24 souborů a `assets.tsv` |
| 4 | Galerie: `cats.tsv`, pravidla CSS | `megajob-visuals.html` ukáže 4 kategorie; ukázka na stránce aplikace je tok „Jak MegaJob funguje" |
| 5 | Podstránka `features.html` | `megajob-features.html` existuje, stránka aplikace na ni odkazuje |
| 6 | Angličtina: `i18n/en.md`, `features.en.html`, `langs: cs,en` | `megajob.en.html` a `megajob-features.en.html` existují |
| 7 | Panel na `/business` (kap. 7) — **až po schválení textu** | Kontrola překladů projde pro všech 13 jazyků |
| 8 | Dalších 43 jazyků — **až na pokyn** | Stejný postup jako u ostatních aplikací |

Postup odevzdání: větev `apps/megajob` → PR → sloučení → `make deploy`. Kroky 1–6 jsou jeden PR, krok 7 druhý.

## 4. Texty

### 4.1 `apps/megajob/meta.md`

```markdown
---
slug: megajob
name: MegaJob
repo:
tagline: Rekonstrukce bez obvolávání — řemeslníci, harmonogram a dozor na dálku na jednom místě
featured: false
visuals: "{n} návrhů obrazovek a toků. Jsou to wireframy, ne snímky hotové aplikace — MegaJob se teprve staví."
langs: cs
desktop: Web
mobile: android,ios
artifacts:
appstore:
playstore:
testflight:
---
MegaJob je nástroj pro rekonstrukce bytů a domů. Rozloží zakázku na kroky,
obsadí je řemeslníky, hlídá harmonogram a ukazuje, co se na místě opravdu
děje — i když jste sto kilometrů daleko.

Tahle stránka popisuje, co stavíme. Obrázky jsou návrhy obrazovek, ne snímky
hotové aplikace. Jména a adresy v nich jsou smyšlené.

### Pro koho

- **Koordinátor** — architekt, designér, stavbyvedoucí nebo správce bytů, který
  dnes řídí rekonstrukce z telefonu a skupinových chatů. Zvládne víc zakázek
  najednou.
- **Řemeslník** — má jeden kalendář pro všechny, pro koho pracuje. Méně
  telefonátů, méně ježdění, důkaz o odvedené práci.
- **Zákazník** — vidí, kdo je na místě, co se udělalo a co bude dál. Nemusí si
  brát dovolenou na hlídání bytu.

### Zakázka jako tok

Rekonstrukce je řada kroků, které na sebe navazují: prohlídky, bourání,
rozvody, zednické práce, obklady, kompletace, předání. Mezi nimi jsou pauzy na
schnutí, dodávky materiálu a kontroly před zakrytím. MegaJob tenhle tok drží
pohromadě. Krok jde vložit kdykoli, i do rozjeté zakázky, a každá změna je nová
verze nabídky, kterou zákazník schvaluje.

### Práci nabízíme, nepřidělujeme

Řemeslník má vlastní ceník a vlastní kalendář. Nabídku přijme, odmítne nebo
navrhne jiný termín. Odmítnutí ho nic nestojí. Přijatou práci může před
uzamčením termínu pustit, když dostane lepší; uvolněné místo se nabídne dalšímu
a zákazník o změně ví.

### Deník a dozor na dálku

Při příchodu appka ověří, že je řemeslník na místě. Souřadnice se neukládají a
mimo šichtu se nesbírá nic. Fotky před a po jdou jen z fotoaparátu appky.
Zákazník vidí „na místě od 7:42 do 15:10" a deník dne, ne tečku na mapě.

### Platby na očích

Peníze přes MegaJob netečou. Zákazník platí řemeslníkovi přímo QR kódem,
MegaJob platbu spáruje a ukáže, co je uhrazené a co po splatnosti.

### Hodnocení z faktů

Řemeslníka hodnotí příchody, deník, reklamace a to, jak jeho práci převzalo
další řemeslo. Zákazníka hodnotí jeho platby. Hodnocení ani pořadí řemeslníků
se nedá koupit.

### Zdarma a placené

Základ bude zdarma. Platit půjde za viditelnost zakázky, rychlost a nadstandard,
a placené bude vždy označené.

### Stav

Připravujeme. Hotový je plán a návrhy obrazovek. První verze bude nástroj pro
koordinátory: zakázka, šichty, deník a dozor na dálku. Sdílení volných kapacit
mezi koordinátory, platby na očích a zadání bez koordinátora přijdou potom.
```

Poznámka pro Opus: ověř, že parser front-matteru snese uvozovky u `visuals:`. Pokud ne, napiš hodnotu bez nich.

### 4.2 `apps/megajob/pages/features.html`

Stejná stavba jako `apps/predavka/pages/features.html`: hlavičkové komentáře, `p.lead`, `nav.rules-toc`, pak sekce `h2` s blokem `.feat`.

```html
<!-- title: Jak to funguje -->
<!-- intro: Cesta zakázky od poptávky po zaplacenou práci a co při ní vidí řemeslník, zákazník a koordinátor — na návrzích obrazovek. -->
<p class="lead">MegaJob se teprve staví. Tahle stránka ukazuje, jak má fungovat. Obrázky jsou návrhy obrazovek, ne snímky hotové aplikace; jména a adresy jsou smyšlené. Co bude v první verzi a co později, je na konci.</p>
```

Obsah `nav.rules-toc` a sekcí:

| Kotva | Nadpis | Obrázky | Text |
|---|---|---|---|
| `#prehled` | Jak MegaJob funguje | tok `t1-prehled` | 4.2.1 |
| `#zakazka` | Cesta zakázky | tok `t2-zakazka`; `c2-nabidka`, `c6-osnova` | 4.2.2 |
| `#remeslnik` | Řemeslník | `r1-dnes`, `r2-nabidka`, `r3-sichta`, `r6-kalendar` | 4.2.3 |
| `#denik` | Deník a dozor na dálku | tok `t3-den`; `r4-fotky`, `r5-zapis`, `c4-dnes`, `c5-denik` | 4.2.4 |
| `#zakaznik` | Zákazník | `c1-prihlaska`, `c3-tym` | 4.2.5 |
| `#zmeny` | Když se plán změní | tok `t4-zmena`; `c7-zmena` | 4.2.6 |
| `#predavka` | Předávka mezi řemesly | `r7-predavka` | 4.2.7 |
| `#platby` | Platby na očích | tok `t5-platby`; `c8-platby` | 4.2.8 |
| `#koordinator` | Koordinátor | `a1-dnes`, `a2-osnova`, `a3-sit`, `a4-burza` | 4.2.9 |
| `#stav` | Stav a co bude kdy | — | 4.2.10 |

Obrazovky jdou do pásu `.feat-shots` (`figure > img + figcaption`), toky do `figure.feat-board`. Cesty: `visuals/megajob/<kategorie>/<id>.webp`. Každý `img` má `alt` z popisku v `wireframes.tsv` a `loading="lazy"`.

**4.2.1 Jak MegaJob funguje**

> Zakázka může přijít dvěma cestami. Buď ji řídí koordinátor, který zná zákazníka i své řemeslníky, nebo ji zákazník zadá přímo a plán sestaví systém z ověřených řemeslníků. Obě cesty používají stejný tok zakázky, stejné šichty a stejný deník.

**4.2.2 Cesta zakázky**

> Zakázka je strom vrstev a kroků. Krok může být práce, ale i prohlídka statika, dodávka materiálu, souhlas společenství vlastníků nebo pauza na schnutí.

- **Nabídka má verze.** Nejdřív orientační rozpětí ceny a termínu. Po prohlídkách závazná nabídka. Každá další změna je nová verze, u které zákazník vidí rozdíl a schvaluje ho.
- **Nálezy mění plán.** Když prohlídka najde shnilou stoupačku, vznikne návrh nové vrstvy s cenou a dopadem na termín.
- **Krok jde vložit kdykoli**, i do rozjeté zakázky.
- **Rozděl a panuj.** Celou vrstvu jde předat partě; její vedoucí si ji rozdělí sám.

**4.2.3 Řemeslník**

> Jeden kalendář pro všechny, pro koho řemeslník pracuje.

- **Dnes**: šichty v pořadí, dojezdy mezi nimi a volná okna, do kterých se vejde drobná práce poblíž.
- **Nabídka**: rozsah, termín, cena podle vlastního ceníku, kdo dělá před ním a po něm, dojezd a jak zadavatel platí. Odpovědi: Beru, Nemůžu, Navrhnout jiný termín.
- **Odmítnutí nic nestojí.**
- **Předběžně a potvrzeno.** Přijatá práce je do uzamčení termínu jen předběžná a jde uvolnit. Po uzamčení je závazná.

**4.2.4 Deník a dozor na dálku**

> Jeden zápis za šichtu: kdy přišel a odešel, fotky před a po, co se udělalo, kolik je hotovo a co se zadrhlo.

- **Příchod ověřuje server.** Appka pošle polohu jen při příchodu a odchodu. Server zjistí, jestli je řemeslník na místě, uloží odpověď ano nebo ne a souřadnice zahodí.
- **Mimo šichtu se nesbírá nic.** Žádná trasa, žádná tečka na mapě.
- **Fotky jen z fotoaparátu appky**, ne z galerie.
- **Hlasová poznámka** místo psaní špinavýma rukama.
- **Funguje bez signálu.** Zápis se odešle, až bude připojení.
- **Zákazník** vidí, kdo je na místě a od kdy, a večer dostane souhrn dne.

**4.2.5 Zákazník**

> Zákazník neschvaluje jednotlivé šichty. Schvaluje rozsah, cenu, termín, tým a změny.

- **Přihláška**: co chce udělat, fotky nebo krátké video, kdy. Jde i namluvit a může ji podat příbuzný na dálku.
- **Tým**: ke každé části práce schvaluje skupinu dvou až čtyř řemeslníků. Kohokoli může vyřadit.
- **Důvěrník**: větší změny může spoluschvalovat druhá osoba, třeba syn nebo dcera.

**4.2.6 Když se plán změní**

> Řemeslník může předběžně přijatou práci pustit, když dostane lepší. Aby zákazník nezůstal s rozbouranou koupelnou, platí tři pravidla.

- **Zámek.** Před začátkem se termín uzamkne a práce je závazná.
- **Rozjetou zakázku opustit nejde.** Jakmile se začne bourat, navazující kroky jsou závazné.
- **Náhrada ze schválené skupiny.** Uvolněné místo dostane další člověk ze skupiny, kterou zákazník už schválil. Zákazník vidí, kdo odchází, kdo přichází a od kdy, a může změnu přijmout, chtít někoho jiného nebo počkat.

**4.2.7 Předávka mezi řemesly**

> Kdo nastupuje, přebírá práci po tom, kdo končí: s kontrolním seznamem a fotkami. Obkladač pozná špatně vyrovnanou stěnu líp než zákazník. Výhrada jde tomu, kdo zakázku řídí, a počítá se do hodnocení.

**4.2.8 Platby na očích**

> Peníze přes MegaJob netečou. Zákazník platí řemeslníkovi přímo.

- **Platební kalendář** je součást nabídky: kdo, komu, kolik a po kterém kroku.
- **QR Platba** pro každou částku. Platba se pozná podle symbolu a spáruje se sama, nebo ji příjemce potvrdí.
- **Dluh je vidět**: co je uhrazené, co čeká a co je po splatnosti.
- **Platby jsou hodnocení plátce.** Platí? Platí včas? Platí celé? Řemeslník to vidí, než nabídku přijme.
- **Zadržená platba za vadnou práci se do hodnocení nepočítá**, dokud se spor nevyřeší.

**4.2.9 Koordinátor**

> Nástroj pro toho, kdo zakázky řídí. Funguje na telefonu, protože koordinátor je víc na stavbě než u stolu.

- **Dnes**: všechny zakázky naráz, kdo kde je, a upozornění, když někdo nepřišel.
- **Osnova**: strom zakázky, do kterého jde vkládat, přesouvat a předávat partě.
- **Síť**: vlastní řemeslníci s poznámkami, které nikdo jiný nevidí. U každého je vidět, kdy má volno.
- **Burza kapacit**: když vlastní síť nestačí, volné kapacity řemeslníků od jinud. Poptávku jde topovat a je to na ní vidět. Pořadí řemeslníků se koupit nedá.

**4.2.10 Stav a co bude kdy**

> Appka zatím neexistuje. Hotový je plán a tyto návrhy.

| Kdy | Co |
|---|---|
| První verze | Nástroj pro koordinátory: zakázka a osnova, šichty, přijetí a uvolnění, deník, dozor na dálku |
| Potom | Verze nabídky, nálezy z prohlídek, přeplánování, předávky |
| Potom | Sdílené kapacity mezi koordinátory, hodnocení řemeslníků |
| Potom | Platby na očích a placené doplňky |
| Nakonec | Zadání bez koordinátora |

> Hledám první koordinátory, kteří by nástroj vyzkoušeli na skutečné zakázce.

Poslední větu doplň odkazem na `/business` až po kroku 7. Do té doby zůstane bez odkazu.

## 5. Sada pro návrhy

### 5.1 Vzhled

Schválně hrubý, aby si ho nikdo nespletl s hotovým designem.

| Prvek | Hodnota |
|---|---|
| Pozadí | `#ffffff` |
| Text | `#222222` |
| Tlumený text | `#8a8a8e` |
| Linky | `#c9c9ce`, 1 px |
| Výplně | `#f2f2f4` |
| Hlavní tlačítko a aktivní stav | `#2f6fed` |
| Upozornění (hledáme náhradu, po splatnosti) | `#d97706` |
| V pořádku (potvrzeno, spárováno, ověřeno) | `#2e9e5b` |
| Písmo | systémové |
| Zaoblení | 12 px |
| Zástupná fotka | čárkovaný obdélník s úhlopříčkami |
| „Předběžně" | čárkovaný okraj |
| „Obsazeno jinde", vlastní zaneprázdnění | šrafování |

### 5.2 Rozměry

| Druh | Plátno | Měřítko | Výstup |
|---|---|---|---|
| Obrazovka | 390 × 880 px (844 obrazovka + 36 pruh NÁVRH) | 2 | 780 × 1760 WebP, kvalita 82, do 120 kB |
| Tok | 1600 × 1000 px (včetně pruhu NÁVRH) | 1,5 | 2400 × 1500 WebP, kvalita 82, do 250 kB |

Pruh dole v každém obrázku: šedý, text „NÁVRH · MegaJob · olin.now".

### 5.3 Stavebnice v `wf.css`

`.wf-phone` (rám), `.wf-status` (horní lišta s časem 9:41), `.wf-title`, `.wf-card`, `.wf-row`, `.wf-chip`, `.wf-badge` (`.ok`, `.warn`, `.tentative`), `.wf-btn` (`.primary`, `.outline`), `.wf-photo` (zástupná fotka), `.wf-qr` (zástupný QR), `.wf-avatar`, `.wf-progress`, `.wf-tabbar`, `.wf-note`, `.wf-stamp` (pruh NÁVRH). Pro toky: `.wf-node`, `.wf-arrow`, `.wf-lane`, `.wf-callout`.

Jedna obrazovka = jeden soubor HTML, který načte `../wf.css`. Žádný JavaScript.

### 5.4 Skript a CSS

`scripts/render-wireframes.sh <slug>` (autorský krok, na CI neběží, výstup se commituje):

```
1. spusť místní server nad apps/<slug>/wireframes
2. pro každý řádek wireframes.tsv (id kind cat ord label):
   a. sestav plán pro scripts/shoot.mjs:
      screen: device {width:390, height:880, scale:2, mobile:true}
      board:  device {width:1600, height:1000, scale:1.5, mobile:false}
      kroky: goto http://localhost:PORT/<kind>s/<id>.html, wait 300, shot <tmp>/<id>.png
   b. magick <tmp>/<id>.png -quality 82 apps/<slug>/visuals/<cat>/<id>.webp
3. přepiš apps/<slug>/visuals/assets.tsv: cat ord file label w h (rozměry z výsledného souboru)
4. cats.tsv nech být (je psaný ručně)
```

`Makefile`: cíl `wireframes` s popisem „(authoring) Render apps/<slug>/wireframes into its visuals gallery (APP=<slug>)".

`assets/css/store.css`:

```css
.sprite-grid.phone { grid-template-columns: repeat(auto-fill, minmax(170px, 1fr)); }
.sprite-grid.phone .sprite img { width: 100%; height: auto; border-radius: 12px; }
.feat-board { margin: 0 0 14px; }
.feat-board img { display: block; width: 100%; height: auto; background: #fff;
                  border-radius: 12px; border: 1px solid var(--border); }
```

Zkontroluj základní pravidlo `.sprite img`; pokud nastavuje pevnou výšku, pravidlo `phone` ji musí přebít. Nové rozložení `phone` dopiš do výčtu v hlavičce `scripts/import-visuals.sh` a do `docs/galleries.md`.

## 6. Návrhy

### 6.1 `apps/megajob/visuals/cats.tsv`

```
toky	Jak to funguje	Pět toků od poptávky po zaplacenou práci. Návrhy, ne snímky hotové aplikace.	sheet
remeslnik	Řemeslník	Den, nabídky, deník a předávka. Návrhy obrazovek.	phone
zakaznik	Zákazník	Přihláška, nabídka, tým, průběh, změny a platby. Návrhy obrazovek.	phone
koordinator	Koordinátor	Přehled dne, osnova, síť řemeslníků a burza kapacit. Návrhy obrazovek.	phone
```

Kategorie `toky` musí být první: její první kus je ukázka na stránce aplikace.

### 6.2 Toky (`boards/`)

| ID | Popisek | Co je na obrázku |
|---|---|---|
| `t1-prehled` | Jak MegaJob funguje | Vlevo „Zákazník". Dvě cesty: „Zakázku řídí koordinátor" a „Přímo: plán sestaví systém". Obě vedou do „Tok zakázky" → „Šichty" → „Deník a dozor na dálku". Zdola do „Šichty" vede „Ověření řemeslníci". Dvě poznámky: „Platby jdou přímo a jsou vidět", „Hodnocení z faktů". |
| `t2-zakazka` | Cesta zakázky | Řada: Poptávka → Orientační nabídka → Prohlídky → Nálezy → Závazná nabídka → Zakázka. Pod ní vrstvy: Bourání → Rozvody → Zednické práce → Obklady → Kompletace → Předání; mezi nimi malé uzly „schnutí", „dodávka", „kontrola před zakrytím". Poznámky: „Krok jde vložit kdykoli", „Každá změna je nová verze, kterou zákazník schvaluje". |
| `t3-den` | Den řemeslníka | Pět zmenšených obrazovek se šipkami: Dnes → Vyrážím → Jsem na místě → Fotky před, zápis, fotky po → Odcházím. U „Jsem na místě" poznámka „Poloha se ověří a souřadnice se zahodí". Dole pruh „Co vidí zákazník": „Na místě od 7:42" a „Večerní souhrn dne". |
| `t4-zmena` | Když řemeslník vezme lepší práci | Časová osa: Nabídnuto → Předběžně → **Zámek** → Potvrzeno. Z „Předběžně" odbočka: „Uvolní" → „Další ze schválené skupiny" → „Zákazník dostane oznámení". Druhá odbočka: „Nikdo ze skupiny" → „Zákazník rozhoduje: přijmout, jiného, počkat". Poznámka: „Rozjetou zakázku opustit nejde". |
| `t5-platby` | Platby na očích | Řada: Platební kalendář → Závazek s QR Platbou → Zákazník platí přímo řemeslníkovi → dvě větve „Banka spáruje" a „Příjemce potvrdí: Přišlo" → Uhrazeno → Hodnocení plátce: „Platí? Včas? Celé?". Poznámka: „MegaJob peníze nedrží". |

### 6.3 Obrazovky řemeslníka (`screens/`, kategorie `remeslnik`)

| ID | Popisek | Obsah shora dolů |
|---|---|---|
| `r1-dnes` | Dnes | Titulek „Dnes · čtvrtek". Karta „7:30–11:30 · Hydroizolace · Vinohrady", odznak Potvrzeno, „dojezd 18 min". Karta „12:15–13:30 · Silikony · Žižkov", odznak Předběžně (čárkovaný okraj), „dojezd 9 min". Karta „14:00–16:00 · Zaměření zástěny · Vršovice", Potvrzeno. Pruh „Volno 16:00–18:00 · 2 nabídky poblíž". Spodní lišta: Dnes · Nabídky · Kalendář · Já. |
| `r2-nabidka` | Nabídka práce | Štítek „Nabídka · platí ještě 3 h 40 min". „Obklady a dlažba · koupelna 4 m²". „Praha 3 – Žižkov · adresa po přijetí". „Po–Pá · blok 5 dní". „Cena podle tvého ceníku: 38 400 Kč", odznak „v obvyklém pásmu". „Před tebou: hydroizolace · Po tobě: kompletace sanity". „Dojezd 22 min". Blok „Plátce: platí včas · 12 uhrazených závazků". Tlačítka: **Beru** · Nemůžu · Navrhnout jiný termín. |
| `r3-sichta` | Detail šichty | „Hydroizolace · Vinohrady". „Ukázková 12, Praha 2". „Přístup: klíče ve schránce, kód po příjezdu". Úkoly: Penetrace, Stěrka první vrstva, Páska do rohů. „Materiál je na místě". Odznak „Potvrzeno". Tlačítka: **Vyrážím** · Jsem na místě. |
| `r4-fotky` | Fotky před | Hlavička „Fotky před · 2 z 2". Velký zástupný náhled fotoaparátu. Dva malé náhledy. Poznámka „Jen fotoaparát appky". Tlačítko **Pokračovat k práci**. |
| `r5-zapis` | Zápis | Úkoly, dva ze tří odškrtnuté. Ukazatel „Hotovo 70 %". Tlačítko mikrofonu „Namluvit poznámku" a dva řádky přepisu. „Materiál: stěrka 6 kg". Tlačítko s obrysem „Nahlásit problém". Tlačítko **Fotky po**. |
| `r6-kalendar` | Kalendář | Týden Po–Ne. Plný blok Po–Pá „Obklady · Žižkov". Bod v úterý 16:00. Čárkovaný blok v sobotu „Předběžně: malba · Karlín · zámek ve čtvrtek". Šrafovaný blok ve středu odpoledne „Vlastní práce". Legenda: Potvrzeno · Předběžně · Moje zaneprázdnění. |
| `r7-predavka` | Předávka | „Přebíráš po: zedník · vyrovnání podlahy". Seznam: „Rovinnost do 2 mm" ano, „Podklad suchý" ano, „Rohy pravoúhlé" ne + zástupná fotka. Tlačítka: Přebírám · **Přebírám s výhradou**. |

### 6.4 Obrazovky zákazníka (kategorie `zakaznik`)

| ID | Popisek | Obsah shora dolů |
|---|---|---|
| `c1-prihlaska` | Přihláška | „Krok 2 ze 4". Otázka „Co chcete udělat?". Volby: Koupelna (vybráno), Kuchyň, Podlahy, Celý byt, Něco jiného. „Přidejte fotky nebo krátké video": tři zástupné dlaždice a „+". Pole „Kdy: duben–květen". Text „Můžete i namluvit". Tlačítko **Pokračovat**. |
| `c2-nabidka` | Nabídka | „Verze 2 · po prohlídce". „Koupelna, 4 m²". „Cena 162 000–178 000 Kč". „Termín 6.–27. 4.". Blok „Co se změnilo": „+ výměna stoupačky (nález z prohlídky) · +14 000 Kč · +2 dny". Pět řádků vrstev. Tlačítka: **Schválit** · Zeptat se. |
| `c3-tym` | Tým | „Ke každé části práce schvalujete skupinu". Karta „Obklady": Petr N. · 4,9 · 31 zakázek; Jana K. · 4,8 · 12 zakázek; Oleh M. · nový · 3 zakázky · s dozorem navíc. U každého křížek. Karta „Voda a odpad": dva lidé. Tlačítko **Souhlasím se všemi**. |
| `c4-dnes` | Moje rekonstrukce | „Koupelna · den 6 z 15". Karta „Dnes na místě: Petr N., obkladač · od 7:42", odznak „ověřeno". „Včera: 7:38–15:10 · hotovo 60 % · 8 fotek". Řádky: Obklady — Potvrzeno; Kompletace — Předběžně; Malba — Oslovujeme. Tlačítko Deník. |
| `c5-denik` | Deník dne | „Úterý". „Petr N. · 7:38–15:10 · příchod ověřen". Dvojice zástupných fotek „před" a „po". Zápis: „Položen obklad dvou stěn, zbývá stěna u okna." „Hotovo 60 %". „Materiál: lepidlo 2 pytle". |
| `c6-osnova` | Osnova | Svislý seznam s tečkami: Prohlídky, Bourání, Rozvody, Zednické práce, Hydroizolace (všechny hotové), Obklady (probíhá, s ukazatelem), šedý uzel „Schnutí 24 h", uzel „Dodávka zástěny", Kompletace, Malba, Předání. |
| `c7-zmena` | Změna v týmu | Nadpis „Změna u obkladů". „Odchází: Petr N. · vzal jinou práci". „Přichází: Jana K. · 4,8 · 12 zakázek · ze skupiny, kterou jste schválili". „Od pondělí · termín beze změny · cena beze změny". Tlačítka: **Přijmout** · Chci jiného · Počkat · Zatraktivnit zakázku. |
| `c8-platby` | Platby | „Platební kalendář". Řádek „Bourání · 18 000 Kč · uhrazeno · ověřeno bankou". Řádek „Rozvody · 24 000 Kč · uhrazeno · potvrdil příjemce". Řádek „Obklady · 38 400 Kč · splatné po předávce", pod ním zástupný QR kód a tlačítko **Zaplatit QR kódem**. Poznámka „Peníze jdou přímo řemeslníkovi. MegaJob je nedrží." |

### 6.5 Obrazovky koordinátora (kategorie `koordinator`)

| ID | Popisek | Obsah shora dolů |
|---|---|---|
| `a1-dnes` | Dnes napříč zakázkami | „Dnes · 4 zakázky". Karta „Vinohrady · koupelna: Petr N. na místě od 7:42". Karta „Žižkov · kuchyň: čeká se na dodávku linky". Karta s upozorněním „Karlín · byt 2+kk: šichta bez příchodu 20 min". Karta „Vršovice · podlahy: hotovo 80 %". Spodní lišta: Dnes · Zakázky · Síť · Upozornění (1). |
| `a2-osnova` | Osnova zakázky | Nahoře „Verze 3 · schválena". Strom vrstev s odsazenými kroky. Mezi dvěma vrstvami tlačítko „+ Vložit krok". U vrstvy „Bourání" štítek „předáno partě". Značky druhů kroků: prohlídka, dodávka, souhlas, pauza. |
| `a3-sit` | Moje síť | Čipy řemesel jako filtr. Seznam řemeslníků: jméno, řemeslo, pruh sedmi dnů (volno, obsazeno, šrafovaně „obsazeno jinde"). U jednoho značka soukromé poznámky. Tlačítko **Pozvat SMS**. |
| `a4-burza` | Burza kapacit | „Hledám: obkladač · Po–Pá · Žižkov". Přepínač „Topovat" a u poptávky odznak „Topováno". Tři karty řemeslníků z cizí sítě: hodnocení, dojezd, „volno Po–Pá". Poznámka „Pořadí řemeslníků se koupit nedá". |

Do `wireframes.tsv` jdou řádky v pořadí kapitol 6.2–6.5: `id`, `board` nebo `screen`, kategorie, pořadí, popisek.

## 7. Panel na `/business` (krok 7)

Až po schválení textu (STOP 3). Stejná stavba jako panely `#reality` a `#gastro` v `pages/business.html`.

| Část | Text |
|---|---|
| Kotva a čip | `#rekonstrukce` · „Rekonstrukce" |
| Nadpis | Rekonstrukce bez obvolávání |
| Pro koho | Koordinátoři rekonstrukcí: architekti a designéři s realizací, stavbyvedoucí, správci bytů |
| Co řeší | Kdo kdy přijde, jestli na stavbě někdo je, co odpovědět zákazníkovi, kde je materiál a co s plánem, když se něco posune |
| Co dostanete | Osnovu zakázky, šichty s potvrzením, deník s fotkami, ověřenou přítomnost bez sledování, přístup pro zákazníka |
| Na rovinu | Aplikace zatím neexistuje. Hledám tři koordinátory, se kterými první verzi postavím na jejich skutečných zakázkách. Úřední stavební deník nenahrazuje. |
| Cena | Pilot zdarma. Potom základ zdarma a placené doplňky. |
| První krok | Půlhodinový hovor o tom, jak zakázky řídíte dnes |
| Tlačítko | „Napsat kvůli pilotu" → `mailto:__EMAIL__` |
| Obrázky | `visuals/megajob/koordinator/a1-dnes.webp`, `a2-osnova.webp`, `visuals/megajob/zakaznik/c4-dnes.webp`, s popiskem „návrh obrazovky" |

Povinné k tomu: upravit všech 13 překladů, u každého spustit `scripts/check-page-translation.py`, doplnit službu do JSON-LD (bez ceny, nebo s cenou 0 podle toho, jak to mají ostatní panely) a spustit `make og`. E-mail nikde nepsat celý.

## 8. Akceptační kritéria

- **W1** `make build` skončí bez varování o ikoně a bez nových varování o chybějících obrázcích.
- **W2** `megajob.html` má sekce Ke stažení („Buildy brzy k dispozici"), Vizuály, Screenshoty („Zatím bez screenshotů" u obou), odkaz „Jak to funguje" a Popis se sekcí Stav.
- **W3** Na stránce není žádný odznak obchodu ani odkaz ke stažení.
- **W4** Ukázka ve Vizuálech je tok `t1-prehled` a věta nad ní říká, že jde o návrhy.
- **W5** `megajob-visuals.html` má čtyři kategorie a 24 obrázků; obrazovky nejsou oříznuté.
- **W6** Každý z 24 obrázků má pruh „NÁVRH · MegaJob · olin.now".
- **W7** `megajob-features.html` má deset sekcí podle kap. 4.2 a všechny obrázky se načtou.
- **W8** Klepnutí na obrazovku v pásu otevře lightbox.
- **W9** Při šířce 390 px se nic nerozbije: pásy se posouvají do strany, toky se vejdou na šířku.
- **W10** V textech není žádná částka kromě smyšlených částek uvnitř návrhů, žádná recenze, žádný počet uživatelů.
- **W11** Složka `apps/megajob` má dohromady do 3 MB.
- **W12** Ostatní stránky webu se nezměnily (porovnej `dist/` před a po, mimo soubory `megajob*`, `index*`, `sitemap.xml` a `store.css`).
- **W13** Po kroku 6: `megajob.en.html` a `megajob-features.en.html` existují; anglická stránka říká, že návrhy obrazovek jsou v češtině.

## 9. Otevřené otázky pro Ol1na

- **STOP 1 — Ikona.** Prozatímní ikonu udělá Opus (písmeno M na jednobarevném podkladu). Finální vybereš ty obvyklým způsobem.
- **STOP 2 — Název.** Před sloučením ověřit, že „MegaJob" nekoliduje s cizí ochrannou známkou, a zajistit doménu. Zběžné hledání žádnou zjevnou českou kolizi neukázalo, rejstříky ochranných známek ani domény jsem nekontroloval.
- **STOP 3 — Panel na `/business`.** Schválit text z kap. 7 a nabídku „pilot zdarma".
- **STOP 4 — Jazyky.** Teď čeština a angličtina. Dalších 43 jazyků hned, nebo až bude co ukázat?
- **STOP 5 — Kde mají návrhy bydlet.** Teď v repu webu. Až vznikne repo MegaJob, přesunout zdroje tam a do webu je jen vyvážet, jako to dělá Ol1n Pass?
