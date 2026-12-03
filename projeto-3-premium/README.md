# MangeFlix — Projeto 3 · Premium

Layout **moderno**: menu lateral (barra de abas no celular), tema claro/escuro, modal de detalhes,
skeletons e estados vazios. Também é o projeto que **cobre toda a rubrica de avaliação**.

```
backend/              Django + DRF + JWT + PostgreSQL/Neon (API usada pelo site e pelo app)
frontend/             Vue 3 + Vite (atividade APW — site com favoritos)
mobile/               Flutter (atividade APM — app de cadastro, login e catálogo)
RELATORIO.md          passo a passo de configuração do backend e integração com o Flutter
docker-compose.yml    sobe backend + frontend juntos (opcional, para demonstração)
```

## No ar (Railway + Neon)

| O quê | Endereço |
|---|---|
| Site (Vue) | https://frontend-production-6264e271.up.railway.app |
| API (Django) | https://backend-production-d3720fc1.up.railway.app/api/ |
| Admin do Django | https://backend-production-d3720fc1.up.railway.app/admin/ |

O banco de produção é PostgreSQL no **Neon**. O passo a passo do deploy está em `RELATORIO.md`, seção 9.

## Subir tudo (modo desenvolvimento)

1. `backend/README.md` → API em `:8000`
2. `frontend/README.md` → site em `:5173`
3. `mobile/README.md` → `flutter run` (emulador Android, Chrome ou celular)

## Atividade APM (Flutter) × onde está no projeto

| Requisito | Onde |
|---|---|
| A–B) API DRF com `POST /api/usuarios/cadastro/`, `POST /api/token/`, `GET /api/filmes/` | `backend/api/urls.py`, `views.py` |
| C) Autenticação do Django com JWT | Simple JWT em `backend/config/settings.py`; `TokenView` |
| D) Banco de dados | PostgreSQL no **Neon** em produção; SQLite no desenvolvimento local (`backend/config/settings.py`) |
| E) Filmes do JSON da atividade importados para o banco | `python manage.py importar_filmes` (chamado pelo `seed_filmes`) |
| F–J) Login, cadastro via POST, acesso ao catálogo, mensagens de erro | `mobile/lib/screens/login_screen.dart`, `cadastro_screen.dart`, `services/api_service.dart` |
| K–O) `MoviesScreen` (StatefulWidget) com `ListView`/`Card`/`Image`/`Text`: pôster, título, duração, ano e nota; recarrega da API ao abrir | `mobile/lib/screens/movies_screen.dart`, `widgets/filme_card.dart` |
| P–R) UX responsiva, navegação, indicadores de carregamento e erros | telas do `mobile/` |
| S) Relatório | [`RELATORIO.md`](RELATORIO.md) |
| T–U) Git/GitHub | este repositório |

## Atividade APW (Vue) × onde está no projeto

| Requisito | Onde |
|---|---|
| A) Login (usuário ou e-mail, validação, erro) → catálogo | `frontend/src/views/LoginView.vue` |
| B) Cadastro (nome, e-mail, senha, confirmação, mensagens) | `frontend/src/views/CadastroView.vue` |
| C) Catálogo em cartões (título, sinopse, gênero, ano, pôster, favoritar) com ≥ 10 filmes | `FilmesView.vue`, `FilmeCard.vue` — 43 filmes, com pôsteres reais |
| D) Favoritos por usuário, sem duplicar, salvos após logout, mensagem de lista vazia | `FavoritosView.vue`; `UniqueConstraint` + `services.py` |
| E) Menu (catálogo, favoritos, sair) e logout → login | `Navbar.vue`, `stores/auth.js` |
| Rotas `/api/cadastro/`, `/api/login/`, `/api/filmes/`, `/api/favoritos/` | `backend/api/urls.py` |

Ou com Docker: `copy .env.example .env`, edite a chave e rode `docker compose up --build`
(app em `http://localhost:8080`).

## Rubrica × onde está no projeto

| Critério | Onde |
|---|---|
| Separa responsabilidades do backend | `models` · `serializers` · `services` · `views` · `urls` |
| Domínio do framework | ViewSets, mixins, SimpleRouter, filtros do DRF, Simple JWT |
| Autenticação e autorização | JWT + `IsAuthenticated` padrão; consultas filtradas por `request.user` |
| Variáveis de ambiente | `.env` (ignorado pelo Git) + `.env.example`; sem `SECRET_KEY` no código |
| Projeto organizado | pastas e arquivos acima |
| Clean code | nomes claros, funções pequenas, comentários só onde explicam o “porquê” |
| Comunicação REST | Axios → API (`frontend/src/services`) |
| ORM | `models.py` + consultas em `services.py` (sem SQL manual) |
| Frontend responsivo | menu lateral ↔ barra inferior, grades adaptáveis; testado em desktop e celular |
| Pipeline CI/CD | `.github/workflows/backend.yml` e `frontend.yml` na raiz do repositório (o GitHub só lê workflows da raiz) |
| Regras de negócio | sem favorito duplicado, favoritos por usuário, persistem após logout |
| Repositórios separados | `backend/`, `frontend/` e `mobile/` são pastas independentes (podem virar repositórios próprios) |
| Branches `main`/`dev` | veja abaixo |
| Testes unitários (backend) | `backend/api/tests.py` |
| Testes end-to-end (frontend) | `frontend/e2e/` (Playwright) |
| Explicar o próprio código | leia os comentários e os READMEs antes da apresentação |

## Repositórios e branches

```bat
cd backend
git init -b main
git add .
git commit -m "feat: backend inicial"
git checkout -b dev
```

Repita em `frontend/` e `mobile/`. Crie os repositórios no GitHub e envie cada um:
`git remote add origin <url>` e `git push -u origin main dev`.
Para entregar, trabalhe sempre em `dev` e faça *merge* em `main`.
