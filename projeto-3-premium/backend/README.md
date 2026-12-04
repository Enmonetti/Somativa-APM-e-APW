# MangeFlix - Backend

API REST em Django + Django REST Framework com autenticação JWT.

## Estrutura

```
config/            settings (lê o .env), urls, wsgi
api/
  models.py        Filme e Favorito (ORM + UniqueConstraint)
  serializers.py   validação e formato dos dados
  services.py      regras de negócio e consultas ao banco
  views.py         endpoints
  urls.py          rotas
  tests.py         testes unitários
  admin.py         cadastro de filmes pelo Django Admin
  posters.py       gera os pôsteres dos filmes de exemplo
  dados/filmes_referencia.json   cópia local do JSON da atividade
  management/commands/seed_filmes.py      12 filmes de exemplo + importa o JSON
  management/commands/importar_filmes.py  importa o JSON da atividade
Dockerfile, .github/workflows/ci-cd.yml
```

## Como rodar (Windows)

```bat
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

copy .env.example .env
python manage.py migrate
python manage.py seed_filmes          (19 filmes: 12 de exemplo + 7 do JSON da atividade)
python manage.py createsuperuser
python manage.py runserver
```

API em `http://127.0.0.1:8000/api/` e admin em `http://127.0.0.1:8000/admin/`.

Para o app Flutter no emulador Android o servidor precisa aceitar o host `10.0.2.2` (já está no `.env.example`).
Para um celular físico, rode `python manage.py runserver 0.0.0.0:8000` e adicione o IP do computador em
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

Testam cadastro, login, refresh do token, rotas protegidas, importação do JSON, favoritos e filtros.

## Variáveis de ambiente

| Variável | Uso |
|---|---|
| `DJANGO_SECRET_KEY` | obrigatória |
| `DJANGO_DEBUG` | `True` só em desenvolvimento |
| `DJANGO_ALLOWED_HOSTS` | hosts permitidos |
| `CORS_ALLOWED_ORIGINS` | origens do frontend |
| `CORS_ALLOWED_ORIGIN_REGEXES` | padrões de origem (libera o Flutter Web, que usa porta aleatória) |
| `JWT_ACCESS_MINUTES`, `JWT_REFRESH_DAYS` | validade dos tokens |
| `THROTTLE_AUTH` | limite de tentativas em login/cadastro (ex.: `20/min`) |
| `DATABASE_NAME`, `MEDIA_DIR` | caminhos do banco e das imagens (úteis no Docker) |

O `.env` está no `.gitignore`; só o `.env.example` vai para o GitHub.

## Endpoints

| Método | Rota | Auth | O que faz |
|---|---|---|---|
| GET | `/api/saude/` | não | verificação de saúde |
| POST | `/api/cadastro/` | não | cria usuário (frontend Vue) |
| POST | `/api/usuarios/cadastro/` | não | cria usuário (app Flutter) |
| POST | `/api/login/` | não | login do frontend Vue |
| POST | `/api/token/` | não | login do app Flutter, devolve o token JWT |
| POST | `/api/token/refresh/` | não | renova o `access` |
| GET | `/api/filmes/` | sim | lista os filmes (aceita `?search=`, `?genero=`, `?ordering=`) |
| GET | `/api/filmes/{id}/` | sim | detalhes |
| GET | `/api/generos/` | sim | gêneros existentes |
| GET/POST | `/api/favoritos/` | sim | lista / adiciona (`{"filme_id": 1}`) |
| DELETE | `/api/favoritos/{id}/` | sim | remove favorito do próprio usuário |

## CI/CD

O workflow `.github/workflows/ci-cd.yml` roda os testes em todo push para `main` e `dev`.
Na `main`, depois dos testes, ele gera a imagem Docker e publica no `ghcr.io`.
