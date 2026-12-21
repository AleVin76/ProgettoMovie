import 'package:flutter/material.dart';
import 'package:moviesqlitemvvm/core/supbase_client.dart';
import 'package:moviesqlitemvvm/viewmodels/movie_view_model.dart';
import 'package:moviesqlitemvvm/views/home_view.dart';
import 'package:provider/provider.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await SupbaseClientManager.init();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => MovieViewModel())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomeView(),
    );
  }
}
