import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangeflix/main.dart';
import 'package:mangeflix/models/filme.dart';
import 'package:mangeflix/screens/movies_screen.dart';
import 'package:mangeflix/services/api_service.dart';

const _filmesJson = [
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
  {'id': 2, 'titulo': 'Ponyo', 'ano_lancamento': 2006, 'duracao': '2h 18min', 'nota': 3, 'imagem': null},
];

http.Response _json(Object corpo, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json'},
    );

/// API falsa: aceita "ana" / "SenhaForte#2026" e devolve dois filmes.
ApiService _apiFalsa({bool falharFilmes = false}) {
  final cliente = MockClient((requisicao) async {
    final caminho = requisicao.url.path;
    if (caminho.endsWith('/token/')) {
      final corpo = jsonDecode(requisicao.body) as Map<String, dynamic>;
      if (corpo['username'] == 'ana' && corpo['password'] == 'SenhaForte#2026') {
        return _json({'access': 'a', 'refresh': 'r', 'usuario': {'nome': 'Ana'}}, 200);
      }
      return _json({'non_field_errors': ['Usuário ou senha inválidos.']}, 400);
    }
    if (caminho.endsWith('/filmes/')) {
      if (falharFilmes) return _json({'detail': 'Erro'}, 500);
      if (requisicao.headers['Authorization'] != 'Bearer a') return _json({'detail': 'Sem token'}, 401);
      return _json(_filmesJson, 200);
    }
    if (caminho.endsWith('/usuarios/cadastro/')) {
      return _json({'email': ['Já existe uma conta com este e-mail.']}, 400);
    }
    return _json({'detail': 'Não encontrado'}, 404);
  });
  return ApiService(cliente: cliente, baseUrl: 'http://teste/api');
}

Future<void> _entrar(WidgetTester tester, {String senha = 'SenhaForte#2026'}) async {
  await tester.enterText(find.byKey(const Key('campo-usuario')), 'ana');
  await tester.enterText(find.byKey(const Key('campo-senha')), senha);
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  test('Filme.fromJson lê os campos da API', () {
    final filme = Filme.fromJson(_filmesJson.first);
    expect(filme.titulo, 'A Viagem de Chihiro');
    expect(filme.anoLancamento, 2004);
    expect(filme.duracao, '2h');
    expect(filme.notaFormatada, '5');
  });

  testWidgets('login valida campos obrigatórios', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa()));
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();
    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('credenciais inválidas mostram mensagem de erro', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa()));
    await _entrar(tester, senha: 'errada');
    expect(find.text('Usuário ou senha inválidos.'), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
  });

  testWidgets('login correto abre o catálogo com os filmes da API', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa()));
    await _entrar(tester);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text('A Viagem de Chihiro'), findsOneWidget);
    expect(find.text('Ponyo'), findsOneWidget);
    expect(find.text('2h 18min'), findsOneWidget);
    expect(find.text('2006'), findsOneWidget);
  });

  testWidgets('erro da API no catálogo mostra mensagem e botão de tentar novamente', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa(falharFilmes: true)));
    await _entrar(tester);
    expect(find.textContaining('Erro no servidor'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('sair volta para a tela de login', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa()));
    await _entrar(tester);
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.byType(MoviesScreen), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('cadastro mostra o erro do campo devolvido pelo Django', (tester) async {
    await tester.pumpWidget(MangeFlixApp(api: _apiFalsa()));
    await tester.tap(find.text('Não tem conta? Cadastre-se'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('cadastro-nome')), 'Ana');
    await tester.enterText(find.byKey(const Key('cadastro-usuario')), 'ana');
    await tester.enterText(find.byKey(const Key('cadastro-email')), 'ana@exemplo.com');
    await tester.enterText(find.byKey(const Key('cadastro-senha')), 'SenhaForte#2026');
    await tester.enterText(find.byKey(const Key('cadastro-confirmar_senha')), 'SenhaForte#2026');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Cadastrar'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('Já existe uma conta com este e-mail.'), findsOneWidget);
  });
}
