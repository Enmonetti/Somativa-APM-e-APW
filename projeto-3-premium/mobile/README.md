# MangeFlix — App mobile (Flutter)

Aplicativo em **Flutter** que consome a API **Django REST Framework** do `backend/`:
cadastro, login com JWT, catálogo de filmes (pôster, título, duração, ano e nota) e favoritos.

O visual é o mesmo do site (`frontend/`): mesmas cores (azul + vermelho, tema claro/escuro), logo "M" em
degradê, cards de pôster com coração, busca, ordenação, filtro por gênero, tela "Meus favoritos" e menu
inferior no celular / lateral em telas largas.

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
LoginScreen ──(Cadastre-se)──► CadastroScreen ──(sucesso: volta com mensagem)──┐
     │ ◄────────────────────────────────────────────────────────────────────────┘
     └─(login ok)──► HomeScreen (menu: Catálogo · Favoritos · Tema · Sair)
                        ├─ MoviesScreen     GET /api/filmes/ · favoritar/desfavoritar
                        └─ FavoritosScreen  GET /api/favoritos/ · remover
```

| Requisito | Onde |
|---|---|
| Login com usuário e senha → `POST /api/token/` | `lib/screens/login_screen.dart`, `ApiService.login` |
| Cadastro → `POST /api/usuarios/cadastro/` | `lib/screens/cadastro_screen.dart`, `ApiService.cadastrar` |
| Catálogo → `GET /api/filmes/` com o token JWT | `ApiService.listarFilmes` |
| `MoviesScreen` (StatefulWidget) consulta e exibe os filmes | `lib/screens/movies_screen.dart` |
| `ListView`, `Card`, `Image`, `Text` | `MoviesScreen` (ListView com a grade de cards) + `lib/widgets/filme_card.dart` |
| Favoritos (como no site) | coração no card/detalhes → `POST`/`DELETE /api/favoritos/`; tela `FavoritosScreen` |
| Filmes buscados de novo ao abrir a tela (sem cache) | `initState` → `_carregarFilmes()`; também *puxar para atualizar* e botão ⟳ |
| Indicadores de carregamento | botões com `CircularProgressIndicator`, tela de carregamento, `LinearProgressIndicator` ao atualizar, carregamento dos pôsteres |
| Mensagens de erro (autenticação, cadastro, conexão) | `ApiException` em `lib/services/api_service.dart`; faixa vermelha nos formulários, erros por campo vindos do Django, tela de erro com "Tentar novamente" |
| Interface responsiva | 2 colunas de cards no celular e mais em telas largas; barra inferior ↔ menu lateral (≥ 860 px); tema claro/escuro |

## Estrutura

```
lib/
  main.dart                 MaterialApp, tema e tela inicial
  theme.dart                cores iguais ao style.css do site + botão de tema
  config/api_config.dart    URL da API (com --dart-define=API_URL)
  models/filme.dart         modelo Filme + fromJson
  services/api_service.dart requisições HTTP (login, cadastro, filmes, gêneros, favoritos, token, erros)
  screens/                  login · cadastro · home (menu) · movies (catálogo) · favoritos
  widgets/                  filme_card.dart (card, coração, detalhes) · tela_formulario.dart (moldura do login)
                            marca.dart (logo) · estado_vazio.dart (vazio e esqueleto)
test/widget_test.dart       testes com API simulada (MockClient)
```

## Testes

```bat
flutter analyze
flutter test
```

Os testes usam uma API simulada, então não precisam do backend. Cobrem: validação do login, credenciais
inválidas, login correto abrindo o catálogo, filtro por gênero, favoritar e remover (com a tela de
favoritos), erro da API com "Tentar de novo", logout e erro de campo no cadastro.
