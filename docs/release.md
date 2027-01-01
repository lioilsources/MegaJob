# Vydání appky řemeslníka (`apps/mobile`)

Pipeline je z Distribution (golden Kiran): `.github/workflows/release-ios.yml` (TestFlight) a
`release-android.yml` (Firebase App Distribution, skupina `alfa`, plus GitHub Release). Spouští je tag `v*`
nebo ruční spuštění. CI appky běží v `ci.yml` jako job `mobile`. Repo má vlastní `ci.yml` s Go a konzolí,
proto golden `ci.yml` záměrně nepoužívá.

Identita: bundle id / `applicationId` `com.ol1n.megajob`. App Group ani rozšíření appka nemá.

## Odchylka od golden: adresa API
Release build potřebuje `--dart-define=API_URL=https://…`. Bez ní appka nenastartuje. Workflow ji bere
z proměnné repa `API_URL` (Settings → Variables, ne secret) a bez https adresy skončí chybou dřív,
než začne build. Proměnnou nastav, až poběží veřejné API:

```
gh variable set API_URL --repo lioilsources/MegaJob --body "https://<adresa API>"
```

## Ruční kroky v účtech (jednou)
1. **Apple Developer:** App ID `com.ol1n.megajob` bez zvláštních schopností (push přijde později s notifikacemi).
   App Store distribuční profil pro tento App ID. Ulož ho do `Distribution/Apple/MegaJob/`.
2. **App Store Connect:** nová appka, bundle `com.ol1n.megajob`, název MegaJob, SKU `megajob`.
   Privacy Policy URL `https://lioilsources.github.io/MegaJob/privacy.html`, Support URL
   `https://lioilsources.github.io/MegaJob/support.html`, Marketing URL `https://olin.now/megajob`.
   TestFlight: interní skupina testerů. Pro externí testery vyplň přihlašovací údaje pro recenzi, viz
   Demo účet pro Beta App Review.
3. **Android:** upload keystore do `Distribution/Android/MegaJob/upload-keystore.jks`.
4. **Firebase:** Android appka `com.ol1n.megajob` v druhém projektu pro distribuci (první je plný),
   skupina testerů `alfa`. Jméno skupiny je malými písmeny: s `Alfa` se build nahraje, ale testerům nepřijde e-mail.
5. **Secrets:** `Distribution/scripts/setup-gh-secrets.sh --repo lioilsources/MegaJob --app MegaJob`.
   Nastaví `IOS_*`, `APP_STORE_CONNECT_*`, `ANDROID_*` a `FIREBASE_*`.
6. **Proměnná `API_URL`**, viz výše.

## Vydání
Build pro testery má tag s příponou: `v0.1.0-alpha.2`, další `-alpha.3`. Skill `release-flutter`: tag na `main`
→ oba workflow → TestFlight (interní skupina `Alfa`) a Firebase (skupina `alfa`). Verzi buildu bere workflow
z tagu (číslo před příponou); drž ji shodnou s `version` v `apps/mobile/pubspec.yaml`. Čistý tag `v0.1.0`
je až vydání do obchodu a čeká na Olinovo „vydej do obchodu“.

Před tagem: `distctl doctor megajob --path <čistý checkout main>`. Bez `--path` čte rozpracovaný strom.

Stav 1. 1. 2027: tag `v0.1.0-alpha.2` na `main`. Appka se ptá jen na e-mail („E-mail“, „Kód z e-mailu“).
iOS build 0.1.0 (6) je nahraný v TestFlightu pro interní skupinu `Alfa`, Android build 0.1.0 (4) rozeslaný
přes Firebase skupině `alfa`. GitHub Release je označený jako prerelease. Předchozí `v0.1.0-alpha.1`
(iOS 0.1.0 (5), Android 0.1.0 (3)) má ještě popisky „E-mail nebo telefon“ a „Kód ze zprávy“.
Další build pro testery je `v0.1.0-alpha.3`.

Hostovaný runner `xcode-27` někdy iOS job nepřevezme: běh po 15 minutách skončí chybou
„The job was not acquired by Runner of type hosted“. Stačí `gh run rerun <běh> --failed`; číslo buildu
se tím nemění. Když se to opakuje, jde iOS build přesunout na vlastní runner (Distribution,
`docs/ci-pasti.md`, Self-hosted iOS runner).

## Demo účet pro Beta App Review
Lidé z pilotu nejsou v našem vývojářském účtu, proto dostanou appku přes **externí skupinu TestFlightu**.
První build pro externí skupinu čeká na Beta App Review (obvykle den, počítej s několika). Skupinu
a odeslání do recenze dělá Distribution (`distctl beta group`, `distctl beta review`); texty bere
ze `store/beta.json` v tomhle repu.

Appka je jen na pozvání a lidé z pilotu se přihlašují e-mailem a kódem, který jim na něj přijde.
Recenzent pozvánku ani schránku nemá, proto dostane **testovací přihlášení**: adresu na `example.com`
s pevným kódem z `TEST_LOGINS` na serveru (`docs/deploy.md`, Testovací přihlášení). Adresa nikomu
nepatří a nic se na ni neposílá. Adresa ani kód do repa nepatří: žijí v `.env` na NAS a ve formuláři recenze.

1. **Účet:** 2. přihlášení z `TEST_LOGINS`, v demu obkladač Petr Novák (`docs/demo.md`). Má nabídky,
   potvrzené i hotové šichty, takže recenzent vidí Dnes, Kalendář, detail šichty i Já. Vyhraď ho recenzi
   a nedávej ho nikomu z pilotu; ostrá data na něm nejsou.
2. **Založení:** `make test-logins NAS=<nas>` z Macu. Naplní `TEST_LOGINS`, restartuje api a worker
   a pustí `demo`. Adresy ani kódy nevypíše.
3. **Údaje do formuláře:** `make test-login NAS=<nas>` ukáže adresu a kód jen na terminálu a po Enteru
   je smaže. `distctl beta review megajob --apply` se na ně zeptá (heslo bez zobrazení); jinak je zadej
   v App Store Connect → TestFlight → Test Information → Beta App Review Information: Sign-in required,
   User Name = adresa, Password = kód. Kontaktní údaje recenze doplní `distctl` z privátních poznámek
   Distribution; do repa nepatří.
4. **Texty:** `store/beta.json`: Review Notes (jak se recenzent přihlásí, k čemu je poloha, fotoaparát
   a mikrofon), Beta App Description a What to Test anglicky a česky. Přihlášení, kontakt ani telefon
   v souboru nejsou. Kontrola nanečisto: `distctl beta review megajob --path <checkout>`.
   Review Notes jmenují popisky appky („E-mail“, „Send code“, „Code from the e-mail“, „Sign in“):
   ty má build od `v0.1.0-alpha.2`. Starší build do recenze neposílej.
5. **Data:** dokud recenze běží, pusť aspoň jednou týdně `make test-logins NAS=<nas>` nebo na NAS
   `docker compose run --rm api demo`: šichty dema sahají osm pracovních dnů dopředu, potom je Dnes
   prázdné. Kódy se tím nemění.
6. Když recenzent napíše, že se nepřihlásil: ověř v logu API po startu řádek `test logins enabled`
   a že `demo` proběhlo; kód v logu není a být nemá.
7. **Po recenzi:** `make test-logins-rotate NAS=<nas>` vymění kódy a odhlásí zařízení recenzenta;
   `make test-logins-off NAS=<nas>` testovací přihlášení vypne úplně. Před další recenzí (i ostrou)
   zadej do formuláře nový kód.

Do App Store (ostré vydání) platí tentýž účet v App Review Information; to je až po „vydej do obchodu“.

## Stránky
`docs/index.html`, `privacy.html`, `support.html` jdou na GitHub Pages z `main /docs`
(`docs/.nojekyll`, protože `docs/` má i Markdown). Zásady soukromí popisují build, který jde k testerům.
Před buildem s polohou (1.6) nebo fotkami (1.7) je uprav.

Zásady (česky i anglicky v jednom souboru) jsou psané podle kódu k 1. 1. 2027 a neslibují nic, co kód
nedělá: žádné lhůty mazání kromě záloh, žádné právní základy. Uprav je ve stejném PR, který změní:
- co se ukládá nebo co appka čte (nový osobní údaj, telemetrie, analytika, další oprávnění);
- komu API údaje vrací (koordinátor, zákazník, řemeslník, export, PDF);
- kam údaje odcházejí (přepis hlasu přes `TRANSCRIBE_URL`, jiný způsob odesílání zpráv, jiná cesta provozu);
- lhůty (kód, pozvánka, přihlášení, `BACKUP_KEEP_DAYS`) nebo mazání účtu.

Zásady dnes přiznávají dvě věci, které stojí za opravu v kódu: fotka se ukládá i s údaji, které do ní
zapsal fotoaparát telefonu (na Androidu případně i poloha), a účet nejde smazat v appce. Až se to změní,
oprav i text. Datum „Platné od“ měň s každou věcnou změnou.
