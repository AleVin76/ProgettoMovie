import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/movie.dart';

/// Service: unico punto di accesso al database SQLite (singleton).
///
/// SQLite è embedded e serverless: il DB è un file nella cartella documenti
/// dell'app, individuata con `path_provider`.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'movies.db';
  static const _dbVersion = 1;
  static const table = 'movies';

  Database? _db;

  /// Apre il DB alla prima richiesta e poi riusa la stessa connessione.
  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, _dbName);
    return openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  /// Struttura del DB pianificata a priori: tabella dei film.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        title    TEXT    NOT NULL,
        duration INTEGER NOT NULL,
        plot     TEXT    NOT NULL,
        year     INTEGER NOT NULL
      )
    ''');

    // Dati iniziali inseriti in una transazione (ACID: tutto o niente).
    await db.transaction((txn) async {
      for (final m in _seed) {
        await txn.insert(table, m.toMap());
      }
    });
  }

  // ---------------- CRUD ----------------

  Future<List<Movie>> getMovies() async {
    final db = await database;
    final rows = await db.query(table, orderBy: 'title COLLATE NOCASE');
    return rows.map(Movie.fromMap).toList();
  }

  Future<Movie?> getMovie(int id) async {
    final db = await database;
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Movie.fromMap(rows.first);
  }

  /// Ritorna il film con l'id generato dal DB.
  Future<Movie> insertMovie(Movie movie) async {
    final db = await database;
    final id = await db.insert(table, movie.toMap()..remove('id'));
    return movie.copyWith(id: id);
  }

  Future<int> updateMovie(Movie movie) async {
    final db = await database;
    return db.update(table, movie.toMap(), where: 'id = ?', whereArgs: [movie.id]);
  }

  Future<int> deleteMovie(int id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  static const _seed = [
    Movie(
      title: 'Inception',
      duration: 148,
      plot: 'Un ladro che ruba segreti entrando nei sogni riceve un ultimo incarico.',
      year: 2010,
    ),
    Movie(
      title: 'Il Padrino',
      duration: 175,
      plot: 'La saga della famiglia Corleone e del passaggio di potere tra padre e figlio.',
      year: 1972,
    ),
    Movie(
      title: 'Interstellar',
      duration: 169,
      plot: 'Un gruppo di esploratori viaggia attraverso un wormhole per salvare l\'umanità.',
      year: 2014,
    ),
  ];
}
