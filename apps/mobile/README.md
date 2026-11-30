# MegaJob – appka řemeslníka

Flutter appka (iOS, Android), bundle id `com.ol1n.megajob`. Přírůstek 1.5b:

- R01 přihlášení telefonem a SMS kódem,
- R02 Dnes: šichty všech koordinátorů v jednom seznamu, nabídky nahoře,
- R03 detail šichty: Beru, Nemůžu, Uvolnit (u potvrzené šichty s důvodem), čas zámku,
- R08 kalendář po týdnech,
- R10 soukromí: co koordinátoři vidí z jiné práce.

Check-in, fotky, zápis a fronta odeslání přijdou v 1.6–1.8.

```
flutter pub get
flutter run --dart-define=API_URL=http://localhost:8080   # debug bez API_URL míří na localhost
flutter analyze && flutter test
```

Texty jsou v `lib/l10n/app_{cs,uk,en}.arb`, po změně spusť `flutter gen-l10n`. API klient je generovaný z kontraktu (`packages/contracts/dart`), needituj ho.
