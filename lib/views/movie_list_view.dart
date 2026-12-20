import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../viewmodels/movie_view_model.dart';
import 'movie_form_view.dart';

/// View (MVVM): schermata con l'elenco dei film.
class MovieListView extends StatelessWidget {
  const MovieListView({super.key});

  Future<void> _openForm(BuildContext context, [Movie? movie]) async {
    final vm = context.read<MovieViewModel>();
    final result = await Navigator.of(context).push<Movie>(
      MaterialPageRoute(builder: (_) => MovieFormView(movie: movie)),
    );
    if (result == null) return;
    result.id == null ? await vm.addMovie(result) : await vm.updateMovie(result);
  }

  Future<void> _confirmDelete(BuildContext context, Movie movie) async {
    final vm = context.read<MovieViewModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina film'),
        content: Text('Eliminare "${movie.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annulla')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Elimina')),
        ],
      ),
    );
    if (ok == true) await vm.deleteMovie(movie.id!);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MovieViewModel>();

    Widget body;
    if (vm.isLoading && vm.movies.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Errore: ${vm.error}', textAlign: TextAlign.center),
        ),
      );
    } else if (vm.movies.isEmpty) {
      body = const Center(child: Text('Nessun film. Aggiungine uno con +'));
    } else {
      body = RefreshIndicator(
        onRefresh: vm.loadMovies,
        child: ListView.separated(
          itemCount: vm.movies.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final movie = vm.movies[i];
            return ListTile(
              leading: CircleAvatar(child: Text(movie.title.characters.first.toUpperCase())),
              title: Text(movie.title),
              subtitle: Text(
                '${movie.year} · ${movie.duration} min\n${movie.plot}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              onTap: () => _openForm(context, movie),
              trailing: IconButton(
                tooltip: 'Elimina',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, movie),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('I miei film')),
      body: body,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Aggiungi film',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
