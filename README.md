# Sharecook

> Teamprojekt im Modul XD-Praktikum (WS 2025/26) an der THM (Technische Hochschule Mittelhessen).

## Inhalt
1. [Einleitung](#einleitung)
2. [Team und mein Beitrag](#team-und-mein-beitrag)
3. [Projekt starten](#projekt-starten)
4. [Technische Umsetzung](#technische-umsetzung)
5. [Systemarchitektur](#systemarchitektur)
6. [Erfüllte Anforderungen & ToDo](#erfüllte-anforderungen--todo)

## Einleitung
Sharecook ist eine Multi-Platform Application zum Anschauen und Teilen von Kochrezepten. Benutzer können als Gäste Rezepte browsen und ein Account anlegen, um eigene Inhalte zu veröffentlichen. Zusätzlich können sich registrierte Benutzer Rezepte auf eine Merkliste und/oder einen Wochenplan hinzufügen. Des Weiteren lassen sich aus Rezepten automatisch Einkaufslisten erstellen lassen.

## Team und mein Beitrag
Entwickelt von [Julian Dauenhauer](https://github.com/WubWubWeb), [Karina Ovsiannikova](https://github.com/karinaovs) und [Pierre Simon Oyono Essam](https://github.com/psoe811). Shay Brezski hat in der Anfangsphase mitgewirkt.

Mein Beitrag (Pierre Simon Oyono Essam):
- **Startseite:** Hero-Bereich, Rezept-Karussell, beliebte Kategorien und neueste Rezepte
- **Suche:** Suchleiste in der Navigation mit Live-Vorschlägen und Ergebnisseite
- **Rezeptseite:** Filter, Kategorien und Pagination
- **Responsive Layout:** Navigation und Footer für Desktop und Mobile
- **Dokumentation:** DartDoc-Kommentare für Startseite, Rezeptseite, Suche, Filter und Footer

## Projekt starten
**Voraussetzungen:** Flutter 3.38 (Dart 3.10), Chrome für die Web-Version und ein eigenes [Supabase](https://supabase.com)-Projekt

### Supabase-Zugangsdaten eintragen
Die App nutzt Supabase als Backend. Die Zugangsdaten sind **nicht** im Repository enthalten und müssen beim Start übergeben werden. Du findest sie in deinem Supabase-Projekt unter *Project Settings → API*:

- `SUPABASE_URL`: die Project URL, z. B. `https://<dein-projekt>.supabase.co`
- `SUPABASE_ANON_KEY`: der öffentliche **anon**-Key (niemals den `service_role`-Key verwenden)

Ohne diese Werte bricht die App beim Start mit einem Hinweis ab.

### Starten

```bash
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=https://<dein-projekt>.supabase.co --dart-define=SUPABASE_ANON_KEY=<dein-anon-key>
```

Andere Plattformen lassen sich mit `flutter devices` anzeigen und über `-d <gerät>` starten.

> **Hinweis:** Die Datenbanktabellen und Storage-Buckets (z. B. `categories`, `category-headers`, `website-assets`) müssen im eigenen Supabase-Projekt angelegt sein. Bilder werden aktuell noch über die URL des ursprünglichen Projekts geladen.

### Tests ausführen

```bash
flutter test
```

## Technische Umsetzung
### Flutter 3.38.3
### Dart 3.10.1

### Verwendete Bibliotheken:
#### Allgemein
- cupertino_icons: ^1.0.8
- http: ^1.6.0 (u. a. für die OpenFoodFacts-API)
- uuid: ^4.5.2
- collection: ^1.19.1

#### Database & Backend
- supabase_flutter: ^2.10.3

#### State Management
- flutter_riverpod: ^3.0.3
- riverpod: ^3.0.3

#### Data & Serialization
- json_annotation: ^4.8.1

#### UI & Navigation
- share_plus: ^12.0.1
- flutter_rating_bar: ^4.0.1
- image_picker: ^1.2.1
- flutter_svg: ^2.2.3
- intl: ^0.20.2

## Systemarchitektur
### Backend - Supabase
Supabase bildet in diesen Projekt das Backend. Es vereinfacht massiv User & Session management. Zudem kommt es out of the box mit einer eingerichteten Datenbank und einer exzellenten Web-Oberfläche zum Managen der einzelnen Komponenten.

### Frontend - Flutter
Das Frontend ist eine Flutter Application. Diverse Widgets verwenden die Datenbank, während Auth-Management primär über den mit Riverpod bereitgestellten Auth Provider.

### Zusätzlich - OpenFoodFacts
OpenFoodFacts ist eine Externe Datenbank welche Nährwerte zu einer gigantischen liste an Lebensmitteln hält. Es wird beim erstellen eines Rezeptes verwendet, um die Nährwerte zu berechnen.


## Erfüllte Anforderungen & ToDo
Anfangs wurden alle Anforderungen als User Stories auf einer Story Map festgehalten und es wurden ihnen Prioritäten zugewiesen von 1 (hoch) bis 3 (niedrig).
#### Priorität 1 (Must have)
Es wurden alle User Stories dieser Stufe vollständig implementiert:
- Registration
- Recipe search via search bar
- Save recipe feature & saved recipe page
- Get shopping list from recipe & shopping list page
- Recipe sharing feature
- Recipe rating feature
- Creating recipes
- Recipe details page
- Creating weekly plans
#### Priorität 2 (Good to have)
Es wurden folgende User Stories dieser Stufe implementiert:
- Login
- Edit saved recipes
- Delete saved recipe
- Edit created shopping list entries
- Changable portion amount of recipes
- Edit weekly plan entries

Es wurden folgende User Stories dieser Stufe nicht implementiert:
- Filter search by rating
- Edit own ratings
- ADMIN FEATURE: Edit all recipes 

#### Priorität 3 (Nice to have)
Es wurde folgende User Story dieser Stufe implementiert:
- Sort saved recipes

Es wurden folgende User Stories dieser Stufe nicht implementiert:
- Delete profile
- Filter search by ingredients
- Recipe search via ingredient
- Recipe trend page
- Get shopping list from weekly plan
- Automatic replacement of ingredients for shopping list
- Social media integration
- ADMIN FEATURE: Edit all ratings
- Uploading pictures for ratings
