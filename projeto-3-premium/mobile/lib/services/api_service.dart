import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/filme.dart';

/// Erro amigável para mostrar na tela.
///
/// [campos] traz os erros por campo devolvidos pelo Django (ex.: {"email": "Já existe..."}).
class ApiException implements Exception {
  ApiException(this.mensagem, {this.campos = const {}});

  final String mensagem;
  final Map<String, String> campos;

  @override
  String toString() => mensagem;
}

/// O token expirou e não foi possível renová-lo: o usuário precisa entrar de novo.
class SessaoExpiradaException extends ApiException {
  SessaoExpiradaException() : super('Sua sessão expirou. Entre novamente.');
}

/// Toda a comunicação HTTP com a API Django REST Framework.
class ApiService {
  ApiService({http.Client? cliente, String? baseUrl})
      : _cliente = cliente ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _cliente;
  final String _baseUrl;

  String? _tokenAcesso;
  String? _tokenRenovacao;
  String? nomeUsuario;
  String? emailUsuario;

  bool get autenticado => _tokenAcesso != null;

  Uri _url(String caminho) => Uri.parse('$_baseUrl$caminho');

  // ------------------------------------------------------------------ autenticação

  /// POST /api/token/ — valida usuário e senha e guarda o token JWT.
  Future<void> login(String usuario, String senha) async {
    final resposta = await _enviar(
      () => _cliente.post(
        _url('/token/'),
        headers: _cabecalhos(),
        body: jsonEncode({'username': usuario.trim(), 'password': senha}),
      ),
    );
    final dados = _lerJson(resposta);
    if (resposta.statusCode != 200) {
      throw _erroDaResposta(resposta, padrao: 'Usuário ou senha inválidos.');
    }
    _tokenAcesso = dados['access'] as String;
    _tokenRenovacao = dados['refresh'] as String;
    final usuarioJson = dados['usuario'] as Map<String, dynamic>?;
    nomeUsuario = usuarioJson?['nome'] as String?;
    emailUsuario = usuarioJson?['email'] as String?;
  }

  /// POST /api/usuarios/cadastro/ — cria a conta e devolve a mensagem de sucesso.
  Future<String> cadastrar({
    required String nome,
    required String usuario,
    required String email,
    required String senha,
    required String confirmarSenha,
  }) async {
    final resposta = await _enviar(
      () => _cliente.post(
        _url('/usuarios/cadastro/'),
        headers: _cabecalhos(),
        body: jsonEncode({
          'nome': nome.trim(),
          'usuario': usuario.trim(),
          'email': email.trim(),
          'senha': senha,
          'confirmar_senha': confirmarSenha,
        }),
      ),
    );
    if (resposta.statusCode != 201) {
      throw _erroDaResposta(resposta, padrao: 'Não foi possível criar a conta.');
    }
    return (_lerJson(resposta)['mensagem'] as String?) ?? 'Conta criada com sucesso!';
  }

  void logout() {
    _tokenAcesso = null;
    _tokenRenovacao = null;
    nomeUsuario = null;
    emailUsuario = null;
  }

  // ------------------------------------------------------------------ filmes

  /// GET /api/filmes/ — sempre busca na API (sem cache), então a lista está atualizada a cada abertura.
  ///
  /// [busca], [genero] e [ordem] usam os filtros do DRF (`?search=`, `?genero=`, `?ordering=`).
  Future<List<Filme>> listarFilmes({String? busca, String? genero, String ordem = 'titulo'}) async {
    final parametros = {
      if (busca != null && busca.trim().isNotEmpty) 'search': busca.trim(),
      if (genero != null && genero.isNotEmpty) 'genero': genero,
      'ordering': ordem,
    };
    final resposta = await _autenticado('GET', '/filmes/', parametros: parametros);
    _verificar(resposta, 200, 'Não foi possível carregar os filmes.');
    return _lerLista(resposta).map((item) => Filme.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// GET /api/generos/
  Future<List<String>> listarGeneros() async {
    final resposta = await _autenticado('GET', '/generos/');
    _verificar(resposta, 200, 'Não foi possível carregar os gêneros.');
    return _lerLista(resposta).cast<String>();
  }

  // ------------------------------------------------------------------ favoritos

  /// GET /api/favoritos/ — somente os favoritos do usuário do token.
  Future<List<Favorito>> listarFavoritos() async {
    final resposta = await _autenticado('GET', '/favoritos/');
    _verificar(resposta, 200, 'Não foi possível carregar seus favoritos.');
    return _lerLista(resposta).map((item) => Favorito.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// POST /api/favoritos/ — devolve o id do favorito criado.
  Future<int> favoritar(int filmeId) async {
    final resposta = await _autenticado('POST', '/favoritos/', corpo: {'filme_id': filmeId});
    _verificar(resposta, 201, 'Não foi possível favoritar o filme.');
    return _lerJson(resposta)['id'] as int;
  }

  /// DELETE /api/favoritos/{id}/
  Future<void> removerFavorito(int favoritoId) async {
    final resposta = await _autenticado('DELETE', '/favoritos/$favoritoId/');
    _verificar(resposta, 204, 'Não foi possível remover o favorito.');
  }

  // ------------------------------------------------------------------ auxiliares

  /// Requisição com o token JWT. Se o token expirou (401), renova uma vez e repete.
  Future<http.Response> _autenticado(
    String metodo,
    String caminho, {
    Map<String, String>? parametros,
    Object? corpo,
  }) async {
    Future<http.Response> enviar() {
      final requisicao = http.Request(metodo, _url(caminho).replace(queryParameters: parametros))
        ..headers.addAll(_cabecalhos(comToken: true));
      if (corpo != null) requisicao.body = jsonEncode(corpo);
      return _enviar(() async => http.Response.fromStream(await _cliente.send(requisicao)));
    }

    var resposta = await enviar();
    if (resposta.statusCode == 401 && await _renovarToken()) {
      resposta = await enviar();
    }
    if (resposta.statusCode == 401) {
      logout();
      throw SessaoExpiradaException();
    }
    return resposta;
  }

  void _verificar(http.Response resposta, int statusEsperado, String mensagemPadrao) {
    if (resposta.statusCode != statusEsperado) {
      throw _erroDaResposta(resposta, padrao: mensagemPadrao);
    }
  }

  List<dynamic> _lerLista(http.Response resposta) {
    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    return dados is List ? dados : const [];
  }

  /// POST /api/token/refresh/ — troca o refresh token por um novo access token.
  Future<bool> _renovarToken() async {
    final refresh = _tokenRenovacao;
    if (refresh == null) return false;
    final resposta = await _enviar(
      () => _cliente.post(
        _url('/token/refresh/'),
        headers: _cabecalhos(),
        body: jsonEncode({'refresh': refresh}),
      ),
    );
    if (resposta.statusCode != 200) return false;
    _tokenAcesso = _lerJson(resposta)['access'] as String;
    return true;
  }

  Map<String, String> _cabecalhos({bool comToken = false}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (comToken && _tokenAcesso != null) 'Authorization': 'Bearer $_tokenAcesso',
    };
  }

  /// Executa a requisição convertendo falhas de rede/tempo em mensagens claras.
  Future<http.Response> _enviar(Future<http.Response> Function() requisicao) async {
    try {
      return await requisicao().timeout(ApiConfig.tempoLimite);
    } on TimeoutException {
      throw ApiException('A API demorou demais para responder. Tente novamente.');
    } catch (_) {
      throw ApiException(
        'Não foi possível conectar à API ($_baseUrl). '
        'Verifique se o servidor Django está rodando.',
      );
    }
  }

  Map<String, dynamic> _lerJson(http.Response resposta) {
    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      return dados is Map<String, dynamic> ? dados : {};
    } on FormatException {
      return {};
    }
  }

  /// Converte o formato de erro do DRF em [ApiException].
  ///
  /// O DRF devolve `{"detail": "..."}`, `{"non_field_errors": [...]}` ou `{"campo": ["..."]}`.
  ApiException _erroDaResposta(http.Response resposta, {required String padrao}) {
    if (resposta.statusCode == 429) {
      return ApiException('Muitas tentativas. Aguarde um minuto e tente novamente.');
    }
    if (resposta.statusCode == 404) {
      return ApiException('Item não encontrado. Atualize a tela.');
    }
    if (resposta.statusCode >= 500) {
      return ApiException('Erro no servidor (${resposta.statusCode}). Tente mais tarde.');
    }

    final dados = _lerJson(resposta);
    String? geral;
    final campos = <String, String>{};
    dados.forEach((chave, valor) {
      final texto = valor is List ? valor.join(' ') : valor.toString();
      if (chave == 'detail' || chave == 'non_field_errors') {
        geral = texto;
      } else {
        campos[chave] = texto;
      }
    });

    final mensagem = geral ?? (campos.isNotEmpty ? 'Corrija os campos destacados.' : padrao);
    return ApiException(mensagem, campos: campos);
  }
}
