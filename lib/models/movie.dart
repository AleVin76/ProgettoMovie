/// Model (MVVM): rappresenta un film, cioè una riga della tabella `movies`.
class Movie {
  final int? id; // null finché il film non è salvato nel DB
  final String title;
  final int duration; // minuti
  final String plot;
  final int year;

  const Movie({
    this.id,
    required this.title,
    required this.duration,
    required this.plot,
    required this.year,
  });

  /// Converte l'oggetto in una mappa colonna -> valore per sqflite.
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'duration': duration,
        'plot': plot,
        'year': year,
      };

  /// Crea un Movie a partire da una riga letta dal DB.
  factory Movie.fromMap(Map<String, Object?> map) => Movie(
        id: map['id'] as int?,
        title: map['title'] as String,
        duration: map['duration'] as int,
        plot: map['plot'] as String,
        year: map['year'] as int,
      );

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
