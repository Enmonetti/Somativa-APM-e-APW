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
  dados/filmes_referencia.json   cópia local do JSON da atividade (reserva sem internet)
  management/commands/seed_filmes.py      36 filmes de `api/dados/filmes_exemplo.json` + chama o importar_filmes
  management/commands/importar_filmes.py  importa o JSON da atividade (nome, imagem, duração, ano, nota)
Dockerfile  (CI/CD: `.github/workflows/backend.yml`, na raiz do repositório)
```

## Como rodar (Windows)

```bat
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

copy .env.example .env
python manage.py migrate
python manage.py seed_filmes          (43 filmes: 36 de exemplo + 7 do JSON da atividade)
python manage.py createsuperuser
python manage.py runserver
```

API: `http://127.0.0.1:8000/api/` · Admin: `http://127.0.0.1:8000/admin/` · Saúde: `/api/saude/`

Para o **app Flutter no emulador Android** o servidor precisa aceitar o host `10.0.2.2` (já está no `.env.example`).
Para um **celular físico**, rode `python manage.py runserver 0.0.0.0:8000` e adicione o IP do computador em
`DJANGO_ALLOWED_HOSTS`.

### Importar os filmes do JSON da atividade

```bat
python manage.py importar_filmes            (baixa de https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json)
python manage.py importar_filmes --offline  (usa a cópia em api/dados/filmes_referencia.json)
```

A duração (`"2,8 horas"`) é convertida em minutos e a API devolve formatada (`"2h 48min"`). A nota vai de 0 a 5.
Rodar de novo não duplica: os filmes são atualizados pelo título.

## Testes unitários

```bat
python manage.py test
```

Cobrem: rotas do app mobile (`/api/usuarios/cadastro/`, `/api/token/`), importação do JSON, cadastro (senha fraca, e-mail repetido, campos obrigatórios), login, refresh, limite de tentativas,
rotas protegidas, favoritos (sem duplicar, isolamento entre usuários, usuário vindo do token, remoção),
busca/filtro/ordenação e as funções de `services.py`.

## Variáveis de ambiente

| Variável | Uso |
|---|---|
| `DJANGO_SECRET_KEY` | obrigatória; sem ela o projeto nem inicia |
| `DJANGO_DEBUG` | `True` só em desenvolvimento |
| `DJANGO_ALLOWED_HOSTS` | hosts permitidos |
| `CORS_ALLOWED_ORIGINS` | origens do frontend |
| `CORS_ALLOWED_ORIGIN_REGEXES` | padrões de origem (libera o Flutter Web, que usa porta aleatória) |
| `JWT_ACCESS_MINUTES`, `JWT_REFRESH_DAYS` | validade dos tokens |
| `THROTTLE_AUTH` | limite de tentativas em login/cadastro (ex.: `20/min`) |
| `DATABASE_URL` | conexão PostgreSQL (Neon, com *pooler*). Sem ela, usa SQLite |
| `DATABASE_URL_UNPOOLED` | conexão direta ao Neon, usada só pelo `migrate` |
| `DATABASE_NAME`, `MEDIA_DIR` | caminho do SQLite local e das imagens |

O `.env` está no `.gitignore`; só o `.env.example` vai para o GitHub.

## Endpoints

| Método | Rota | Auth | O que faz |
|---|---|---|---|
| GET | `/api/saude/` | não | verificação de saúde |
| POST | `/api/cadastro/` | não | cria usuário (frontend Vue) |
| POST | `/api/usuarios/cadastro/` | não | cria usuário (app Flutter) — `nome`, `usuario` (opcional), `email`, `senha`, `confirmar_senha` |
| POST | `/api/login/` | não | `identificador` (e-mail/usuário) + `senha` → `access`, `refresh`, `usuario` (frontend Vue) |
| POST | `/api/token/` | não | `username` (usuário ou e-mail) + `password` → token JWT (app Flutter) |
| POST | `/api/token/refresh/` | não | renova o `access` |
| GET | `/api/filmes/` | sim | catálogo com título, sinopse, gênero, ano, duração, nota e imagem (`?search=`, `?genero=`, `?ordering=`) |
| GET | `/api/filmes/{id}/` | sim | detalhes |
| GET | `/api/generos/` | sim | gêneros existentes |
| GET/POST | `/api/favoritos/` | sim | lista / adiciona (`{"filme_id": 1}`) |
| DELETE | `/api/favoritos/{id}/` | sim | remove favorito do próprio usuário |

## CI/CD (GitHub Actions)

`.github/workflows/backend.yml` (raiz do repositório):

- **CI** (em `main`, `dev` e pull requests): `manage.py check` → `makemigrations --check` → `manage.py test`.
- **CD** (só em push na `main`, depois dos testes): constrói a imagem Docker e publica no GitHub Container Registry (`ghcr.io`).

## Branches

`main` = produção · `dev` = desenvolvimento. Trabalhe em `dev`, abra *pull request* para `main`.
