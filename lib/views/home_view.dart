import 'package:flutter/material.dart';
import 'package:moviesqlitemvvm/viewmodels/auth_view_model.dart';
import 'package:moviesqlitemvvm/viewmodels/book_view_model.dart';
import 'package:moviesqlitemvvm/views/add_book_view.dart';
import 'package:moviesqlitemvvm/views/auth/login_view.dart';
import 'package:moviesqlitemvvm/views/book_detail_view.dart';
import 'package:moviesqlitemvvm/views/widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    // differenza dal video: carica la lista dei libri all'apertura della home
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookViewModel>().loadAllBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Home View"),
        actions: [
          IconButton(
            onPressed: () async {
              await vm.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginView()),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (context)=> AddBookView()));
                  // differenza dal video: ricarica i libri (con le immagini) al ritorno dal form
                  if (context.mounted) {
                    context.read<BookViewModel>().loadAllBooks();
                  }
                },
                child: Text("aggiungi un libro"),
              ),
            ),
          ),
          // differenza dal video: lista dei libri che apre il dettaglio
          Expanded(
            child: Consumer<BookViewModel>(
              builder: (context, bookVm, child) {
                if (bookVm.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (bookVm.books.isEmpty) {
                  return const Center(child: Text("Nessun libro inserito"));
                }
                return ListView.builder(
                  itemCount: bookVm.books.length,
                  itemBuilder: (context, index) {
                    final book = bookVm.books[index];
                    final images = book.images ?? [];
                    return ListTile(
                      leading: images.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(images.first.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                            )
                          : const Icon(Icons.book),
                      title: Text(book.title),
                      subtitle: Text(book.author),
                      trailing: Text("${book.rating}/5"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BookDetailView(book: book)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 0),
    );
  }
}
