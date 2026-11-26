import 'package:flutter/material.dart';

/// Moldura das telas de login e cadastro: centraliza o formulário e limita a largura
/// (fica bom no celular, no tablet e na web).
class TelaFormulario extends StatelessWidget {
  const TelaFormulario({super.key, required this.titulo, required this.subtitulo, required this.filhos});

  final String titulo;
  final String subtitulo;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.movie_filter_rounded, size: 56, color: tema.colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  'MangeFlix',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 24),
                Text(titulo, style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitulo, style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                ...filhos,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Faixa vermelha com a mensagem de erro geral do formulário.
class MensagemErro extends StatelessWidget {
  const MensagemErro(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cores.errorContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: cores.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(mensagem, style: TextStyle(color: cores.onErrorContainer))),
        ],
      ),
    );
  }
}

/// Botão principal que mostra um indicador de carregamento enquanto a requisição acontece.
class BotaoCarregando extends StatelessWidget {
  const BotaoCarregando({super.key, required this.texto, required this.carregando, required this.aoPressionar});

  final String texto;
  final bool carregando;
  final VoidCallback aoPressionar;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: carregando ? null : aoPressionar,
      child: carregando
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
          : Text(texto),
    );
  }
}
