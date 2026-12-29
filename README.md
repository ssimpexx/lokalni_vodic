# Lokalni vodič

Flutter aplikacija za iskanje in rezervacijo lokalnih turističnih tur.

## Člana projekta

- Siniša Savić
- Marija Trpkova

## Funkcionalnosti

### Turist

- Registracija in prijava
- Iskanje tur po mestu in naslovu
- Filtriranje po kategoriji, ceni in datumu
- Pregled podrobnosti in prostih terminov
- Rezervacija mest s simuliranim plačilom
- Pregled in preklic prihodnjih rezervacij
- Ocenjevanje zaključenih tur

### Vodnik

- Objava in urejanje tur
- Dodajanje in urejanje terminov
- Določanje kapacitete
- Potrjevanje in zavračanje rezervacij
- Pregled ocen

## Lokalno shranjevanje

Podatki se shranjujejo lokalno s paketom shared_preferences.
Aplikacija za delovanje ne potrebuje povezave s Firebase.

Podatki so vezani na posamezno napravo oziroma brskalnik.
Plačilo je simulirano.

## Zagon

```bash
flutter pub get
flutter run -d chrome
```

## Android APK

```bash
flutter build apk --debug
```

APK se ustvari v mapi
`build/app/outputs/flutter-apk/app-debug.apk`.

## Dokumentacija

[Celotna funkcionalna specifikacija](docs/SPECIFIKACIJA.md)

Specifikacija vsebuje uporabniške zahteve, podatkovni model,
arhitekturo, skice zaslonov in scenarije preverjanja.