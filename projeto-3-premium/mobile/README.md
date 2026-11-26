# MangeFlix — App mobile (Flutter)

Aplicativo em **Flutter** que consome a API **Django REST Framework** do `backend/`:
cadastro, login com JWT e catálogo de filmes (pôster, título, duração, ano e nota).

## Como rodar

1. Suba o backend (veja `../backend/README.md`) em `http://127.0.0.1:8000`.
2. Nesta pasta:

```bat
flutter pub get
flutter run
```

| Onde o app roda | URL da API usada | Observação |
|---|---|---|
| Emulador Android | `http://10.0.2.2:8000/api` | padrão automático |
| Chrome / Windows / simulador iOS | `http://127.0.0.1:8000/api` | padrão automático |
| Celular físico (mesmo Wi-Fi) | `flutter run --dart-define=API_URL=http://SEU_IP:8000/api` | rode o Django com `runserver 0.0.0.0:8000` e adicione o IP em `DJANGO_ALLOWED_HOSTS` |

> No Windows, rodar o app como aplicativo **Windows** exige o *Modo de Desenvolvedor* ativado
> (`start ms-settings:developers`). Para Android e Chrome não é necessário.

## Telas e fluxo

```
LoginScreen ──(Não tem conta?)──► CadastroScreen ──(sucesso: volta com mensagem)──┐
     │ ◄──────────────────────────────────────────────────────────────────────────┘
     └─(login ok)──► MoviesScreen ──(Sair / sessão expirada)──► LoginScreen
```

| Requisito | Onde |
|---|---|
| Login com usuário e senha → `POST /api/token/` | `lib/screens/login_screen.dart`, `ApiService.login` |
| Cadastro → `POST /api/usuarios/cadastro/` | `lib/screens/cadastro_screen.dart`, `ApiService.cadastrar` |
| Catálogo → `GET /api/filmes/` com o token JWT | `ApiService.listarFilmes` |
| `MoviesScreen` (StatefulWidget) consulta e exibe os filmes | `lib/screens/movies_screen.dart` |
| `ListView`, `Card`, `Image`, `Text` | `MoviesScreen` + `lib/widgets/filme_card.dart` |
| Filmes buscados de novo ao abrir a tela (sem cache) | `initState` → `_carregarFilmes()`; também *puxar para atualizar* e botão ⟳ |
| Indicadores de carregamento | botões com `CircularProgressIndicator`, tela de carregamento, `LinearProgressIndicator` ao atualizar, carregamento dos pôsteres |
| Mensagens de erro (autenticação, cadastro, conexão) | `ApiException` em `lib/services/api_service.dart`; faixa vermelha nos formulários, erros por campo vindos do Django, tela de erro com "Tentar novamente" |
| Interface responsiva | formulários limitados a 420 px e lista a 760 px, centralizados; tema claro/escuro do sistema |

## Estrutura

```
lib/
  main.dart                 MaterialApp, tema e tela inicial
  theme.dart                cores e estilos padronizados
  config/api_config.dart    URL da API (com --dart-define=API_URL)
  models/filme.dart         modelo Filme + fromJson
  services/api_service.dart requisições HTTP (login, cadastro, filmes, renovação do token, erros)
  screens/                  login_screen.dart · cadastro_screen.dart · movies_screen.dart
  widgets/                  filme_card.dart (Card, pôster, estrelas) · tela_formulario.dart
test/widget_test.dart       testes com API simulada (MockClient)
```

## Testes

```bat
flutter analyze
flutter test
```

Os testes usam uma API simulada, então não precisam do backend. Cobrem: validação do login, credenciais
inválidas, login correto abrindo o catálogo com os filmes, erro da API com "Tentar novamente", logout e
erro de campo no cadastro.
