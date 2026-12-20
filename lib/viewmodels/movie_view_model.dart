import 'package:flutter/foundation.dart';

import '../models/movie.dart';
import '../services/database_service.dart';

/// ViewModel (MVVM): gestisce lo stato dell'applicazione e fornisce i dati
/// alla vista. Le View lo ascoltano tramite Provider (ChangeNotifier).
class MovieViewModel extends ChangeNotifier {
  MovieViewModel({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  final DatabaseService _db;

  List<Movie> _movies = [];
  bool _isLoading = false;
  String? _error;

  List<Movie> get movies => List.unmodifiable(_movies);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMovies() => _run(() async {
        _movies = await _db.getMovies();
      });

  Future<void> addMovie(Movie movie) => _run(() async {
        await _db.insertMovie(movie);
        _movies = await _db.getMovies();
      });

  Future<void> updateMovie(Movie movie) => _run(() async {
        await _db.updateMovie(movie);
        _movies = await _db.getMovies();
      });

  Future<void> deleteMovie(int id) => _run(() async {
        await _db.deleteMovie(id);
        _movies.removeWhere((m) => m.id == id);
      });

  /// Esegue un'operazione aggiornando loading/error e notificando la UI.
  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
