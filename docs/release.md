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
Build pro testery má tag s příponou: `v0.1.0-alpha.1`, další `-alpha.2`. Skill `release-flutter`: tag na `main`
→ oba workflow → TestFlight (interní skupina `Alfa`) a Firebase (skupina `alfa`). Verzi buildu bere workflow
z tagu (číslo před příponou); drž ji shodnou s `version` v `apps/mobile/pubspec.yaml`. Čistý tag `v0.1.0`
je až vydání do obchodu a čeká na Olinovo „vydej do obchodu“.

Před tagem: `distctl doctor megajob --path <čistý checkout main>`. Bez `--path` čte rozpracovaný strom.

Stav 31. 12. 2026: první tag `v0.1.0-alpha.1` na `main` s přihlášením e-mailem a jménem člověka.
iOS build 0.1.0 (5) je nahraný v TestFlightu pro interní skupinu `Alfa`, Android build 0.1.0 (3) rozeslaný
přes Firebase skupině `alfa`. GitHub Release je označený jako prerelease. Další build pro testery je
`v0.1.0-alpha.2`.

Hostovaný runner `xcode-27` někdy iOS job nepřevezme: běh po 15 minutách skončí chybou
„The job was not acquired by Runner of type hosted“. Stačí `gh run rerun <běh> --failed`; číslo buildu
se tím nemění. Když se to opakuje, jde iOS build přesunout na vlastní runner (Distribution,
`docs/ci-pasti.md`, Self-hosted iOS runner).

## Demo účet pro Beta App Review
Lidé z pilotu nejsou v našem vývojářském účtu, proto dostanou appku přes **externí skupinu TestFlightu**.
První build pro externí skupinu čeká na Beta App Review (obvykle den, počítej s několika). Skupinu a odeslání
do recenze nastavuje Distribution; tady je, co musí recenzent dostat, aby se do appky vůbec dostal.

Appka je jen na pozvání a lidé z pilotu se přihlašují e-mailem a kódem, který jim na něj přijde.
Recenzent pozvánku ani schránku nemá, proto dostane **testovací číslo s pevným kódem** z `TEST_LOGINS`
na serveru (`docs/deploy.md`, Testovací čísla): bez SMS, bez e-mailu a bez pozvánky.
Číslo ani kód do repa nepatří: žijí v `.env` na NAS a v App Store Connect.

1. **Účet:** 2. číslo z `TEST_LOGINS`, v demu obkladač Petr Novák (`docs/demo.md`). Má nabídky, potvrzené
   i hotové šichty, takže recenzent vidí Dnes, Kalendář, detail šichty i Já. Vyhraď ho recenzi a nedávej
   ho nikomu z pilotu; ostrá data na něm nejsou.
2. **Data:** před odesláním buildu do recenze pusť `docker compose run --rm api demo` a opakuj ho, dokud
   recenze běží, aspoň jednou týdně: šichty dema sahají osm pracovních dnů dopředu, potom je Dnes prázdné.
3. **App Store Connect → TestFlight → Test Information → Beta App Review Information:** zaškrtni
   Sign-in required. Do User Name napiš testovací číslo v mezinárodním tvaru, do Password jeho šestimístný kód.
   Kontakt: `business@olin.now`.
4. **Review Notes** (anglicky, zkopíruj a nech beze změny):

   ```
   MegaJob is invitation-only: a renovation coordinator invites craftsmen and customers by e-mail.
   There is no sign-up screen. To sign in, type the phone number from the User Name field into
   "E-mail or phone", tap "Send code" and enter the 6-digit code from the Password field. No message
   is sent to this demo number and no invitation is needed; the code is fixed. The account is a craftsman
   in a made-up bathroom renovation with offered, confirmed and finished shifts. Location is read only when
   the craftsman taps "I'm on site" or "Leaving" on a shift, the coordinates are checked against the site
   radius and are not stored. Camera and microphone are used only for diary photos and voice notes of
   a shift. Arrival at the demo site cannot be verified from your location; the app then says the arrival
   is outside the site, which is the expected result.
   ```
5. **What to Test** (cs i en): přihlášení, Beru/Nemůžu u nabídky, Jsem na místě a fotky u dnešní šichty, Já → Vaše jméno.
6. Když recenzent napíše, že se nepřihlásil: ověř v logu API po startu řádek `test logins enabled`
   a že `demo` proběhlo; kód v logu není a být nemá.

Do App Store (ostré vydání) platí tentýž účet v App Review Information; to je až po „vydej do obchodu“.

## Stránky
`docs/index.html`, `privacy.html`, `support.html` jdou na GitHub Pages z `main /docs`
(`docs/.nojekyll`, protože `docs/` má i Markdown). Zásady soukromí popisují build, který jde k testerům.
Před buildem s polohou (1.6) nebo fotkami (1.7) je uprav.
