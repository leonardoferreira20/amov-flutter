# AMOV Flutter — U-Fetch

João Carvalho (2024126292) e Leonardo Matos Ferreira (2024113113)
Arquiteturas Móveis, ISEC 2026/27

App Flutter de notícias: notícias da GNews por categoria, pesquisa, detalhe, favoritos no Firebase Firestore,
português e inglês, portrait e landscape.

## Requisitos

- Flutter 3.50.1 (canal stable) com Dart 3.14 (o `pubspec.yaml` pede `sdk: ^3.14.0`).
- Android SDK (Android Studio) e JDK 17 ou superior. O projeto usa Gradle 9.5, Android Gradle Plugin 9.3,
  Kotlin 2.4 e Java 17.
- Emulador ou telemóvel Android com Internet. Só a versão Android é avaliada.

## Configuração

### Chave da GNews

- A chave já vem no código, em `lib/services/news_service.dart` (D79, 12/12/2026): não é preciso configurar
  nada nem passar argumentos ao `flutter run`. Plano grátis: 100 pedidos por dia, 1 por segundo.
- O pedido leva a chave no parâmetro `apikey` do URL (e não no header `X-Api-Key`), para o Chrome não fazer o
  pedido preliminar que a GNews bloqueia por CORS.
- Os testes injetam a sua própria chave (ou uma vazia) e nunca chamam a API real; com a chave vazia as notícias
  mostram "Falta a chave da GNews (GNEWS_API_KEY).".

### Firebase

Já está configurado, não há nada a fazer:

- `android/app/google-services.json` e `lib/firebase_options.dart`, projeto `u-fetch-f1c93` (plano Spark).
- Autenticação anónima e Cloud Firestore.
- Regras em `firestore.rules`: cada utilizador só lê e escreve `users/{uid}/favorites/{id}`.
- Não há restrição por SHA-1, por isso funciona com a keystore de debug de qualquer PC.

## Executar

```
flutter pub get
flutter run
```

Com o emulador aberto ou o telemóvel ligado.

APK (opcional):

```
flutter build apk
```

O ficheiro fica em `build/app/outputs/flutter-apk/app-release.apk` (o release está assinado com a chave de debug,
ver `android/app/build.gradle.kts`).

## Testes

```
flutter test
flutter analyze
```

`flutter test` corre 403 testes unitários e de widget. Nenhum chama a GNews nem o Firebase reais: usam
`MockClient` e armazenamento em memória.

## Notas de utilização

- O 1.º arranque é sempre em português (desvio consciente ao enunciado, explicado no relatório).
- O idioma muda-se em Configurações e fica guardado.
- As categorias podem ser ocultadas em Categorias → "Mostrar/ocultar".
- Os favoritos ficam no Firestore e mantêm-se entre sessões (sem imagens).
- A pesquisa abre pela lupa na barra do separador Início.

## Estrutura

- `lib/models`: modelos (`Article`, `NewsCategory`).
- `lib/screens`: ecrãs (Início, Categorias, notícias da categoria, Pesquisa, Detalhe, Favoritos, Configurações).
- `lib/services`: acesso à GNews, repositório de favoritos (Firestore) e controlador das definições.
- `lib/utils`: textos PT/EN (`tr`) e rotas.
- `lib/widgets`: widgets partilhados (cartão de notícia).
- `test/`: testes unitários e de widget.
- `android/`: projeto Android.
- `config/`: `api_keys.example.json`, da configuração anterior à D79 (já não é usado pela app).
- `docs/orquestracao`: plano, quadro, decisões e commits.
- `docs/relatorio`: notas, tabelas e relatórios de testes por fase do relatório.

## Conteúdo do ZIP de entrega

- Código-fonte completo (com a chave da GNews no serviço), ficheiros do Firebase e este README.
- Relatório técnico em PDF na raiz do ZIP: `Relatorio_AMOV2627.2024126292.2024113113.pdf`.
- Como pede o enunciado, foram retiradas as pastas de outras plataformas: no repositório só existem `android/` e
  `web/`, e a `web/` (usada só para testes no PC) não vai no ZIP, que também foi limpo com `flutter clean`.

## Ligações

- Plano, quadro e decisões: `docs/orquestracao/`.
- Setup do ambiente de desenvolvimento (Claude Code, plugins): `docs/SETUP.md`.
