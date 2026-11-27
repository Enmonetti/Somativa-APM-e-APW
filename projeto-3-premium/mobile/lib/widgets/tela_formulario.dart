import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme.dart';
import 'marca.dart';

/// Moldura das telas de login e cadastro, igual ao `AuthShell.vue` do site:
/// círculos coloridos desfocados no fundo, botão de tema e um cartão central com a logo.
class TelaFormulario extends StatelessWidget {
  const TelaFormulario({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.filhos,
    this.rodape,
    this.aoVoltar,
  });

  final String titulo;
  final String subtitulo;
  final List<Widget> filhos;
  final Widget? rodape;
  final VoidCallback? aoVoltar;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final escuro = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        const _Circulo(cor: Color(0xFF1D4ED8), tamanho: 420, topo: -140, esquerda: -120),
        const _Circulo(cor: Color(0xFFDC2626), tamanho: 380, base: -140, direita: -100),
        const _Circulo(cor: Color(0xFF38BDF8), tamanho: 260, topo: 320, direita: -60, opacidade: 0.3),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 56, 16, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  decoration: BoxDecoration(
                    color: cores.superficie.withValues(alpha: escuro ? 0.88 : 0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cores.borda),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: escuro ? 0.5 : 0.12), blurRadius: 50, offset: const Offset(0, 20)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(alignment: Alignment.centerLeft, child: Marca(tamanho: 40)),
                      const SizedBox(height: 22),
                      Text(
                        titulo,
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cores.texto, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitulo, style: TextStyle(color: cores.apagado, fontSize: 15)),
                      const SizedBox(height: 22),
                      ...filhos,
                      if (rodape != null) ...[const SizedBox(height: 16), Center(child: rodape!)],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                if (aoVoltar != null)
                  _BotaoRedondo(icone: Icons.arrow_back_rounded, dica: 'Voltar para o login', aoTocar: aoVoltar!),
                const Spacer(),
                _BotaoRedondo(
                  icone: escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  dica: escuro ? 'Mudar para o tema claro' : 'Mudar para o tema escuro',
                  aoTocar: () => alternarTema(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({
    required this.cor,
    required this.tamanho,
    this.topo,
    this.base,
    this.esquerda,
    this.direita,
    this.opacidade = 0.42,
  });

  final Color cor;
  final double tamanho;
  final double? topo, base, esquerda, direita;
  final double opacidade;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: topo,
      bottom: base,
      left: esquerda,
      right: direita,
      child: IgnorePointer(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
          child: Container(
            width: tamanho,
            height: tamanho,
            decoration: BoxDecoration(shape: BoxShape.circle, color: cor.withValues(alpha: opacidade)),
          ),
        ),
      ),
    );
  }
}

class _BotaoRedondo extends StatelessWidget {
  const _BotaoRedondo({required this.icone, required this.dica, required this.aoTocar});

  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return IconButton(
      tooltip: dica,
      onPressed: aoTocar,
      style: IconButton.styleFrom(
        backgroundColor: cores.superficie,
        foregroundColor: cores.texto,
        side: BorderSide(color: cores.borda),
      ),
      icon: Icon(icone),
    );
  }
}

/// Caixa de aviso (erro ou sucesso), igual ao `.alerta` do site.
class MensagemErro extends StatelessWidget {
  const MensagemErro(this.mensagem, {super.key, this.sucesso = false, this.acao});

  final String mensagem;
  final bool sucesso;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final cor = sucesso
        ? (escuro ? const Color(0xFF34D399) : const Color(0xFF059669))
        : (escuro ? const Color(0xFFF87171) : const Color(0xFFB91C1C));
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(sucesso ? Icons.check_circle_outline : Icons.error_outline, color: cor, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(mensagem, style: TextStyle(color: cor, fontWeight: FontWeight.w600))),
          ?acao,
        ],
      ),
    );
  }
}

/// Botão principal em degradê (como o `.btn-primario` do site), com indicador de carregamento.
class BotaoCarregando extends StatelessWidget {
  const BotaoCarregando({
    super.key,
    required this.texto,
    required this.carregando,
    required this.aoPressionar,
    this.icone,
  });

  final String texto;
  final bool carregando;
  final VoidCallback aoPressionar;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Opacity(
      opacity: carregando ? 0.75 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: cores.degrade,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: cores.destaque.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: FilledButton(
          onPressed: carregando ? null : aoPressionar,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
          ),
          child: carregando
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icone != null) ...[Icon(icone, size: 20), const SizedBox(width: 8)],
                    Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
                  ],
                ),
        ),
      ),
    );
  }
}
