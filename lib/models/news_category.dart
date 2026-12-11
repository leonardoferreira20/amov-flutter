import 'package:material_ui/material_ui.dart';

import '../utils/i18n.dart';

/// Categoria local. Aponta para uma categoria da GNews ([gnewsCategory]) ou,
/// quando a GNews não a tem (Política, Cultura), para um termo de pesquisa
/// ([searchPt]/[searchEn]) — D20.
class NewsCategory {
  const NewsCategory({
    required this.id,
    required this.namePt,
    required this.nameEn,
    required this.icon,
    this.gnewsCategory,
    this.searchPt,
    this.searchEn,
  });

  /// Chave estável (vai para as preferências na F7).
  final String id;
  final String namePt;
  final String nameEn;
  final IconData icon;

  /// Valor do parâmetro `category` do top-headlines.
  final String? gnewsCategory;

  /// Termo de `search` quando o idioma é PT.
  final String? searchPt;

  /// Termo de `search` quando o idioma é EN.
  final String? searchEn;

  bool get usesSearch => gnewsCategory == null;

  String get name => tr(namePt, nameEn);

  String? searchTerm(AppLanguage lang) =>
      lang == AppLanguage.en ? searchEn : searchPt;
}

/// Lista local, pela ordem em que aparece no ecrã Categorias.
const List<NewsCategory> newsCategories = [
  NewsCategory(
    id: 'general',
    namePt: 'Geral',
    nameEn: 'General',
    icon: Icons.public,
    gnewsCategory: 'general',
  ),
  NewsCategory(
    id: 'world',
    namePt: 'Mundo',
    nameEn: 'World',
    icon: Icons.language,
    gnewsCategory: 'world',
  ),
  NewsCategory(
    id: 'nation',
    namePt: 'Nacional',
    nameEn: 'National',
    icon: Icons.flag,
    gnewsCategory: 'nation',
  ),
  NewsCategory(
    id: 'business',
    namePt: 'Economia',
    nameEn: 'Business',
    icon: Icons.business,
    gnewsCategory: 'business',
  ),
  NewsCategory(
    id: 'technology',
    namePt: 'Tecnologia',
    nameEn: 'Technology',
    icon: Icons.computer,
    gnewsCategory: 'technology',
  ),
  NewsCategory(
    id: 'entertainment',
    namePt: 'Entretenimento',
    nameEn: 'Entertainment',
    icon: Icons.movie,
    gnewsCategory: 'entertainment',
  ),
  NewsCategory(
    id: 'sports',
    namePt: 'Desporto',
    nameEn: 'Sports',
    icon: Icons.sports_soccer,
    gnewsCategory: 'sports',
  ),
  NewsCategory(
    id: 'science',
    namePt: 'Ciência',
    nameEn: 'Science',
    icon: Icons.science,
    gnewsCategory: 'science',
  ),
  NewsCategory(
    id: 'health',
    namePt: 'Saúde',
    nameEn: 'Health',
    icon: Icons.health_and_safety,
    gnewsCategory: 'health',
  ),
  NewsCategory(
    id: 'politics',
    namePt: 'Política',
    nameEn: 'Politics',
    icon: Icons.account_balance,
    searchPt: 'política',
    searchEn: 'politics',
  ),
  NewsCategory(
    id: 'culture',
    namePt: 'Cultura',
    nameEn: 'Culture',
    icon: Icons.theater_comedy,
    searchPt: 'cultura',
    searchEn: 'culture',
  ),
];
