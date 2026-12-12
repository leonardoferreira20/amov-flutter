import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/services/favorites_repository.dart';

import 'detail_screen_test.dart' show art, pump;

void main() {
  testWidgets('landscape: imagem ao lado do texto', (t) async {
    await pump(t, art(), FavoritesController(), size: const Size(800, 400));
    final img = t.getRect(find.byIcon(Icons.image_not_supported_outlined));
    final title = t.getRect(find.text('Titulo T'));
    expect(img.right, lessThanOrEqualTo(title.left));
    expect(find.text('Abrir notícia original'), findsOneWidget);
  });

  testWidgets('portrait: imagem por cima do texto, mesmo em largura grande',
      (t) async {
    await pump(t, art(), FavoritesController(), size: const Size(800, 1200));
    final img = t.getRect(find.byIcon(Icons.image_not_supported_outlined));
    final title = t.getRect(find.text('Titulo T'));
    expect(img.bottom, lessThanOrEqualTo(title.top));
    expect(find.text('Abrir notícia original'), findsOneWidget);
  });
}
