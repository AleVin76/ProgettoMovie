import 'package:flutter/material.dart';
import 'package:moviesqlitemvvm/viewmodels/auth_view_model.dart';
import 'package:moviesqlitemvvm/viewmodels/movie_view_model.dart';
import 'package:moviesqlitemvvm/views/auth/login_view.dart';
import 'package:moviesqlitemvvm/views/components/movie_form_dialog.dart';
import 'package:moviesqlitemvvm/views/components/movie_list_widget.dart';
import 'package:moviesqlitemvvm/views/widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieViewModel>().fecthMovies();
    });
    return Scaffold(
      appBar: AppBar(
        title: Text("Collezione Film"),
        centerTitle: true,
        actions: [
          IconButton(onPressed: ()async{
            await vm.logout();
            if (context.mounted) {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=> LoginView()));
            }
          }, icon: const Icon(Icons.logout))
        ],
      ),
      body: Consumer<MovieViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.movies.isEmpty) {
            return const Center(
              child: Text(
                "Non hai inserito alcun film",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24),
              ),
            );
          }

          return MovieListWidget();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (){
          showDialog(context: context,
          builder: (_) => MovieFormDialog());
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 0),
    );
  }
}
