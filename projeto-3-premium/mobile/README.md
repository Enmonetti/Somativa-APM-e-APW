# MangeFlix - App mobile

App em Flutter que usa a API Django do `backend/`: cadastro, login com JWT, catálogo de filmes
(pôster, título, duração, ano e nota) e favoritos. O visual segue o do site.

## Como rodar

1. Suba o backend (veja `../backend/README.md`) em `http://127.0.0.1:8000`.
2. Nesta pasta:

```bat
flutter pub get
flutter run
```

| Onde o app roda | URL da API |
|---|---|
| Emulador Android | `http://10.0.2.2:8000/api` |
| Chrome / Windows | `http://127.0.0.1:8000/api` |
| Celular físico (mesmo Wi-Fi) | `flutter run --dart-define=API_URL=http://SEU_IP:8000/api` |

No celular físico, rode o Django com `runserver 0.0.0.0:8000` e coloque o IP do PC em `DJANGO_ALLOWED_HOSTS`.

Para rodar como app Windows é preciso ativar o Modo de Desenvolvedor (`start ms-settings:developers`).

## Telas

- `LoginScreen`: login com `POST /api/token/`
- `CadastroScreen`: cadastro com `POST /api/usuarios/cadastro/`
- `HomeScreen`: menu com Catálogo, Favoritos, Tema e Sair
- `MoviesScreen`: busca os filmes em `GET /api/filmes/` no `initState`
- `FavoritosScreen`: lista e remove favoritos

## Estrutura

```
lib/
  main.dart
  theme.dart
  config/api_config.dart    URL da API
  models/filme.dart
  services/api_service.dart requisições HTTP
  screens/                  telas
  widgets/                  card do filme, logo, formulário, estado vazio
test/widget_test.dart
```

## Testes

```bat
flutter analyze
flutter test
```

Os testes usam uma API simulada (`MockClient`), então não precisam do backend.
