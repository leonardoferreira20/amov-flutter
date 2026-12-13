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

Chave a usar: `6c2de357bba805f749f945f6264c1160`

Se `config/api_keys.json` não existir, criá-lo com este conteúdo:

```json
{
  "GNEWS_API_KEY": "6c2de357bba805f749f945f6264c1160"
}
```

- No ZIP de entrega, `config/api_keys.json` já vem com uma chave válida (plano grátis: 100 pedidos por dia,
  1 por segundo).
- No repositório público esse ficheiro não existe (está no `.gitignore`): copiar `config/api_keys.example.json`
  para `config/api_keys.json` e trocar o valor de `GNEWS_API_KEY` por uma chave grátis de https://gnews.io.
- Como pede o enunciado, a chave não está no código-fonte: é lida em tempo de compilação com
  `--dart-define-from-file` (`String.fromEnvironment('GNEWS_API_KEY')`, D80).
- O pedido leva a chave no parâmetro `apikey` do URL, e não no header `X-Api-Key`, para o Chrome não fazer o
  pedido preliminar que a GNews bloqueia por CORS (D79).
- Sem chave, a app abre na mesma e as notícias mostram "Falta a chave da GNews (GNEWS_API_KEY).".

### Firebase

Já está configurado, não há nada a fazer:

- `android/app/google-services.json` e `lib/firebase_options.dart`, projeto `u-fetch-f1c93` (plano Spark).
- Autenticação anónima e Cloud Firestore.
- Regras em `firestore.rules`: cada utilizador só lê e escreve `users/{uid}/favorites/{id}`.
- Não há restrição por SHA-1, por isso funciona com a keystore de debug de qualquer PC.

## Executar

```
flutter pub get
flutter run --dart-define-from-file=config/api_keys.json
```

Com o emulador aberto ou o telemóvel ligado.

APK (opcional):

```
flutter build apk --dart-define-from-file=config/api_keys.json
```

O ficheiro fica em `build/app/outputs/flutter-apk/app-release.apk` (o release está assinado com a chave de debug,
ver `android/app/build.gradle.kts`).

Sem o `--dart-define-from-file`, a app compila mas as notícias mostram o erro da chave.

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
- `config/`: chave da GNews (`api_keys.example.json` e, no ZIP, `api_keys.json`).
- `docs/orquestracao`: plano, quadro, decisões e commits.
- `docs/relatorio`: notas, tabelas e relatórios de testes por fase do relatório.

## Conteúdo do ZIP de entrega

- Código-fonte completo, `config/api_keys.json` com a chave, ficheiros do Firebase e este README.
- Relatório técnico em PDF na raiz do ZIP: `Relatorio_AMOV2627.2024126292.2024113113.pdf`.
- Como pede o enunciado, foram retiradas as pastas de outras plataformas: no repositório só existem `android/` e
  `web/`, e a `web/` (usada só para testes no PC) não vai no ZIP, que também foi limpo com `flutter clean`.

## Ligações

- Plano, quadro e decisões: `docs/orquestracao/`.
- Setup do ambiente de desenvolvimento (Claude Code, plugins): `docs/SETUP.md`.
