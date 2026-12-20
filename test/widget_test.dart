import 'package:flutter_test/flutter_test.dart';
import 'package:moviesqlitemvvm/models/movie.dart';

void main() {
  test('Movie toMap/fromMap round-trip', () {
    const movie = Movie(id: 1, title: 'Matrix', duration: 136, plot: 'Neo.', year: 1999);
    final copy = Movie.fromMap(movie.toMap());
    expect(copy.id, 1);
    expect(copy.title, 'Matrix');
    expect(copy.duration, 136);
    expect(copy.plot, 'Neo.');
    expect(copy.year, 1999);
  });

  test('copyWith cambia solo i campi indicati', () {
    const movie = Movie(title: 'A', duration: 90, plot: 'p', year: 2000);
    final updated = movie.copyWith(id: 5, year: 2001);
    expect(updated.id, 5);
    expect(updated.year, 2001);
    expect(updated.title, 'A');
  });
}
