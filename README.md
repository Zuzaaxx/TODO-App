# TODO App (Flutter + Firebase)

Prosta aplikacja TODO napisana we Flutterze z wykorzystaniem Cloud Firestore.

## Funkcje

- dodawanie, edycja i usuwanie zadan,
- oznaczanie zadan jako ukonczone,
- filtrowanie (wszystkie/aktywne/ukonczone),
- sortowanie po dacie i priorytecie,
- widok statystyk zadan,
- widok kalendarza z zadaniami wg terminu.

## Technologie

- Flutter
- Firebase Core
- Cloud Firestore
- table_calendar
- intl

## Szybki start

1. Zainstaluj Flutter SDK i uruchom `flutter doctor`.
2. Skonfiguruj Firebase dla projektu (Android/iOS/Web), jesli jeszcze nie jest skonfigurowany.
3. Pobierz zaleznosci:

	```bash
	flutter pub get
	```

4. Uruchom aplikacje:

	```bash
	flutter run
	```

## Uwagi

- Dane zadan sa zapisywane w kolekcji `tasks` w Cloud Firestore.
- Konfiguracja Firebase jest ladowana z pliku `lib/firebase_options.dart`.
