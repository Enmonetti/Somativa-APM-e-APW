import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/filme_card.dart';
import '../widgets/tela_formulario.dart';

/// "Meus favoritos" (igual ao `FavoritosView.vue`): GET /api/favoritos/ e remoção com DELETE.
class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({
    super.key,
    required this.api,
    required this.aoSessaoExpirada,
    required this.aoExplorarCatalogo,
  });

  final ApiService api;
  final VoidCallback aoSessaoExpirada;
  final VoidCallback aoExplorarCatalogo;

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  List<Favorito> _favoritos = [];
  bool _carregando = true;
  String? _erro;
  final Set<int> _ocupados = {};

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final favoritos = await widget.api.listarFavoritos();
      if (mounted) setState(() => _favoritos = favoritos);
    } on SessaoExpiradaException {
      widget.aoSessaoExpirada();
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _remover(Favorito favorito) async {
    setState(() => _ocupados.add(favorito.id));
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.api.removerFavorito(favorito.id);
      if (!mounted) return;
      setState(() => _favoritos = _favoritos.where((f) => f.id != favorito.id).toList());
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('"${favorito.filme.titulo}" foi removido dos favoritos.')));
    } on SessaoExpiradaException {
      widget.aoSessaoExpirada();
    } on ApiException catch (erro) {
      messenger.showSnackBar(SnackBar(content: Text(erro.mensagem)));
    } finally {
      if (mounted) setState(() => _ocupados.remove(favorito.id));
    }
  }

  String get _subtitulo {
    if (_carregando) return 'Carregando…';
    final total = _favoritos.length;
    if (total == 0) return 'Sua lista está vazia.';
    return total == 1 ? '1 filme na sua lista' : '$total filmes na sua lista';
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final margem = MediaQuery.sizeOf(context).width >= 600 ? 32.0 : 16.0;
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        key: const Key('lista-favoritos'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(margem, 20, margem, 24),
        children: [
          Text(
            'Meus favoritos',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cores.texto, letterSpacing: -0.5),
          ),
          const SizedBox(height: 2),
          Text(_subtitulo, style: TextStyle(color: cores.apagado, fontSize: 15)),
          const SizedBox(height: 20),
          ..._conteudo(),
        ],
      ),
    );
  }

  List<Widget> _conteudo() {
    final cores = CoresMangeFlix.of(context);

    if (_erro != null) {
      return [
        MensagemErro(_erro!, acao: TextButton(onPressed: _carregar, child: const Text('Tentar de novo'))),
      ];
    }

    if (_carregando) {
      return [
        for (var i = 0; i < 3; i++)
          Container(
            height: 130,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: cores.superficie2, borderRadius: BorderRadius.circular(TemaMangeFlix.raio)),
          ),
      ];
    }

    if (_favoritos.isEmpty) {
      return [
        EstadoVazio(
          icone: Icons.favorite_border_rounded,
          titulo: 'Você ainda não tem favoritos',
          texto: 'Explore o catálogo e toque no coração dos filmes que você mais gosta.',
          acao: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: BotaoCarregando(
              texto: 'Explorar catálogo',
              icone: Icons.movie_rounded,
              carregando: false,
              aoPressionar: widget.aoExplorarCatalogo,
            ),
          ),
        ),
      ];
    }

    return [
      for (final favorito in _favoritos)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ItemFavorito(
            favorito: favorito,
            ocupado: _ocupados.contains(favorito.id),
            aoRemover: () => _remover(favorito),
          ),
        ),
    ];
  }
}

class _ItemFavorito extends StatelessWidget {
  const _ItemFavorito({required this.favorito, required this.ocupado, required this.aoRemover});

  final Favorito favorito;
  final bool ocupado;
  final VoidCallback aoRemover;

  static String _data(DateTime data) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(data.day)}/${dois(data.month)}/${data.year}';
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final filme = favorito.filme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(width: 74, height: 111, child: Poster(url: filme.imagem, titulo: filme.titulo)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cores.texto),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (filme.genero.isNotEmpty) ChipGenero(filme.genero),
                      ChipGenero('${filme.anoLancamento}', neutro: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinhaNotaDuracao(filme: filme),
                  if (filme.sinopse.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      filme.sinopse,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: cores.apagado, height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Adicionado em ${_data(favorito.dataFavoritado)}',
                          style: TextStyle(fontSize: 12, color: cores.apagado),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: ocupado ? null : aoRemover,
                        style: TextButton.styleFrom(
                          foregroundColor: cores.destaque2,
                          backgroundColor: cores.destaque2.withValues(alpha: 0.1),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: ocupado
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.close_rounded, size: 16),
                        label: Text(
                          'Remover',
                          semanticsLabel: 'Remover ${filme.titulo} dos favoritos',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
