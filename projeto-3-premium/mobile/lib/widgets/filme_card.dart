import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';
import 'marca.dart';

/// Card de filme igual ao `FilmeCard.vue` do site: pôster com o ano, coração de favorito
/// e, abaixo, gênero, título, nota, duração e sinopse.
class FilmeCard extends StatelessWidget {
  const FilmeCard({
    super.key,
    required this.filme,
    required this.aoAlternarFavorito,
    required this.aoAbrir,
    this.ocupado = false,
  });

  final Filme filme;
  final bool ocupado;
  final VoidCallback aoAlternarFavorito;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Card(
      key: Key('filme-${filme.id}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TemaMangeFlix.raio),
        // Diferenciação visual de favorito: borda vermelha.
        side: BorderSide(color: filme.favoritado ? cores.destaque2 : cores.borda, width: 1.5),
      ),
      child: InkWell(
        onTap: aoAbrir,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Poster(url: filme.imagem, titulo: filme.titulo),
                  Positioned(left: 8, bottom: 8, child: _Etiqueta(texto: '${filme.anoLancamento}')),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: BotaoCoracao(filme: filme, ocupado: ocupado, aoTocar: aoAlternarFavorito),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (filme.genero.isNotEmpty) ...[ChipGenero(filme.genero), const SizedBox(height: 6)],
                  Text(
                    filme.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cores.texto, height: 1.2),
                  ),
                  const SizedBox(height: 6),
                  LinhaNotaDuracao(filme: filme),
                  if (filme.sinopse.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      filme.sinopse,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: cores.apagado, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Coração branco que fica em degradê quando o filme está nos favoritos.
class BotaoCoracao extends StatelessWidget {
  const BotaoCoracao({super.key, required this.filme, required this.ocupado, required this.aoTocar});

  final Filme filme;
  final bool ocupado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final ativo = filme.favoritado;
    return Semantics(
      button: true,
      toggled: ativo,
      enabled: !ocupado,
      label: ativo ? 'Remover ${filme.titulo} dos favoritos' : 'Adicionar ${filme.titulo} aos favoritos',
      onTap: ocupado ? null : aoTocar,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: Ink(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ativo ? null : Colors.white.withValues(alpha: 0.92),
            gradient: ativo ? cores.degrade : null,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: InkWell(
            key: Key('coracao-${filme.id}'),
            customBorder: const CircleBorder(),
            onTap: ocupado ? null : aoTocar,
            child: Center(
              child: ocupado
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: ativo ? Colors.white : cores.destaque2),
                    )
                  : Icon(
                      ativo ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 19,
                      color: ativo ? Colors.white : const Color(0xFF33415C),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Imagem do pôster com indicador de carregamento e a inicial do título caso o link falhe.
class Poster extends StatelessWidget {
  const Poster({super.key, required this.url, required this.titulo});

  final String? url;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final reserva = ColoredBox(
      color: cores.superficie2,
      child: Center(
        child: Text(
          titulo.isEmpty ? '?' : titulo[0],
          style: TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: cores.destaque),
        ),
      ),
    );

    final link = url;
    if (link == null || link.isEmpty) return reserva;

    return Image.network(
      link,
      fit: BoxFit.cover,
      semanticLabel: 'Pôster de $titulo',
      // Na web, usa uma tag <img> comum: assim os pôsteres de outros sites aparecem mesmo sem CORS.
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, imagem, progresso) {
        if (progresso == null) return imagem;
        return ColoredBox(
          color: cores.superficie2,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      errorBuilder: (_, _, _) => reserva,
    );
  }
}

/// Pílula azul com o gênero (`.genero` do site).
class ChipGenero extends StatelessWidget {
  const ChipGenero(this.texto, {super.key, this.neutro = false});

  final String texto;
  final bool neutro;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: neutro ? cores.superficie2 : cores.destaqueSuave,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: neutro ? cores.apagado : cores.destaque),
      ),
    );
  }
}

/// "★ 4.5   2h 28min"
class LinhaNotaDuracao extends StatelessWidget {
  const LinhaNotaDuracao({super.key, required this.filme, this.tamanho = 12.5});

  final Filme filme;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final apagado = CoresMangeFlix.of(context).apagado;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (filme.nota != null)
          Semantics(
            label: 'Nota ${filme.notaFormatada} de 5',
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: tamanho + 4, color: TemaMangeFlix.corNota),
                  const SizedBox(width: 2),
                  Text(
                    filme.notaFormatada,
                    style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w700, color: TemaMangeFlix.corNota),
                  ),
                ],
              ),
            ),
          ),
        if (filme.duracao.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule_rounded, size: tamanho + 2, color: apagado),
              const SizedBox(width: 3),
              Text(filme.duracao, style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w600, color: apagado)),
            ],
          ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(999)),
      child: Text(texto, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
    );
  }
}

/// Detalhes do filme (como o `FilmeModal.vue`), abertos ao tocar no card.
///
/// [aoAlternarFavorito] devolve o filme atualizado para a folha mostrar o novo estado.
Future<void> abrirDetalhesDoFilme(
  BuildContext context,
  Filme filme, {
  required Future<Filme> Function(Filme filme) aoAlternarFavorito,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: CoresMangeFlix.of(context).superficie,
    builder: (_) => _DetalhesFilme(filme: filme, aoAlternarFavorito: aoAlternarFavorito),
  );
}

class _DetalhesFilme extends StatefulWidget {
  const _DetalhesFilme({required this.filme, required this.aoAlternarFavorito});

  final Filme filme;
  final Future<Filme> Function(Filme filme) aoAlternarFavorito;

  @override
  State<_DetalhesFilme> createState() => _DetalhesFilmeState();
}

class _DetalhesFilmeState extends State<_DetalhesFilme> {
  late Filme _filme = widget.filme;
  bool _ocupado = false;

  Future<void> _alternar() async {
    setState(() => _ocupado = true);
    final atualizado = await widget.aoAlternarFavorito(_filme);
    if (mounted) {
      setState(() {
        _filme = atualizado;
        _ocupado = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final filme = _filme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(width: 120, height: 180, child: Poster(url: filme.imagem, titulo: filme.titulo)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (filme.genero.isNotEmpty) ChipGenero(filme.genero),
                          ChipGenero('${filme.anoLancamento}', neutro: true),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        filme.titulo,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cores.texto, height: 1.2),
                      ),
                      const SizedBox(height: 10),
                      LinhaNotaDuracao(filme: filme, tamanho: 14),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              filme.sinopse.isEmpty ? 'Sinopse não disponível.' : filme.sinopse,
              style: TextStyle(fontSize: 15, color: cores.apagado, height: 1.5),
            ),
            const SizedBox(height: 20),
            if (filme.favoritado)
              OutlinedButton.icon(
                onPressed: _ocupado ? null : _alternar,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: cores.destaque2,
                  side: BorderSide(color: cores.destaque2.withValues(alpha: 0.5), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('Remover dos favoritos', style: TextStyle(fontWeight: FontWeight.w700)),
              )
            else
              _BotaoDegradeLargo(
                texto: 'Adicionar aos favoritos',
                icone: Icons.favorite_border_rounded,
                aoTocar: _ocupado ? null : _alternar,
              ),
          ],
        ),
      ),
    );
  }
}

class _BotaoDegradeLargo extends StatelessWidget {
  const _BotaoDegradeLargo({required this.texto, required this.icone, required this.aoTocar});

  final String texto;
  final IconData icone;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: aoTocar == null ? 0.7 : 1,
      child: CaixaDegrade(
        child: FilledButton.icon(
          onPressed: aoTocar,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
          ),
          icon: Icon(icone),
          label: Text(texto),
        ),
      ),
    );
  }
}
