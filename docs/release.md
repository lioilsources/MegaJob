# Vydání appky řemeslníka (`apps/mobile`)

Pipeline je z Distribution (golden Kiran): `.github/workflows/release-ios.yml` (TestFlight) a
`release-android.yml` (Firebase App Distribution, skupina `Alfa`, plus GitHub Release). Spouští je tag `v*`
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
4. **Firebase:** Android appka `com.ol1n.megajob` v projektu pro distribuci, skupina testerů `Alfa`.
5. **Secrets:** `Distribution/scripts/setup-gh-secrets.sh --repo lioilsources/MegaJob --app MegaJob`.
   Nastaví `IOS_*`, `APP_STORE_CONNECT_*`, `ANDROID_*` a `FIREBASE_*`.
6. **Proměnná `API_URL`**, viz výše.

## Vydání
Skill `release-flutter`: tag `v0.1.0` na `main` → oba workflow → TestFlight a Firebase `Alfa`.

## Stránky
`docs/index.html`, `privacy.html`, `support.html` jdou na GitHub Pages z `main /docs`
(`docs/.nojekyll`, protože `docs/` má i Markdown). Zásady soukromí popisují build, který jde k testerům.
Před buildem s polohou (1.6) nebo fotkami (1.7) je uprav.
