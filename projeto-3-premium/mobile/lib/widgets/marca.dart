import 'package:flutter/material.dart';

import '../theme.dart';

/// Logo igual ao do site: quadrado "M" em degradê + "Mange**Flix**".
class Marca extends StatelessWidget {
  const Marca({super.key, this.tamanho = 38});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: tamanho,
          height: tamanho,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: cores.degrade,
            borderRadius: BorderRadius.circular(tamanho * 0.32),
            boxShadow: [BoxShadow(color: cores.destaque.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Text(
            'M',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: tamanho * 0.5),
          ),
        ),
        SizedBox(width: tamanho * 0.3),
        Text.rich(
          TextSpan(
            text: 'Mange',
            style: TextStyle(fontSize: tamanho * 0.55, fontWeight: FontWeight.w500, color: cores.texto),
            children: [
              TextSpan(text: 'Flix', style: TextStyle(fontWeight: FontWeight.w800, color: cores.destaque2)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fundo com degradê usado em botões, chips ativos e no coração favoritado.
class CaixaDegrade extends StatelessWidget {
  const CaixaDegrade({super.key, required this.child, this.raio = 12, this.padding});

  final Widget child;
  final double raio;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: CoresMangeFlix.of(context).degrade, borderRadius: BorderRadius.circular(raio)),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}
