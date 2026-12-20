import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'viewmodels/movie_view_model.dart';
import 'views/movie_list_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // sqflite funziona nativamente su Android/iOS/macOS.
  // Su Windows e Linux serve l'implementazione FFI.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider: rende il ViewModel disponibile a tutto l'albero dei widget.
    return ChangeNotifierProvider(
      create: (_) => MovieViewModel()..loadMovies(),
      child: MaterialApp(
        title: 'Movie SQLite MVVM',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
        home: const MovieListView(),
      ),
    );
  }
}
