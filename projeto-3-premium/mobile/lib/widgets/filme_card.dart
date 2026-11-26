import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme.dart';

/// Card de um filme: pôster, título, ano, duração e nota. Toque para ver a sinopse.
class FilmeCard extends StatelessWidget {
  const FilmeCard({super.key, required this.filme});

  final Filme filme;

  void _abrirDetalhes(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _DetalhesFilme(filme: filme),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _abrirDetalhes(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Poster(url: filme.imagem, titulo: filme.titulo, largura: 104, altura: 156),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      filme.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (filme.genero.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(filme.genero, style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.primary)),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _Info(icone: Icons.calendar_today_outlined, texto: '${filme.anoLancamento}'),
                        if (filme.duracao.isNotEmpty) _Info(icone: Icons.schedule, texto: filme.duracao),
                      ],
                    ),
                    const SizedBox(height: 10),
                    NotaEstrelas(filme: filme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Imagem do pôster com indicador de carregamento e reserva caso o link falhe.
class Poster extends StatelessWidget {
  const Poster({super.key, required this.url, required this.titulo, required this.largura, required this.altura});

  final String? url;
  final String titulo;
  final double largura;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final reserva = Container(
      width: largura,
      height: altura,
      color: cores.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        titulo.isEmpty ? '?' : titulo[0],
        style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: cores.onPrimaryContainer),
      ),
    );

    final link = url;
    if (link == null || link.isEmpty) return reserva;

    return Image.network(
      link,
      width: largura,
      height: altura,
      fit: BoxFit.cover,
      semanticLabel: 'Pôster de $titulo',
      loadingBuilder: (context, imagem, progresso) {
        if (progresso == null) return imagem;
        return SizedBox(
          width: largura,
          height: altura,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      errorBuilder: (_, _, _) => reserva,
    );
  }
}

class NotaEstrelas extends StatelessWidget {
  const NotaEstrelas({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    final nota = filme.nota ?? 0;
    return Semantics(
      label: 'Nota ${filme.notaFormatada} de 5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                nota >= i
                    ? Icons.star_rounded
                    : nota >= i - 0.5
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded,
                size: 20,
                color: TemaMangeFlix.corNota,
              ),
            const SizedBox(width: 6),
            Text(filme.notaFormatada, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: cor),
        const SizedBox(width: 4),
        Text(texto, style: TextStyle(color: cor)),
      ],
    );
  }
}

class _DetalhesFilme extends StatelessWidget {
  const _DetalhesFilme({required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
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
                  borderRadius: BorderRadius.circular(12),
                  child: Poster(url: filme.imagem, titulo: filme.titulo, largura: 120, altura: 180),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(filme.titulo, style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(
                        [
                          if (filme.genero.isNotEmpty) filme.genero,
                          '${filme.anoLancamento}',
                          if (filme.duracao.isNotEmpty) filme.duracao,
                        ].join(' • '),
                        style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 10),
                      NotaEstrelas(filme: filme),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              filme.sinopse.isEmpty ? 'Sinopse não disponível.' : filme.sinopse,
              style: tema.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
