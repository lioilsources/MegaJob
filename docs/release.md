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
   TestFlight: interní skupina testerů. Pro externí testery vyplň přihlašovací údaje pro recenzi (testovací
   telefon a kód), protože appka je jen na pozvání.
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

Stav 18. 12. 2026: iOS build 0.1.0 je v TestFlightu (ruční spuštění workflow 10. a 18. 12.). Android build
k testerům ještě nešel: chybí Firebase appka z kroku 4 a secret `FIREBASE_ANDROID_APP_ID`. Tag zatím žádný.

## Stránky
`docs/index.html`, `privacy.html`, `support.html` jdou na GitHub Pages z `main /docs`
(`docs/.nojekyll`, protože `docs/` má i Markdown). Zásady soukromí popisují build, který jde k testerům.
Před buildem s polohou (1.6) nebo fotkami (1.7) je uprav.
