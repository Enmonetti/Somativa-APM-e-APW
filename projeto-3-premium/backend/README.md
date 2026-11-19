# MangeFlix — Backend (Projeto 3 · Premium)

API REST em **Django + Django REST Framework** com **JWT**. É a versão mais completa: camada de serviços,
limite de tentativas de login, testes unitários, Docker e pipeline CI/CD.

## Arquitetura (responsabilidades separadas)

```
config/            settings (lê o .env), urls, wsgi
api/
  models.py        Filme e Favorito (ORM + UniqueConstraint)
  serializers.py   validação e formato dos dados (não acessa regra de negócio diretamente)
  services.py      REGRAS DE NEGÓCIO e consultas ao banco (autenticar, favoritar, mapa de favoritos…)
  views.py         HTTP: ViewSets e APIViews finas, só orquestram
  urls.py          rotas (SimpleRouter + paths)
  tests.py         testes unitários (serviços, modelos e API)
  admin.py         cadastro de filmes pelo Django Admin
  posters.py       gerador dos pôsteres de exemplo
  management/commands/seed_filmes.py
Dockerfile · .github/workflows/ci-cd.yml
```

## Como rodar (Windows)

```bat
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

copy .env.example .env
python manage.py migrate
python manage.py seed_filmes
python manage.py createsuperuser
python manage.py runserver
```

API: `http://127.0.0.1:8000/api/` · Admin: `http://127.0.0.1:8000/admin/` · Saúde: `/api/saude/`

## Testes unitários

```bat
python manage.py test
```

Cobrem: cadastro (senha fraca, e-mail repetido, campos obrigatórios), login, refresh, limite de tentativas,
rotas protegidas, favoritos (sem duplicar, isolamento entre usuários, usuário vindo do token, remoção),
busca/filtro/ordenação e as funções de `services.py`.

## Variáveis de ambiente

| Variável | Uso |
|---|---|
| `DJANGO_SECRET_KEY` | obrigatória; sem ela o projeto nem inicia |
| `DJANGO_DEBUG` | `True` só em desenvolvimento |
| `DJANGO_ALLOWED_HOSTS` | hosts permitidos |
| `CORS_ALLOWED_ORIGINS` | origens do frontend |
| `JWT_ACCESS_MINUTES`, `JWT_REFRESH_DAYS` | validade dos tokens |
| `THROTTLE_AUTH` | limite de tentativas em login/cadastro (ex.: `20/min`) |
| `DATABASE_NAME`, `MEDIA_DIR` | caminhos do banco e das imagens (úteis no Docker) |

O `.env` está no `.gitignore`; só o `.env.example` vai para o GitHub.

## Endpoints

| Método | Rota | Auth | O que faz |
|---|---|---|---|
| GET | `/api/saude/` | não | verificação de saúde |
| POST | `/api/cadastro/` | não | cria usuário |
| POST | `/api/login/` | não | e-mail/usuário + senha → `access`, `refresh`, `usuario` |
| POST | `/api/token/refresh/` | não | renova o `access` |
| GET | `/api/filmes/` | sim | catálogo (`?search=`, `?genero=`, `?ordering=`) |
| GET | `/api/filmes/{id}/` | sim | detalhes |
| GET | `/api/generos/` | sim | gêneros existentes |
| GET/POST | `/api/favoritos/` | sim | lista / adiciona (`{"filme_id": 1}`) |
| DELETE | `/api/favoritos/{id}/` | sim | remove favorito do próprio usuário |

## CI/CD (GitHub Actions)

`.github/workflows/ci-cd.yml`:

- **CI** (em `main`, `dev` e pull requests): `manage.py check` → `makemigrations --check` → `manage.py test`.
- **CD** (só em push na `main`, depois dos testes): constrói a imagem Docker e publica no GitHub Container Registry (`ghcr.io`).

## Branches

`main` = produção · `dev` = desenvolvimento. Trabalhe em `dev`, abra *pull request* para `main`.
