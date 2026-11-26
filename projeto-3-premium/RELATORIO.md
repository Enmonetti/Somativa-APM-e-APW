# Relatório — MangeFlix: backend Django REST Framework + app Flutter

Passo a passo de configuração e execução do backend Django e da integração com o aplicativo Flutter.
Todos os comandos são para **Windows** (Prompt de Comando), a partir da pasta `projeto-3-premium/`.

---

## 1. Criação do ambiente virtual Python

O ambiente virtual isola as bibliotecas do projeto das instaladas no computador.

```bat
cd backend
python -m venv .venv
.venv\Scripts\activate
```

Com o ambiente ativo, o terminal mostra `(.venv)` no início da linha. A pasta `.venv/` está no `.gitignore`.

## 2. Instalação do Django e do Django REST Framework

As dependências ficam em `backend/requirements.txt`:

```text
Django>=5.2,<5.3
djangorestframework>=3.16,<4.0
djangorestframework-simplejwt>=5.5,<6.0   # autenticação JWT
django-cors-headers>=4.7,<5.0             # libera o acesso do Flutter Web / Vue
Pillow>=11.0                              # imagens (pôsteres)
python-dotenv>=1.0                        # lê o arquivo .env
whitenoise>=6.8 · gunicorn>=23.0          # produção / Docker
```

```bat
pip install -r requirements.txt
```

> Para criar um projeto do zero, os comandos equivalentes seriam
> `pip install django djangorestframework djangorestframework-simplejwt`,
> `django-admin startproject config .` e `python manage.py startapp api`.

Em `config/settings.py`, os apps são registrados em `INSTALLED_APPS`:

```python
INSTALLED_APPS = [
    "django.contrib.admin", "django.contrib.auth", ...,
    "corsheaders",
    "rest_framework",
    "api",
]
```

## 3. Configuração do banco de dados

O banco é **SQLite**, um único arquivo (`db.sqlite3`) criado na pasta `backend/`:

```python
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / os.environ.get("DATABASE_NAME", "db.sqlite3"),
    }
}
```

Os dados sensíveis ficam no arquivo `.env`, que não vai para o GitHub. Crie-o a partir do modelo e
troque a `DJANGO_SECRET_KEY`:

```bat
copy .env.example .env
```

Crie as tabelas e um administrador:

```bat
python manage.py migrate
python manage.py createsuperuser
```

## 4. Criação dos modelos, serializers, views e rotas

### 4.1 Modelos (`api/models.py`)

Os usuários usam o modelo nativo `User` do Django, que guarda as senhas com hash. O modelo `Filme`
tem os campos do JSON da atividade:

```python
class Filme(models.Model):
    titulo = models.CharField(max_length=150, unique=True)
    sinopse = models.TextField(blank=True)
    genero = models.CharField(max_length=60, blank=True)
    ano_lancamento = models.PositiveSmallIntegerField()
    duracao_minutos = models.PositiveSmallIntegerField(null=True, blank=True)
    nota = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True,
                               validators=[MinValueValidator(0), MaxValueValidator(5)])
    imagem = models.ImageField(upload_to="posters/", blank=True)   # enviada pelo admin
    imagem_url = models.URLField(max_length=500, blank=True)       # link do JSON
```

Há também o modelo `Favorito` (usuário × filme, sem duplicados), usado pelo frontend web.
Depois de alterar os modelos:

```bat
python manage.py makemigrations
python manage.py migrate
```

### 4.2 Importação dos filmes do JSON

Os dados vêm de `https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json`.
O comando `api/management/commands/importar_filmes.py` baixa o arquivo, converte os campos e grava
no banco:

| JSON | Banco |
|---|---|
| `nome` | `titulo` |
| `imagem` | `imagem_url` |
| `duração` (`"2,8 horas"`) | `duracao_minutos` (168) |
| `ano de lançamento` (`"2004"`) | `ano_lancamento` (2004) |
| `nota` (`"5"`) | `nota` (5.0) |

```bat
python manage.py seed_filmes        (12 filmes de exemplo + importa os 7 do JSON = 19 filmes)
python manage.py importar_filmes    (só o JSON; use --offline para usar a cópia local)
```

O comando pode ser executado várias vezes sem duplicar filmes, porque eles são atualizados pelo título.

### 4.3 Serializers (`api/serializers.py`)

Os serializers validam a entrada e definem o formato do JSON de saída.

- `CadastroSerializer`: valida nome, usuário, e-mail único, força da senha e confirmação.
- `TokenSerializer`: recebe `username` e `password` e autentica o usuário.
- `FilmeSerializer`: devolve `titulo`, `imagem` (URL absoluta), `duracao` formatada (`"2h 48min"`),
  `ano_lancamento`, `nota`, `genero` e `sinopse`.

### 4.4 Views (`api/views.py`) e regras de negócio (`api/services.py`)

As views tratam só do HTTP; as regras ficam em `services.py`.

```python
class TokenView(RotaPublicaDeAutenticacao):          # POST /api/token/
    def post(self, request):
        serializer = TokenSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return resposta_com_tokens(serializer.validated_data["usuario"])

class FilmeViewSet(ReadOnlyModelViewSet):            # GET /api/filmes/
    serializer_class = FilmeSerializer
```

### 4.5 Rotas (`api/urls.py` e `config/urls.py`)

| Método | Endpoint | Funcionalidade |
|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastrar um novo usuário |
| POST | `/api/token/` | Autenticar usuário e retornar token JWT |
| POST | `/api/token/refresh/` | Renovar o token de acesso |
| GET | `/api/filmes/` | Listar os filmes disponíveis |
| GET | `/api/filmes/{id}/` | Detalhes de um filme |

```python
urlpatterns = [
    path("usuarios/cadastro/", views.CadastroView.as_view(), name="usuarios-cadastro"),
    path("token/", views.TokenView.as_view(), name="token"),
    path("token/refresh/", TokenRefreshView.as_view(), name="token-refresh"),
    *router.urls,   # filmes/ e favoritos/
]
```

## 5. Configuração da autenticação

Em `config/settings.py`, o JWT é o método padrão e todas as rotas exigem login, exceto as
públicas (cadastro e token):

```python
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": ["rest_framework_simplejwt.authentication.JWTAuthentication"],
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "DEFAULT_THROTTLE_RATES": {"auth": "20/min"},   # limita tentativas de login por IP
}
SIMPLE_JWT = {
    "ACCESS_TOKEN_LIFETIME": timedelta(minutes=30),
    "REFRESH_TOKEN_LIFETIME": timedelta(days=7),
}
```

Fluxo: o app envia usuário e senha para `/api/token/` e recebe `access` e `refresh`. Nas próximas
requisições, envia o cabeçalho `Authorization: Bearer <access>`. Sem token, a API responde **401**.

Para o app conseguir acessar a API, `.env.example` libera:

```ini
DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2       # 10.0.2.2 = PC visto pelo emulador Android
CORS_ALLOWED_ORIGIN_REGEXES=^http://(localhost|127\.0\.0\.1):\d+$   # Flutter Web (porta aleatória)
```

## 6. Execução e testes da API

```bat
python manage.py runserver
```

- API: `http://127.0.0.1:8000/api/`. O DRF mostra uma página navegável no navegador.
- Admin: `http://127.0.0.1:8000/admin/` (cadastrar, editar e remover filmes).

### Testes manuais (curl, Postman ou Insomnia)

```bat
curl -X POST http://127.0.0.1:8000/api/usuarios/cadastro/ -H "Content-Type: application/json" ^
  -d "{\"nome\":\"Ana\",\"usuario\":\"ana\",\"email\":\"ana@exemplo.com\",\"senha\":\"SenhaForte#2026\",\"confirmar_senha\":\"SenhaForte#2026\"}"

curl -X POST http://127.0.0.1:8000/api/token/ -H "Content-Type: application/json" ^
  -d "{\"username\":\"ana\",\"password\":\"SenhaForte#2026\"}"

curl http://127.0.0.1:8000/api/filmes/ -H "Authorization: Bearer COLE_O_ACCESS_AQUI"
```

Respostas esperadas:

- cadastro → **201** `{"mensagem": "Conta criada com sucesso!...", "usuario": {...}}`
- token → **200** `{"access": "...", "refresh": "...", "usuario": {...}}`
- senha errada → **400** `{"non_field_errors": ["Usuário ou senha inválidos."]}`
- filmes → **200** com uma lista de 19 filmes, por exemplo
  `{"titulo": "Ponyo", "ano_lancamento": 2006, "duracao": "2h 18min", "nota": 3.0, "imagem": "https://...", ...}`

### Testes automatizados

```bat
python manage.py test
```

São 40 testes. Eles cobrem cadastro (senha fraca, e-mail ou usuário repetido), token, rotas protegidas,
formato dos filmes (duração, nota, imagem), importação do JSON sem duplicar e regras de favoritos.

## 7. Integração do aplicativo Flutter com o backend

### 7.1 Dependência e permissões

- `pubspec.yaml`: pacote `http` para as requisições.
- `android/app/src/main/AndroidManifest.xml`: permissão `INTERNET` e `usesCleartextTraffic="true"`,
  para aceitar `http://` em desenvolvimento.

### 7.2 Endereço da API (`lib/config/api_config.dart`)

| Ambiente | URL |
|---|---|
| Emulador Android | `http://10.0.2.2:8000/api` |
| Chrome / Windows / iOS | `http://127.0.0.1:8000/api` |
| Celular físico | `flutter run --dart-define=API_URL=http://IP_DO_PC:8000/api` |

### 7.3 Comunicação HTTP (`lib/services/api_service.dart`)

```dart
// POST /api/token/
final resposta = await http.post(Uri.parse('$baseUrl/token/'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'username': usuario, 'password': senha}));
_tokenAcesso = jsonDecode(resposta.body)['access'];

// GET /api/filmes/
final filmes = await http.get(Uri.parse('$baseUrl/filmes/'),
    headers: {'Authorization': 'Bearer $_tokenAcesso'});
```

Os erros do Django (`detail`, `non_field_errors` ou erros por campo), as falhas de conexão e o tempo
limite viram uma `ApiException` com mensagem em português, mostrada na tela. Se o token expirar, o app
tenta renová-lo com `/api/token/refresh/`. Se não conseguir, volta ao login com o aviso
"Sua sessão expirou".

### 7.4 Telas

| Tela | Responsabilidade |
|---|---|
| `LoginScreen` | campos usuário e senha, validação, carregamento no botão, mensagem de erro, link para cadastro |
| `CadastroScreen` | nome, usuário, e-mail, senha e confirmação; mostra os erros de campo devolvidos pelo Django; em caso de sucesso volta ao login com a mensagem |
| `MoviesScreen` (**StatefulWidget**) | no `initState` faz `GET /api/filmes/`; mostra carregamento, erro com "Tentar novamente" ou a `ListView` de `Card`s com `Image` (pôster), `Text` (título, ano, duração) e estrelas da nota; botões atualizar e sair |

Os filmes são sempre buscados da API quando a `MoviesScreen` é criada, e não há cache local. Por isso,
depois de reiniciar o app, a lista vem atualizada do banco.

### 7.5 Executar

```bat
REM terminal 1
cd backend
.venv\Scripts\activate
python manage.py runserver

REM terminal 2
cd mobile
flutter pub get
flutter run
```

Os testes do app (`flutter test`) usam uma API simulada (`MockClient`), então não precisam do backend.

---

## 8. Versionamento

O projeto é versionado com **Git** e publicado no **GitHub** com o backend (`backend/`), o app
(`mobile/`) e o frontend web (`frontend/`).

```bat
git add .
git commit -m "feat: app Flutter e endpoints mobile"
git push
```
