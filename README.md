# moviesqlitemvvm

Progetto Movie — Modulo 04 *Flutter-Database*: SQLite con architettura MVVM e Provider.

# SQLite
È un DB **embedded** ed è **relazionale**.
- Non richiede un processo server dedicato esterno all'applicazione.

## Caratteristiche
- serverless
- embedded
- leggero
- transazionale: supporta le transazioni ACID -> garantisce l'integrità dei dati
- SQL standard

## Integrazione in una app
- dobbiamo integrare il pacchetto `sqflite`

## Vantaggi
- offline data store
- prestazioni
- semplice
- portabilità

# Consiglio
Pianificare precedentemente la struttura del database per garantire prestazioni ottimali.

# Database
La base di dati che conterrà i nostri film.

## Tabella `movies`
| colonna    | tipo Dart | tipo SQLite                         |
|------------|-----------|-------------------------------------|
| `id`       | `int?`    | INTEGER PRIMARY KEY AUTOINCREMENT   |
| `title`    | `String`  | TEXT NOT NULL                       |
| `duration` | `int`     | INTEGER NOT NULL (minuti)           |
| `plot`     | `String`  | TEXT NOT NULL                       |
| `year`     | `int`     | INTEGER NOT NULL                    |

# Modello `Movie` (video 02)
File `lib/models/movie.dart`: attributi `final` + costruttore con parametri `required`.

Non possiamo inserire direttamente oggetti Dart in una tabella SQL, quindi servono due metodi:
- `toMap()` → converte un oggetto Dart in una map (va in SQLite)
- `factory Movie.fromMap(map)` → converte la map restituita dalla query in un oggetto Dart

# Service del database (video 03)
File `lib/services/movie_service.dart`, classe `DBService` (pattern **singleton**: una sola istanza del database).

- `get database` → restituisce il database, inizializzandolo con `_initDB()` se non esiste ancora
- `_initDB()` → percorso con `getApplicationDocumentsDirectory()` + `join(directory.path, 'movies.db')`, poi `openDatabase(path, version: 1, onCreate: _onCreate)`
- `_onCreate()` → esegue la query `CREATE TABLE movies(...)`
- `insertMovie(Movie)` → `Future<int>`: id del nuovo film
- `getAllMovies()` → `Future<List<Movie>>`: tutti i film (`query` + `fromMap`)
- `deleteMovie(int id)` → `Future<int>`: numero di righe cancellate
- `updateMovie(Movie)` → `Future<int>`: numero di righe aggiornate

Nel modello è stato aggiunto `final int? id` (nullable: lo assegna il database con AUTOINCREMENT); `toMap()` inserisce `id` solo se non è `null`, `fromMap()` lo legge.

# ViewModel (video 04)
File `lib/viewmodels/movie_view_model.dart`, classe `MovieViewModel extends ChangeNotifier`: gestisce lo stato e notifica la vista con `notifyListeners()`.

- `_dbService` → istanza di `DBService` (il ViewModel chiama solo i metodi del service, la logica sta nel service)
- `_movies` / `_filteredMovies` → lista completa e lista filtrata; il getter `movies` espone quella filtrata
- `_isLoading` / `isLoading` → stato di caricamento
- `fecthMovies()` → recupera tutti i film dal database
- `addMovie(Movie)` / `deleteMovie(int id)` / `updateMovie(Movie)` → chiamano il service e poi ricaricano la lista
- `getMovieById(int id)` → cerca un film per id (`null` se non esiste)
- `filterMOvies(String query)` → filtra per titolo o trama (minuscolo), utile per una barra di ricerca

# HomeView pt. 1 (video 05)
File `lib/views/home_view.dart`, `HomeView extends StatelessWidget`: diventa la `home` dell'app al posto della pagina contatore.

- `WidgetsBinding.instance.addPostFrameCallback(...)` → dopo il primo frame chiama una sola volta `context.read<MovieViewModel>().fecthMovies()` (non si modifica lo stato direttamente dentro `build`)
- `Scaffold` con `AppBar` (titolo centrato) e `body: Consumer<MovieViewModel>`:
  - `isLoading` → `CircularProgressIndicator`
  - lista vuota → "Non hai inserito alcun film"
  - altrimenti → testo provvisorio (verrà sostituito dalla lista dei film)

In `lib/main.dart`:
- `runApp(MultiProvider(providers: [ChangeNotifierProvider(create: (_) => MovieViewModel())], child: const MyApp()))` → rende il ViewModel disponibile a tutto l'albero dei widget (altrimenti errore `ProviderNotFoundException` nel `Consumer`)
- `debugShowCheckedModeBanner: false` → toglie il banner DEBUG
- rimossa la pagina contatore `MyHomePage`

# HomeView pt. 2 (video 06)
- `HomeView`: aggiunto `floatingActionButton` (icona `+`) che apre `showDialog(context: context, builder: (_) => MovieFormDialog())`
- Nuovo file `lib/views/components/movie_form_dialog.dart` (cartella `components` per i widget riutilizzabili):
  - `MovieFormDialog extends StatefulWidget` con `final Movie? movie` → `null` = nuovo film, valorizzato = modifica
  - `_formKey` (`GlobalKey<FormState>`) per la validazione del form
  - 4 `TextEditingController` (titolo, durata, trama, anno) inizializzati in `initState()` con i dati del film (o stringa vuota) e liberati in `dispose()`
  - `_submitForm()` → se il form è valido crea un `Movie` (durata e anno con `int.parse`), chiama `addMovie` o `updateMovie` del ViewModel tramite `context.read` e chiude la dialog con `Navigator.of(context).pop()`
  - `build` restituisce ancora un `Placeholder`: il form verrà costruito nel prossimo video

# UI Modale (video 07)
`MovieFormDialog.build` restituisce un `AlertDialog`:
- `title` → "Aggiungi film" se `movie == null`, altrimenti "modifica film"
- `content` → `SingleChildScrollView` + `Form` + `Column` con 4 `TextFormField` (titolo, durata in minuti, trama, anno di uscita), ognuno con `controller`, `InputDecoration(labelText: ...)` e `validator`
- `keyboardType: TextInputType.number` per durata e anno (tastiera numerica)
- `actions` → `TextButton` "Anulla" (chiude con `Navigator.of(context).pop()`) ed `ElevatedButton` "Salva" (chiama `_submitForm`)

La `GlobalKey<FormState>` serve a validare tutti i campi del form insieme (`_formKey.currentState!.validate()`).

# Create Movie (video 08)
- Nuovo componente `lib/views/components/movie_list_widget.dart` (`StatefulWidget`):
  - `context.watch<MovieViewModel>()` → il widget si ricostruisce ogni volta che il ViewModel cambia stato
  - `ListView.builder` (dentro `Expanded`) con una `Card` + `ListTile` per ogni film: titolo, e nel sottotitolo anno, durata e trama
- `HomeView`: al posto del testo provvisorio ora restituisce `MovieListWidget()`
- `MovieFormDialog`: la `key: _formKey` è sul `Form` (prima era sullo `SingleChildScrollView`) e la durata è validata con `int.tryParse`
- Su simulatore iOS la tastiera si apre con `Cmd + K`

# Edit e Delete (video 09)
- `MovieListWidget`: nel `ListTile` la proprietà `trailing` è un `Wrap` (`spacing: 8`) con due `IconButton`:
  - matita blu (`Icons.edit`): `showDialog` con `MovieFormDialog(movie: movie)` → la stessa modale, precompilata, serve per modificare
  - cestino rosso (`Icons.delete`): `context.read<MovieViewModel>().deleteMovie(movie.id!)` (`read` perché non serve ascoltare, solo invocare il metodo)
- Una sola dialog con un solo form usata sia per inserire sia per modificare

# Estrazione Widget (video 10)
Obiettivo: codice più riutilizzabile e manutenibile (developer experience); per l'utente non cambia nulla.
- `lib/views/components/movie_card.dart`: la `Card` della lista estratta in `MovieCard` (`StatelessWidget` con `required this.movie`) tramite *Refactor → Extract Widget* di VS Code
  - `isThreeLine: true` sul `ListTile`, a capo `\nTrama` senza spazio, matita color ambra
  - `MovieListWidget` ora restituisce solo `MovieCard(movie: movie)`
- `lib/views/components/custon_text_filed.dart`: `CustonTextFiled`, campo di testo riutilizzabile (`Padding` verticale 8 + `TextFormField`) con parametri `controller`, `label`, `validator` (opzionale, `String? Function(String?)?`) e `keyboardType`
  - nel form usato per titolo e durata; trama e anno restano `TextFormField` (da convertire allo stesso modo)

# Correzioni (non mostrate nei video)
Nel video 09 modifica e cancellazione funzionano, ma il codice mostrato contiene due errori, corretti fuori campo dal docente:
- `DBService.deleteMovie` usava la tabella `'movie'` invece di `'movies'` → `no such table: movie`
- `_submitForm` di `MovieFormDialog` creava il film senza `id` → `updateMovie` usciva senza salvare; aggiunto `id: widget.movie?.id`

# Supabase (video 11-13)
- Video 11: introduzione a Supabase (backend as a service open source basato su PostgreSQL: database, autenticazione, API automatiche, realtime, storage)
- Video 12: su supabase.com creare progetto, bucket `media` pubblico e policy (SELECT, INSERT, UPDATE, DELETE con `bucket_id = 'media'`)
- Video 13 (nel corso è un nuovo progetto `flutter_supabase`; qui integrato in questo progetto):
  - file `.env` nella root con `SUPABASE_URL` e `SUPABASE_ANON_KEY` (da Connect → Mobile Frameworks o Project Settings → API Keys), escluso da git in `.gitignore` e dichiarato negli `assets` del `pubspec.yaml`
  - pacchetti `flutter_dotenv` e `supabase_flutter`
  - `lib/core/supbase_client.dart`: `SupbaseClientManager.init()` (`dotenv.load()` + `Supabase.initialize`) e getter statico `client`
  - `main()` asincrono: `WidgetsFlutterBinding.ensureInitialized()` e `await SupbaseClientManager.init()` prima di `runApp`
  - nella console di debug: `supabase.supabase_flutter: INFO: ***** Supabase init completed *****`
- Chi clona il repository deve creare il proprio `.env` (non è versionato), altrimenti la build fallisce
- Progetto solo Android (rimosse le cartelle ios, linux, macos, web, windows); in `android/gradle.properties` `kotlin.incremental=false` per evitare l'errore Kotlin "Could not close incremental caches" su Windows

# Autenticazione Supabase (video 14-15)
- Video 14 (dashboard Supabase): Authentication → Sign In / Providers → Email abilitato; in fase di test disattivare la conferma email (e "Secure email change" / "Secure password change") per poter registrare utenti con email fittizie (password minimo 6 caratteri)
- Video 15:
  - `lib/core/auth_service.dart`: `AuthService` con `_client = Supabase.instance.client` e i metodi `signUp`, `signIn` (`signInWithPassword`), `signOut` e il getter `currentSession`
  - `lib/viewmodels/auth_view_model.dart` (nel video la cartella è `lib/viewmodel`; qui si usa quella già esistente): `AuthViewModel extends ChangeNotifier` con `isLoading`, `Session? session` (inizializzata da `currentSession`) e i metodi `login`, `register`, `logout` che aggiornano lo stato e chiamano `notifyListeners()`

# Login e Register (video 16)
- `lib/views/auth/login_view.dart` (`LoginView`, titolo "Accedi") e `lib/views/auth/register_view.dart` (`RegisterView`, titolo "Registrazione"):
  - `Provider.of<AuthViewModel>(context)`, due `TextEditingController` (email e password)
  - con `vm.isLoading` mostra un `CircularProgressIndicator`, altrimenti i due `TextField` e i pulsanti
  - dopo `login`/`register` riuscito (`vm.session != null`) `Navigator.pushReplacement` verso la home; il `TextButton` porta con `Navigator.push` all'altra schermata
  - nella registrazione si controlla anche `context.mounted` (nel login il video non lo fa: l'analyzer segnala `use_build_context_synchronously`)
- `main.dart`: `Consumer<AuthViewModel>` sopra `MaterialApp`; `home` è la home se `auth.session != null`, altrimenti `LoginView`; tema `seedColor: Colors.lightGreen` con `brightness: Brightness.dark`
- Differenza dal video: il corso crea una nuova `HomeView` ("SupabaseApp" con testo "home view"); qui la home dopo il login è la `HomeView` dei film, a cui è stato aggiunto nell'`AppBar` il pulsante di logout del video (`vm.logout()` e, se `context.mounted`, `pushReplacement` verso `LoginView`); `AuthViewModel` è registrato nel `MultiProvider` insieme a `MovieViewModel`

# Test Autenticazione (video 17)
- Nessun codice: prove di registrazione e accesso dall'app e verifica degli utenti in Supabase (Authentication → Users)

# Profilo Utente (video 18)
- Dipendenze aggiunte: `image_picker` (non ancora usata) e `intl` (per `DateFormat`); in `pubspec.yaml` asset `assets/` con `assets/avatar_placeholder.jpg`
- Tabella `profiles` da creare nel SQL Editor di Supabase:
```sql
-- Crea la tabella "profiles"
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  birthdate date not null,
  avatar_url text
);

-- Rendiamo visibile ai client autenticati i dati del profilo
alter table public.profiles enable row level security;

-- policy per leggere il proprio profilo
create policy "Can view own profile"
on public.profiles
for select
using (auth.uid() = id);

-- policy per inserire il proprio profilo
create policy "Can insert own profile"
on public.profiles
for insert
with check (auth.uid() = id);

-- policy per aggiornare il proprio profilo
create policy "Can update own profile"
on public.profiles
for update
using (auth.uid() = id);
```
- Differenza dal video: nei progetti Supabase recenti lo script da solo non basta (errore `permission denied for table profiles`, codice 42501); serve anche concedere i permessi al ruolo `authenticated`:
```sql
grant select, insert, update on public.profiles to authenticated;
```
- `lib/models/user_profile.dart`: `UserProfile` (id, username, avatarUrl, birthdate), getter `age`, `fromMap`/`toMap`
- `lib/core/profile_service.dart`: `ProfileService` con `fecthUserProfile` (select sul profilo dell'utente corrente), `createUserProfile` (insert) e `updateUserProfile` (update)
- `lib/viewmodels/profile_view_model.dart`: `ProfileViewModel` con `profile`, `isLoading`, `loadUserProfile`, `createUserProfile`, `updateUserProfile`; registrato nel `MultiProvider` di `main.dart`
- `lib/views/user_profile_view.dart`: `UserProfileView` (StatefulWidget) con avatar (`CircleAvatar` con immagine di rete o segnaposto), campo Username con validazione, data di nascita con `showDatePicker` e pulsante "Salva" che crea o aggiorna il profilo mostrando una `SnackBar`
- `lib/views/widgets/bottom_nav_bar.dart`: `BottomNavBar` (`BottomAppBar` con icone Home e Profilo) che passa da una schermata all'altra con `Navigator.pushReplacement`; usata nella `HomeView` dei film (`currentIndex: 0`) e nel profilo (`currentIndex: 1`)
- `register_view.dart`: campo Email con `keyboardType: TextInputType.emailAddress`

# Creazione e Modifica Profilo (video 19)
- Prova dall'app: registrazione di un nuovo utente, creazione del profilo ("Profilo creato con successo") e modifica ("Profilo aggiornato"), con verifica del record nella tabella `profiles` di Supabase
- `register_view.dart`: campo Password con `obscureText: true` (visibile nel codice, non spiegato nell'audio)

# Inserimento Immagine Profilo Utente (video 20)
- `user_profile_view.dart`: campo `File? _selectedFile` e metodo `_pickImageFromGallery` che usa `ImagePicker` (`ImageSource.gallery`, `imageQuality: 80`); il tocco sull'avatar apre la galleria e l'immagine scelta viene mostrata con `FileImage` (per ora solo in locale, non ancora caricata su Supabase)

# Salvataggio Img (video 21)
- Nessun codice mostrato: il video fa vedere solo il risultato (immagine scelta dalla galleria caricata nel bucket Supabase `media`, cartella `avatars`, e link salvato in `avatar_url` della tabella `profiles`)
- Il codice del caricamento non compare né nel video né nell'audio, quindi non è stato aggiunto: l'immagine scelta resta solo locale come nel video 20

# Modello Libro (video 22)
- Tabelle `books` e `book_images` da creare nel SQL Editor di Supabase:
```sql
-- 1. Enum per lo stato del libro
create type book_status as enum (
  'non_letto',
  'in_lettura',
  'da_leggere',
  'lasciato',
  'non_interessa'
);

-- 2. Tabella "books"
create table books (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  genre text,
  author text,
  pages int,
  rating int check (rating between 1 and 5),
  comment text,
  status book_status not null default 'non_letto',
  created_at timestamp with time zone default now()
);

-- 3. Tabella "book_images"
create table book_images (
  id uuid primary key default gen_random_uuid(),
  book_id uuid references books(id) on delete cascade,
  image_url text not null
);

-- 4. RLS: abilita sicurezza per le due tabelle
alter table books enable row level security;
alter table book_images enable row level security;
-- 5. RLS policy per leggere solo i propri libri
create policy "Can view own books" on books
  for select using (auth.uid() = user_id);
-- 6. RLS policy per inserire solo i propri libri
create policy "Can insert own books" on books
  for insert with check (auth.uid() = user_id);
-- 7. RLS policy per aggiornare solo i propri libri
create policy "Can update own books" on books
  for update using (auth.uid() = user_id);
-- 8. RLS policy per le immagini dei libri
create policy "Can view own book images" on book_images
  for select using (
    exists (
      select 1 from books where books.id = book_images.book_id and books.user_id = auth.uid()
    )
  );
create policy "Can insert own book images" on book_images
  for insert with check (
    exists (
      select 1 from books where books.id = book_images.book_id and books.user_id = auth.uid()
    )
  );
```
- Differenza dal video (come per `profiles`): nei progetti Supabase recenti servono anche i permessi al ruolo `authenticated`:
```sql
grant select, insert, update on public.books to authenticated;
grant select, insert on public.book_images to authenticated;
```
- `lib/models/book_model.dart`: enum `BookStatus` (nonLetto, inLettura, daLeggere, lasciato, nonInteressa) con `toDbValue` e `fromDbValue`; classe `Book` con `fromMap` (immagini opzionali) e `toMap`
- `lib/models/book_image.dart`: `BookImage` (id, bookId, imageUrl) con `fromMap`/`toMap`
- Nel video il campo `images` è `List<BookImage?>` (non nullable) con il parametro `this.images` facoltativo senza default: errore di compilazione. Differenza dal video (corretto dal video 25, quando `Book` entra nell'app): il campo è `List<BookImage>? images`

# Book e BookImage Service (video 23)
- `lib/core/book_service.dart`: `BookService` con `fecthBooksForCurrentUser` (libri dell'utente corrente ordinati per `created_at` decrescente), `createBook`, `updateBook` e `deleteBook`
- `lib/core/book_image_service.dart`: `BookImageService` con `fecthImagesFromBook`, `createBookImage` e `deleteImage`
- Nota: lo script SQL del video 22 non crea policy di `delete` per `books` e `book_images`, quindi con le sole regole del video le cancellazioni non avranno effetto

# Book View Model (video 24)
- `lib/viewmodels/book_view_model.dart`: `BookViewModel` (ChangeNotifier) con lista `books`, `isLoading`, `loadBoos` (nome come nel video), `addBook`, `updateBook` e `deleteBook`
- `lib/main.dart`: aggiunto `ChangeNotifierProvider(create: (_)=> BookViewModel())` al `MultiProvider`

# UI AddBookView (video 25)
- `pubspec.yaml`: aggiunta la dipendenza `uuid: ^4.5.1` (per generare id unici)
- `lib/views/add_book_view.dart`: form "Form ins libro" con titolo e autore obbligatori, genere, numero di pagine (validato), stato di lettura (`DropdownButtonFormField` con `_statusLabel`), valutazione con `Slider` da 1 a 5 stelle, commento su 4 righe e pulsante "Continua" che per ora mostra solo lo SnackBar "Dati validi possiamo andare avanti"
- `lib/views/home_view.dart`: come nel video, la home ("Home View") mostra solo il pulsante "aggiungi un libro" che apre `AddBookView`; la parte dei film è messa da parte (i file restano nel progetto ma non sono più mostrati)

# Modifica SubmitForm (video 26)
- `lib/views/add_book_view.dart`: `_submitForm` diventa `async`; con form valido e stato selezionato prende l'utente corrente (se manca mostra "utente non autenticato"), crea un `Book` con id generato da `Uuid().v4()` e lo salva con `BookViewModel.addBook`; poi torna alla home e mostra lo SnackBar. In caso di errore stampa il messaggio e mostra "Errore nel salvataggio del libro"

# Inserimento Libro (video 27)
- Solo test: si compila il form, si preme "Continua" e il libro compare nella tabella `books` di Supabase (Table Editor)

# Inserimento Immagini (video 28)
- `pubspec.yaml`: aggiunta la dipendenza `file_picker: ^10.2.0`
- `lib/core/storage_service.dart`: `StorageService.uploadImage` carica il file nel bucket `media` di Supabase Storage nel percorso `<bookId>/<timestamp>_<nomefile>` e restituisce l'URL pubblico
- `lib/views/add_book_view.dart`: pulsante "scegli le immagini" (`_pickMultipleImages`, selezione multipla con `FilePicker`), anteprima 80x80 delle immagini scelte e, al salvataggio del libro, caricamento di ogni immagine su Storage con record in `book_images`
- Su Supabase serve il bucket pubblico `media` (Storage), come nel video, con una policy che permetta l'upload agli utenti autenticati

# Service Libri (video 29)
- `lib/core/book_service.dart`: nuovo `fecthBooks` che legge tutti i libri con le relative immagini (`select('*, book_images (id, book_id, image_url)')`) ordinati per `created_at` decrescente
- `lib/viewmodels/book_view_model.dart`: nuovo `loadAllBooks` che usa `fecthBooks`

# Dettaglio libro (video 30)
- `lib/views/book_detail_view.dart`: `BookDetailView(book)` con titolo nell'AppBar, `CarouselView` orizzontale delle immagini (o riquadro verde con icona se non ci sono immagini), titolo, autore, genere, pagine, stato di lettura, valutazione e commento in corsivo
- Differenza dal video (nel video la navigazione al dettaglio non si vede): la home, oltre al pulsante "aggiungi un libro", mostra la lista dei libri caricata con `loadAllBooks` (miniatura della prima immagine, titolo, autore e valutazione); toccando un libro si apre `BookDetailView`. La lista si ricarica al ritorno dal form di inserimento

# Architettura Model View ViewModel
- **Model** -> `class Movie`
- **View** -> ad esempio la schermata per l'elenco dei film
- **ViewModel** -> `MovieViewModel` si occupa di gestire lo stato dell'applicazione e fornire i dati alla vista
- **Service** -> contiene i servizi per l'accesso ai dati (es. il database SQLite), richiamati dal ViewModel

Per lo state management si usa il pacchetto **Provider**.

```
lib/
├── main.dart
├── models/movie.dart
├── services/movie_service.dart
├── viewmodels/movie_view_model.dart
└── views/
```

# Pacchetti
```
flutter pub add provider
flutter pub add path_provider
flutter pub add sqflite
flutter pub add path   # richiesto da import package:path (non nel video)
flutter pub outdated
flutter pub upgrade --major-versions
```
