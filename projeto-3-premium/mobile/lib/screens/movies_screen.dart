import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../widgets/filme_card.dart';
import 'login_screen.dart';

/// Catálogo de filmes: consulta GET /api/filmes/ e exibe os filmes em uma ListView de Cards.
///
/// Os filmes são buscados na API sempre que a tela é criada (initState), inclusive depois
/// que o aplicativo é reiniciado — nada fica em cache local.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  List<Filme> _filmes = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarFilmes();
  }

  Future<void> _carregarFilmes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await widget.api.listarFilmes();
      if (!mounted) return;
      setState(() => _filmes = filmes);
    } on SessaoExpiradaException catch (erro) {
      _voltarParaLogin(aviso: erro.mensagem);
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _voltarParaLogin({String? aviso}) {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(api: widget.api, aviso: aviso)),
      (_) => false,
    );
  }

  void _sair() {
    widget.api.logout();
    _voltarParaLogin(aviso: 'Você saiu da sua conta.');
  }

  @override
  Widget build(BuildContext context) {
    final nome = widget.api.nomeUsuario;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de filmes'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _carregarFilmes,
          ),
          IconButton(tooltip: 'Sair', icon: const Icon(Icons.logout), onPressed: _sair),
        ],
        bottom: nome == null || nome.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(28),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('Olá, $nome!', style: Theme.of(context).textTheme.bodyMedium),
                ),
              ),
      ),
      body: _conteudo(),
    );
  }

  Widget _conteudo() {
    if (_carregando && _filmes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Carregando filmes...'),
          ],
        ),
      );
    }

    if (_erro != null && _filmes.isEmpty) {
      return _EstadoTela(
        icone: Icons.cloud_off_rounded,
        mensagem: _erro!,
        acao: FilledButton.icon(
          onPressed: _carregarFilmes,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar novamente'),
        ),
      );
    }

    if (_filmes.isEmpty) {
      return const _EstadoTela(icone: Icons.movie_outlined, mensagem: 'Nenhum filme cadastrado ainda.');
    }

    return RefreshIndicator(
      onRefresh: _carregarFilmes,
      child: Column(
        children: [
          if (_carregando) const LinearProgressIndicator(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                // Em telas largas (tablet/web) a lista não fica esticada demais.
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.builder(
                  key: const Key('lista-filmes'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  itemCount: _filmes.length,
                  itemBuilder: (context, indice) => FilmeCard(filme: _filmes[indice]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoTela extends StatelessWidget {
  const _EstadoTela({required this.icone, required this.mensagem, this.acao});

  final IconData icone;
  final String mensagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(mensagem, textAlign: TextAlign.center),
            if (acao != null) ...[const SizedBox(height: 20), acao!],
          ],
        ),
      ),
    );
  }
}
