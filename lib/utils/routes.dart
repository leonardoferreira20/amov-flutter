/// Nomes das rotas para `Navigator.pushNamed` (D21). Os ecrãs recebem os serviços pelo construtor;
/// os argumentos chegam por `ModalRoute.of(context)!.settings.arguments`.
abstract final class Routes {
  static const home = '/';
  static const categoryNews = '/category'; // arguments: NewsCategory
  static const search = '/search'; // sem argumentos
  static const detail = '/detail'; // arguments: Article
}
