import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangeflix/main.dart';
import 'package:mangeflix/models/filme.dart';
import 'package:mangeflix/screens/favoritos_screen.dart';
import 'package:mangeflix/screens/movies_screen.dart';
import 'package:mangeflix/services/api_service.dart';

http.Response _json(Object? corpo, int status) => http.Response.bytes(
      corpo == null ? [] : utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json'},
    );

/// API falsa em memória: aceita "ana" / "SenhaForte#2026", tem dois filmes e guarda os favoritos.
class _ApiFalsa {
  _ApiFalsa({this.falharFilmes = false});

  final bool falharFilmes;
  final Map<int, int> favoritos = {}; // filmeId -> favoritoId
  int _proximoId = 1;

  static const filmes = [
    {
      'id': 1,
      'titulo': 'A Viagem de Chihiro',
      'ano_lancamento': 2004,
      'duracao': '2h',
      'nota': 5,
      'imagem': null,
      'genero': 'Animação',
      'sinopse': 'Uma menina num mundo de espíritos.',
    },
    {
      'id': 2,
      'titulo': 'Velozes e Furiosos 10',
      'ano_lancamento': 2023,
      'duracao': '3h',
      'nota': 4.5,
      'imagem': null,
      'genero': 'Ação',
      'sinopse': 'Perseguições.',
    },
  ];

  Map<String, dynamic> _filme(Map<String, Object?> f) => {...f, 'favorito_id': favoritos[f['id']]};

  ApiService criar() {
    final cliente = MockClient((requisicao) async {
      final caminho = requisicao.url.path;
      final autenticado = requisicao.headers['Authorization'] == 'Bearer a';

      if (caminho.endsWith('/token/')) {
        final corpo = jsonDecode(requisicao.body) as Map<String, dynamic>;
        if (corpo['username'] == 'ana' && corpo['password'] == 'SenhaForte#2026') {
          return _json({'access': 'a', 'refresh': 'r', 'usuario': {'nome': 'Ana Souza', 'email': 'ana@exemplo.com'}}, 200);
        }
        return _json({'non_field_errors': ['Usuário ou senha inválidos.']}, 400);
      }
      if (caminho.endsWith('/usuarios/cadastro/')) {
        return _json({'email': ['Já existe uma conta com este e-mail.']}, 400);
      }
      if (!autenticado) return _json({'detail': 'Sem token'}, 401);

      if (caminho.endsWith('/filmes/')) {
        if (falharFilmes) return _json({'detail': 'Erro'}, 500);
        final genero = requisicao.url.queryParameters['genero'];
        final lista = filmes.where((f) => genero == null || f['genero'] == genero).map(_filme).toList();
        return _json(lista, 200);
      }
      if (caminho.endsWith('/generos/')) return _json(['Ação', 'Animação'], 200);
      if (caminho.endsWith('/favoritos/') && requisicao.method == 'GET') {
        return _json([
          for (final entrada in favoritos.entries)
            {
              'id': entrada.value,
              'filme': _filme(filmes.firstWhere((f) => f['id'] == entrada.key)),
              'data_favoritado': '2026-11-26T10:00:00Z',
            },
        ], 200);
      }
      if (caminho.endsWith('/favoritos/') && requisicao.method == 'POST') {
        final filmeId = (jsonDecode(requisicao.body) as Map<String, dynamic>)['filme_id'] as int;
        favoritos[filmeId] = _proximoId++;
        return _json({'id': favoritos[filmeId]}, 201);
      }
      if (caminho.contains('/favoritos/') && requisicao.method == 'DELETE') {
        final id = int.parse(caminho.split('/').where((p) => p.isNotEmpty).last);
        favoritos.removeWhere((_, favoritoId) => favoritoId == id);
        return _json(null, 204);
      }
      return _json({'detail': 'Não encontrado'}, 404);
    });
    return ApiService(cliente: cliente, baseUrl: 'http://teste/api');
  }
}

Future<void> _entrar(WidgetTester tester, {String senha = 'SenhaForte#2026'}) async {
  await tester.enterText(find.byKey(const Key('campo-usuario')), 'ana');
  await tester.enterText(find.byKey(const Key('campo-senha')), senha);
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _abrirApp(WidgetTester tester, _ApiFalsa api) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MangeFlixApp(api: api.criar()));
}

void main() {
  test('Filme.fromJson lê os campos da API', () {
    final filme = Filme.fromJson({..._ApiFalsa.filmes.first, 'favorito_id': 7});
    expect(filme.titulo, 'A Viagem de Chihiro');
    expect(filme.anoLancamento, 2004);
    expect(filme.duracao, '2h');
    expect(filme.notaFormatada, '5');
    expect(filme.favoritado, isTrue);
    expect(filme.comFavorito(null).favoritado, isFalse);
  });

  testWidgets('login valida campos obrigatórios', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();
    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('credenciais inválidas mostram mensagem de erro', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await _entrar(tester, senha: 'errada');
    expect(find.text('Usuário ou senha inválidos.'), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
  });

  testWidgets('login correto abre o catálogo com os filmes da API', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await _entrar(tester);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text('Olá, Ana 👋'), findsOneWidget);
    expect(find.text('A Viagem de Chihiro'), findsOneWidget);
    expect(find.text('Velozes e Furiosos 10'), findsOneWidget);
    expect(find.text('3h'), findsOneWidget); // duração
    expect(find.text('2023'), findsOneWidget); // ano
    expect(find.text('4.5'), findsOneWidget); // nota
  });

  testWidgets('filtro por gênero consulta a API de novo', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await _entrar(tester);
    await tester.tap(find.text('Ação').first);
    await tester.pumpAndSettle();
    expect(find.text('Velozes e Furiosos 10'), findsOneWidget);
    expect(find.text('A Viagem de Chihiro'), findsNothing);
  });

  testWidgets('favoritar pelo coração atualiza o contador e a tela de favoritos', (tester) async {
    final api = _ApiFalsa();
    await _abrirApp(tester, api);
    await _entrar(tester);

    await tester.tap(find.byKey(const Key('coracao-1')));
    await tester.pumpAndSettle();
    expect(api.favoritos.keys, [1]);
    expect(find.text('"A Viagem de Chihiro" foi adicionado aos favoritos!'), findsOneWidget);

    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritosScreen), findsOneWidget);
    expect(find.text('1 filme na sua lista'), findsOneWidget);

    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();
    expect(api.favoritos, isEmpty);
    expect(find.text('Você ainda não tem favoritos'), findsOneWidget);
  });

  testWidgets('erro da API no catálogo mostra mensagem e botão de tentar de novo', (tester) async {
    await _abrirApp(tester, _ApiFalsa(falharFilmes: true));
    await _entrar(tester);
    expect(find.textContaining('Erro no servidor'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  testWidgets('sair volta para a tela de login', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await _entrar(tester);
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.byType(MoviesScreen), findsNothing);
    expect(find.text('Você saiu da sua conta.'), findsOneWidget);
  });

  testWidgets('cadastro mostra o erro do campo devolvido pelo Django', (tester) async {
    await _abrirApp(tester, _ApiFalsa());
    await tester.tap(find.text('Cadastre-se'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('cadastro-nome')), 'Ana');
    await tester.enterText(find.byKey(const Key('cadastro-usuario')), 'ana');
    await tester.enterText(find.byKey(const Key('cadastro-email')), 'ana@exemplo.com');
    await tester.enterText(find.byKey(const Key('cadastro-senha')), 'SenhaForte#2026');
    await tester.enterText(find.byKey(const Key('cadastro-confirmar_senha')), 'SenhaForte#2026');
    final botao = find.widgetWithText(FilledButton, 'Criar conta');
    await tester.ensureVisible(botao);
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(find.text('Já existe uma conta com este e-mail.'), findsOneWidget);
  });
}
