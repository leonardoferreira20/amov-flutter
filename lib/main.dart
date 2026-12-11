import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'services/favorites_repository.dart';
import 'services/news_service.dart';
import 'services/settings_controller.dart';
import 'utils/i18n.dart';
import 'utils/routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // Não bloqueia o arranque: a app abre mesmo sem rede.
    unawaited(_entrarAnonimo());
  } catch (e) {
    debugPrint('U-Fetch: falha ao inicializar o Firebase: $e');
  }
  runApp(const UFetchApp());
}

/// Garante um utilizador anónimo (reutiliza a sessão guardada pelo Firebase).
Future<void> _entrarAnonimo() async {
  try {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (kDebugMode) {
      debugPrint('U-Fetch: utilizador anónimo ${user?.uid}');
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
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
        initialRoute: Routes.home,
        routes: {
          Routes.home: (_) => _MainShell(
            news: news,
            favorites: favorites,
            settings: settings,
          ),
        },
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
      appBar: AppBar(title: Text(_index == 0 ? 'U-Fetch' : labels[_index])),
      body: IndexedStack(
        index: _index,
        children: [for (final l in labels) Center(child: Text(l))],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: labels[0]),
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
    );
  }
}
