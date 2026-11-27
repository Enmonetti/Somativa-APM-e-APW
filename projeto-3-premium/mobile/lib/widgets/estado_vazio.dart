import 'package:flutter/material.dart';

import '../theme.dart';

/// Mensagem centralizada com ícone em degradê, como o `EstadoVazio.vue` do site.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({super.key, required this.titulo, this.texto, this.acao, this.icone = Icons.movie_outlined});

  final String titulo;
  final String? texto;
  final Widget? acao;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: cores.degrade,
              ),
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, color: cores.fundo),
                child: ShaderMask(
                  shaderCallback: (area) => cores.degrade.createShader(area),
                  child: Icon(icone, size: 52, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: cores.texto),
            ),
            if (texto != null) ...[
              const SizedBox(height: 6),
              Text(texto!, textAlign: TextAlign.center, style: TextStyle(color: cores.apagado, height: 1.5)),
            ],
            if (acao != null) ...[const SizedBox(height: 20), acao!],
          ],
        ),
      ),
    );
  }
}

/// Card cinza "esqueleto" exibido enquanto os filmes carregam (`SkeletonCard.vue`).
class CardEsqueleto extends StatelessWidget {
  const CardEsqueleto({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    Widget barra(double largura, double altura) => Container(
          width: largura,
          height: altura,
          decoration: BoxDecoration(color: cores.superficie2, borderRadius: BorderRadius.circular(6)),
        );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 2 / 3, child: ColoredBox(color: cores.superficie2)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                barra(60, 14),
                const SizedBox(height: 8),
                barra(double.infinity, 16),
                const SizedBox(height: 8),
                barra(90, 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
