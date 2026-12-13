import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'models/article.dart';
import 'models/news_category.dart';
import 'screens/categories_screen.dart';
import 'screens/category_news_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'services/favorites_repository.dart';
import 'services/news_service.dart';
import 'services/settings_controller.dart';
import 'utils/i18n.dart';
import 'utils/routes.dart';

/// Azul-escuro do ícone, usado na AppBar e na barra de baixo.
const navy = Color(0xFF0B2E6F);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fora do try do Firebase e em paralelo com ele; o load() apanha os erros
  // e cai em PT.
  final settings = SettingsController(storage: SharedPrefsSettingsStorage());
  final loading = settings.load();
  FavoritesController? favorites;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    favorites = FavoritesController(
      repository: FirestoreFavoritesRepository(uid: _uidAnonimo),
    );
    // Não bloqueia o arranque: a app abre mesmo sem rede.
    unawaited(_entrarAnonimo());
  } catch (e) {
    debugPrint('U-Fetch: falha ao inicializar o Firebase: $e');
  }
  await loading;
  runApp(UFetchApp(favorites: favorites, settings: settings));
}

Future<User>? _login; // pedido de login em curso (um só de cada vez)

/// UID do utilizador anónimo; faz login se ainda não existir sessão.
Future<String> _uidAnonimo() async {
  final auth = FirebaseAuth.instance;
  // Na web a sessão guardada só fica disponível depois do 1.º evento.
  final user = auth.currentUser ?? await auth.authStateChanges().first;
  if (user != null) return user.uid;
  final login = _login ??= auth.signInAnonymously().then((c) => c.user!);
  try {
    return (await login).uid;
  } catch (_) {
    // Falhou (ex.: 1.º arranque sem rede): a próxima chamada tenta de novo.
    if (identical(_login, login)) _login = null;
    rethrow;
  }
}

/// Garante um utilizador anónimo (reutiliza a sessão guardada pelo Firebase).
Future<void> _entrarAnonimo() async {
  try {
    final uid = await _uidAnonimo();
    if (kDebugMode) {
      debugPrint('U-Fetch: utilizador anónimo $uid');
    }
  } catch (e) {
    debugPrint('U-Fetch: não foi possível entrar como anónimo: $e');
  }
}

class UFetchApp extends StatefulWidget {
  const UFetchApp({super.key, this.news, this.favorites, this.settings});

  final NewsService? news;
  final FavoritesController? favorites;
  final SettingsController? settings;

  @override
  State<UFetchApp> createState() => _UFetchAppState();
}

class _UFetchAppState extends State<UFetchApp> {
  // Só os serviços criados aqui são libertados; os injetados são de quem os criou.
  NewsService? _ownNews;
  FavoritesController? _ownFavorites;
  SettingsController? _ownSettings;

  NewsService get news => widget.news ?? (_ownNews ??= NewsService());
  FavoritesController get favorites =>
      widget.favorites ?? (_ownFavorites ??= FavoritesController());
  SettingsController get settings =>
      widget.settings ?? (_ownSettings ??= SettingsController());

  @override
  void dispose() {
    _ownFavorites?.dispose();
    _ownSettings?.dispose();
    _ownNews?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'U-Fetch',
        debugShowCheckedModeBanner: false,
        // Azul do ícone (antes deepPurple).
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: const Color(0xFF1565C0)),
          // Barras em azul-escuro com destaque ciano, como o ícone.
          appBarTheme: const AppBarTheme(
            backgroundColor: navy,
            foregroundColor: Colors.white,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: navy,
            selectedItemColor: Color(0xFF4FC3F7),
            unselectedItemColor: Colors.white70,
          ),
        ),
        initialRoute: Routes.home,
        routes: {
          Routes.home: (_) =>
              _MainShell(news: news, favorites: favorites, settings: settings),
          Routes.categoryNews: (_) => _RouteArg<NewsCategory>(
            builder: (c) => CategoryNewsScreen(news: news, category: c),
          ),
          Routes.search: (_) => SearchScreen(news: news),
          Routes.detail: (_) => _RouteArg<Article>(
            builder: (a) => DetailScreen(article: a, favorites: favorites),
          ),
        },
      ),
    );
  }
}

/// Lê o argumento da rota e verifica o tipo; se faltar ou for de outro tipo,
/// mostra uma mensagem simples em vez de lançar exceção.
class _RouteArg<T extends Object> extends StatelessWidget {
  const _RouteArg({required this.builder});

  final Widget Function(T arg) builder;

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is T) return builder(arg);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tr('Conteúdo indisponível.', 'Content unavailable.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({
    required this.news,
    required this.favorites,
    required this.settings,
  });

  final NewsService news;
  final FavoritesController favorites;
  final SettingsController settings;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final labels = [
      tr('Início', 'Home'),
      tr('Categorias', 'Categories'),
      tr('Favoritos', 'Favorites'),
      tr('Configurações', 'Settings'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'U-Fetch' : labels[_index]),
        actions: [
          if (_index == 0)
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: tr('Pesquisar', 'Search'),
              onPressed: () => Navigator.pushNamed(context, Routes.search),
            ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          // Chave = idioma + serviço: a Home é recriada e volta a pedir as notícias.
          KeyedSubtree(
            key: ValueKey((appLanguage, widget.news)),
            child: HomeScreen(news: widget.news),
          ),
          CategoriesScreen(settings: widget.settings),
          FavoritesScreen(favorites: widget.favorites),
          SettingsScreen(settings: widget.settings),
        ],
      ),
      // Espaço por baixo para a barra não ficar colada aos botões do Android.
      bottomNavigationBar: Container(
        color: navy, // o espaço fica da cor da barra
        padding: const EdgeInsets.only(bottom: 12),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: labels[0],
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.category),
              label: labels[1],
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.favorite),
              label: labels[2],
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings),
              label: labels[3],
            ),
          ],
        ),
      ),
    );
  }
}
