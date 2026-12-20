# moviesqlitemvvm

Progetto Movie — Modulo 04 *Flutter-Database*: SQLite con architettura MVVM e Provider.

# SQLite
È un DB **embedded** ed è **relazionale**.
- Non richiede un processo server dedicato esterno all'applicazione.

## Caratteristiche
- serverless
- embedded
- leggero
- transazionale: supporta le transazioni ACID -> garantisce l'integrità dei dati
- SQL standard

## Integrazione in una app
- dobbiamo integrare il pacchetto `sqflite`

## Vantaggi
- offline data store
- prestazioni
- semplice
- portabilità

# Consiglio
Pianificare precedentemente la struttura del database per garantire prestazioni ottimali.

# Database
La base di dati che conterrà i nostri film.

## Tabella `movies`
| colonna    | tipo Dart | tipo SQLite                         |
|------------|-----------|-------------------------------------|
| `id`       | `int?`    | INTEGER PRIMARY KEY AUTOINCREMENT   |
| `title`    | `String`  | TEXT NOT NULL                       |
| `duration` | `int`     | INTEGER NOT NULL (minuti)           |
| `plot`     | `String`  | TEXT NOT NULL                       |
| `year`     | `int`     | INTEGER NOT NULL                    |

# Modello `Movie` (video 02)
File `lib/models/movie.dart`: attributi `final` (`title`, `duration`, `plot`, `year`) + costruttore con parametri `required`.

Non possiamo inserire direttamente oggetti Dart in una tabella SQL, quindi servono due metodi di conversione:

| metodo | direzione | quando |
|--------|-----------|--------|
| `Map<String, dynamic> toMap()` | oggetto Dart → map | salvataggio (`insert` / `update`) |
| `factory Movie.fromMap(Map<String, dynamic> map)` | map → oggetto Dart | lettura (`query` restituisce una lista di map) |

```dart
Map<String, dynamic> toMap() {
  return {'title': title, 'duration': duration, 'plot': plot, 'year': year};
}

factory Movie.fromMap(Map<String, dynamic> map) {
  return Movie(
    title: map['title'],
    duration: map['duration'],
    plot: map['plot'],
    year: map['year'],
  );
}
```
> Nel progetto il modello ha anche `id` (chiave primaria, `null` prima dell'insert) e `copyWith`, necessari per modifica ed eliminazione.

# Architettura Model View ViewModel
- **Model** -> `class Movie` (`lib/models/movie.dart`)
- **View** -> ad esempio la schermata per l'elenco dei film (`lib/views/`)
- **ViewModel** -> `MovieViewModel` si occupa di gestire lo stato dell'applicazione e fornire i dati alla vista (`lib/viewmodels/`)
- **Service** -> `DatabaseService`, accesso a SQLite (`lib/services/`)

Per lo state management si usa il pacchetto **Provider** (`ChangeNotifierProvider` + `context.watch/read`).

```
lib/
├── main.dart                       # ChangeNotifierProvider + MaterialApp
├── models/movie.dart               # Model + toMap/fromMap
├── services/database_service.dart  # apertura DB, CREATE TABLE, CRUD
├── viewmodels/movie_view_model.dart# stato (lista, loading, errore)
└── views/
    ├── movie_list_view.dart        # elenco, elimina, pull-to-refresh
    └── movie_form_view.dart        # crea / modifica film
```

# Pacchetti
```
flutter pub add sqflite
flutter pub add path_provider
flutter pub add provider
flutter pub add path
flutter pub add sqflite_common_ffi   # solo per eseguire su Windows/Linux desktop
flutter pub outdated
flutter pub upgrade --major-versions
```

# Avvio
```
flutter run            # emulatore Android / simulatore iOS
flutter run -d windows # desktop (usa sqflite_common_ffi)
```
