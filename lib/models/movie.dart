/// Model (MVVM): rappresenta un film, cioè una riga della tabella `movies`.
///
/// Non possiamo inserire direttamente oggetti Dart in una tabella SQL:
/// - `toMap()`   converte l'oggetto Dart in una map  -> va in SQLite
/// - `fromMap()` converte la map letta da SQLite     -> oggetto Dart
class Movie {
  final int? id; // null finché il film non è salvato nel DB (AUTOINCREMENT)
  final String title;
  final int duration; // durata in minuti
  final String plot; // trama
  final int year; // anno di uscita

  const Movie({
    this.id,
    required this.title,
    required this.duration,
    required this.plot,
    required this.year,
  });

  //* metodo per convertire un oggetto dart in una map
  // SQLite non può memorizzare oggetti, ma può memorizzare mappe chiave -> valore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'duration': duration,
      'plot': plot,
      'year': year,
    };
  }

  //* metodo per recuperare una map e trasformarla in un oggetto dart
  // La query del database restituisce una map: la convertiamo in un Movie.
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      duration: map['duration'],
      plot: map['plot'],
      year: map['year'],
    );
  }

  /// Copia con alcuni campi modificati (usata in modifica / dopo l'insert).
  Movie copyWith({int? id, String? title, int? duration, String? plot, int? year}) =>
      Movie(
        id: id ?? this.id,
        title: title ?? this.title,
        duration: duration ?? this.duration,
        plot: plot ?? this.plot,
        year: year ?? this.year,
      );

  @override
  String toString() => 'Movie(id: $id, title: $title, year: $year)';
}
