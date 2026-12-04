# MangeFlix

Site e app de filmes com menu lateral (barra de abas no celular), tema claro/escuro, modal de detalhes
e favoritos.

```
backend/              Django + DRF + JWT + SQLite (API usada pelo site e pelo app)
frontend/             Vue 3 + Vite (atividade de APW)
mobile/               Flutter (atividade de APM)
RELATORIO.md          configuração do backend e integração com o Flutter
docker-compose.yml    sobe backend e frontend juntos (opcional)
```

## Como rodar

1. `backend/README.md`: API em `:8000`
2. `frontend/README.md`: site em `:5173`
3. `mobile/README.md`: `flutter run` (emulador Android, Chrome ou celular)

Com Docker: `copy .env.example .env`, troque a chave e rode `docker compose up --build`
(site em `http://localhost:8080`).

## APM (Flutter)

| Requisito | Arquivo |
|---|---|
| API com `POST /api/usuarios/cadastro/`, `POST /api/token/`, `GET /api/filmes/` | `backend/api/urls.py`, `views.py` |
| Autenticação JWT | Simple JWT em `backend/config/settings.py` |
| Banco SQLite | `backend/config/settings.py` |
| Filmes do JSON importados para o banco | `python manage.py importar_filmes` |
| Login, cadastro e mensagens de erro | `mobile/lib/screens/login_screen.dart`, `cadastro_screen.dart`, `services/api_service.dart` |
| `MoviesScreen` com `ListView`, `Card`, `Image` e `Text` | `mobile/lib/screens/movies_screen.dart`, `widgets/filme_card.dart` |
| Relatório | [`RELATORIO.md`](RELATORIO.md) |

## APW (Vue)

| Requisito | Arquivo |
|---|---|
| Login (usuário ou e-mail) | `frontend/src/views/LoginView.vue` |
| Cadastro | `frontend/src/views/CadastroView.vue` |
| Catálogo em cards (19 filmes) | `FilmesView.vue`, `FilmeCard.vue` |
| Favoritos por usuário, sem duplicar | `FavoritosView.vue`, `backend/api/services.py` |
| Menu e logout | `Navbar.vue`, `stores/auth.js` |

## Testes

- Backend: `python manage.py test` (`backend/api/tests.py`)
- Frontend: `npm run test:e2e` (Playwright, pasta `frontend/e2e/`)
- Mobile: `flutter test`

## Branches

Usamos `main` e `dev`. O desenvolvimento é feito na `dev` e depois vai para a `main` por merge.
