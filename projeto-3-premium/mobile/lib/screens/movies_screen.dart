import 'dart:async';

import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/filme_card.dart';
import '../widgets/tela_formulario.dart';

/// Catálogo de filmes (igual ao `FilmesView.vue` do site): saudação, busca, ordenação,
/// filtro por gênero e os filmes em cards.
///
/// Consulta GET /api/filmes/ no initState — ou seja, sempre que a tela é criada, inclusive
/// depois que o app é reiniciado. Nada fica em cache local.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.api, required this.aoSessaoExpirada});

  final ApiService api;
  final VoidCallback aoSessaoExpirada;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  static const opcoesDeOrdem = {
    'titulo': 'Título (A → Z)',
    '-titulo': 'Título (Z → A)',
    '-ano_lancamento': 'Mais recentes',
    'ano_lancamento': 'Mais antigos',
  };

  /// Texto curto mostrado no botão fechado (cabe no celular).
  static const rotulosCurtosDeOrdem = ['A → Z', 'Z → A', 'Recentes', 'Antigos'];

  final _busca = TextEditingController();
  List<Filme> _filmes = [];
  List<String> _generos = [];
  String _generoAtivo = '';
  String _ordem = 'titulo';
  bool _carregando = true;
  String? _erro;
  final Set<int> _ocupados = {};

  Timer? _esperaDaBusca;
  int _numeroDaRequisicao = 0;

  bool get _filtrando => _busca.text.trim().isNotEmpty || _generoAtivo.isNotEmpty;
  int get _totalFavoritos => _filmes.where((filme) => filme.favoritado).length;

  @override
  void initState() {
    super.initState();
    _carregarFilmes();
    _carregarGeneros();
  }

  @override
  void dispose() {
    _esperaDaBusca?.cancel();
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregarFilmes() async {
    final minhaRequisicao = ++_numeroDaRequisicao;
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await widget.api.listarFilmes(busca: _busca.text, genero: _generoAtivo, ordem: _ordem);
      if (!mounted || minhaRequisicao != _numeroDaRequisicao) return; // chegou uma resposta mais nova
      setState(() => _filmes = filmes);
    } on SessaoExpiradaException {
      widget.aoSessaoExpirada();
    } on ApiException catch (erro) {
      if (mounted && minhaRequisicao == _numeroDaRequisicao) setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted && minhaRequisicao == _numeroDaRequisicao) setState(() => _carregando = false);
    }
  }

  Future<void> _carregarGeneros() async {
    try {
      final generos = await widget.api.listarGeneros();
      if (mounted) setState(() => _generos = generos.where((g) => g.isNotEmpty).toList());
    } on ApiException {
      // Sem gêneros, só não mostramos os filtros.
    }
  }

  void _aoDigitarBusca(String _) {
    setState(() {}); // atualiza o botão de limpar
    _esperaDaBusca?.cancel();
    _esperaDaBusca = Timer(const Duration(milliseconds: 300), _carregarFilmes);
  }

  void _escolherGenero(String genero) {
    setState(() => _generoAtivo = genero);
    _carregarFilmes();
  }

  void _limparFiltros() {
    _busca.clear();
    _escolherGenero('');
  }

  void _avisar(String texto, {bool erro = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: erro ? CoresMangeFlix.of(context).destaque2 : null),
    );
  }

  /// POST ou DELETE em /api/favoritos/ e atualiza o card. Devolve o filme atualizado.
  Future<Filme> _alternarFavorito(Filme filme) async {
    if (_ocupados.contains(filme.id)) return filme;
    setState(() => _ocupados.add(filme.id));
    try {
      final Filme atualizado;
      if (filme.favoritado) {
        await widget.api.removerFavorito(filme.favoritoId!);
        atualizado = filme.comFavorito(null);
        _avisar('"${filme.titulo}" foi removido dos favoritos.');
      } else {
        atualizado = filme.comFavorito(await widget.api.favoritar(filme.id));
        _avisar('"${filme.titulo}" foi adicionado aos favoritos!');
      }
      if (mounted) {
        setState(() => _filmes = [for (final f in _filmes) f.id == filme.id ? atualizado : f]);
      }
      return atualizado;
    } on SessaoExpiradaException {
      widget.aoSessaoExpirada();
      return filme;
    } on ApiException catch (erro) {
      _avisar(erro.mensagem, erro: true);
      return filme;
    } finally {
      if (mounted) setState(() => _ocupados.remove(filme.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final margem = limites.maxWidth >= 600 ? 32.0 : 16.0;
        return RefreshIndicator(
          onRefresh: _carregarFilmes,
          child: ListView(
            key: const Key('lista-filmes'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(margem, 20, margem, 24),
            children: [
              _cabecalho(),
              const SizedBox(height: 18),
              _ferramentas(),
              if (_generos.isNotEmpty) ...[const SizedBox(height: 14), _chipsDeGenero()],
              const SizedBox(height: 18),
              _conteudo(limites.maxWidth - margem * 2),
            ],
          ),
        );
      },
    );
  }

  Widget _cabecalho() {
    final cores = CoresMangeFlix.of(context);
    final primeiroNome = (widget.api.nomeUsuario ?? '').split(' ').first;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              primeiroNome.isEmpty ? 'Olá! 👋' : 'Olá, $primeiroNome 👋',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cores.texto, letterSpacing: -0.5),
            ),
            const SizedBox(height: 2),
            Text('O que vamos assistir hoje?', style: TextStyle(color: cores.apagado, fontSize: 15)),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Contador(numero: _filmes.length, singular: 'filme', plural: 'filmes'),
            const SizedBox(width: 8),
            _Contador(numero: _totalFavoritos, singular: 'favorito', plural: 'favoritos', destaque: true),
          ],
        ),
      ],
    );
  }

  Widget _ferramentas() {
    final cores = CoresMangeFlix.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('campo-busca'),
            controller: _busca,
            onChanged: _aoDigitarBusca,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar por título, gênero…',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _busca.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _busca.clear();
                        _aoDigitarBusca('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: cores.superficie,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cores.borda, width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _ordem,
              borderRadius: BorderRadius.circular(12),
              icon: Icon(Icons.swap_vert_rounded, color: cores.apagado),
              style: TextStyle(color: cores.texto, fontWeight: FontWeight.w600, fontSize: 14),
              dropdownColor: cores.superficie,
              selectedItemBuilder: (_) => [
                for (final rotulo in rotulosCurtosDeOrdem)
                  Center(child: Text(rotulo, style: TextStyle(color: cores.texto))),
              ],
              items: [
                for (final opcao in opcoesDeOrdem.entries) DropdownMenuItem(value: opcao.key, child: Text(opcao.value)),
              ],
              onChanged: (valor) {
                if (valor == null) return;
                setState(() => _ordem = valor);
                _carregarFilmes();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _chipsDeGenero() {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final genero in ['', ..._generos])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _ChipFiltro(
                texto: genero.isEmpty ? 'Todos' : genero,
                ativo: _generoAtivo == genero,
                aoTocar: () => _escolherGenero(genero),
              ),
            ),
        ],
      ),
    );
  }

  Widget _conteudo(double largura) {
    if (_carregando && _filmes.isEmpty) {
      return Semantics(
        label: 'Carregando filmes',
        child: _Grade(largura: largura, itens: List.generate(6, (_) => const CardEsqueleto())),
      );
    }

    if (_erro != null && _filmes.isEmpty) {
      return MensagemErro(
        _erro!,
        acao: TextButton(onPressed: _carregarFilmes, child: const Text('Tentar de novo')),
      );
    }

    if (_filmes.isEmpty) {
      return EstadoVazio(
        titulo: _filtrando ? 'Nenhum filme encontrado' : 'O catálogo está vazio',
        texto: _filtrando
            ? 'Tente outro termo de busca ou outro gênero.'
            : 'Cadastre filmes pelo Django Admin ou rode o comando seed_filmes.',
        acao: _filtrando ? OutlinedButton(onPressed: _limparFiltros, child: const Text('Limpar filtros')) : null,
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: _carregando ? 0.55 : 1,
      child: _Grade(
        largura: largura,
        itens: [
          for (final filme in _filmes)
            FilmeCard(
              filme: filme,
              ocupado: _ocupados.contains(filme.id),
              aoAlternarFavorito: () => _alternarFavorito(filme),
              aoAbrir: () => abrirDetalhesDoFilme(context, filme, aoAlternarFavorito: _alternarFavorito),
            ),
        ],
      ),
    );
  }
}

/// Grade responsiva como a do site: 2 colunas no celular e cards de ~210 px em telas largas.
class _Grade extends StatelessWidget {
  const _Grade({required this.largura, required this.itens});

  final double largura;
  final List<Widget> itens;

  @override
  Widget build(BuildContext context) {
    final espaco = largura >= 600 ? 20.0 : 12.0;
    final colunas = ((largura + espaco) / (210 + espaco)).floor().clamp(2, 6);
    return Column(
      children: [
        for (var inicio = 0; inicio < itens.length; inicio += colunas)
          Padding(
            padding: EdgeInsets.only(bottom: espaco),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var coluna = 0; coluna < colunas; coluna++) ...[
                    if (coluna > 0) SizedBox(width: espaco),
                    Expanded(
                      child: inicio + coluna < itens.length ? itens[inicio + coluna] : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({required this.numero, required this.singular, required this.plural, this.destaque = false});

  final int numero;
  final String singular;
  final String plural;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final cor = destaque ? cores.destaque2 : cores.apagado;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: destaque ? cores.destaque2.withValues(alpha: 0.1) : cores.superficie,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: destaque ? cores.destaque2.withValues(alpha: 0.3) : cores.borda),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$numero ', style: TextStyle(fontWeight: FontWeight.w800, color: destaque ? cor : cores.texto)),
            TextSpan(text: numero == 1 ? singular : plural),
          ],
        ),
        style: TextStyle(color: cor, fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  const _ChipFiltro({required this.texto, required this.ativo, required this.aoTocar});

  final String texto;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final rotulo = Text(
      texto,
      style: TextStyle(color: ativo ? Colors.white : cores.apagado, fontWeight: FontWeight.w600, fontSize: 13.5),
    );
    return Semantics(
      button: true,
      selected: ativo,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: ativo ? cores.degrade : null,
            color: ativo ? null : cores.superficie,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: ativo ? Colors.transparent : cores.borda, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: aoTocar,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: rotulo),
          ),
        ),
      ),
    );
  }
}
