import 'package:flutter/material.dart';

/// Tema claro/escuro escolhido pelo usuário (botão "Tema"). Começa seguindo o sistema.
final ValueNotifier<ThemeMode> modoDoTema = ValueNotifier(ThemeMode.system);

void alternarTema(BuildContext context) {
  final escuroAgora = Theme.of(context).brightness == Brightness.dark;
  modoDoTema.value = escuroAgora ? ThemeMode.light : ThemeMode.dark;
}

/// As mesmas cores do site (frontend/src/style.css), para o app e o site ficarem iguais.
@immutable
class CoresMangeFlix extends ThemeExtension<CoresMangeFlix> {
  const CoresMangeFlix({
    required this.fundo,
    required this.superficie,
    required this.superficie2,
    required this.borda,
    required this.texto,
    required this.apagado,
    required this.destaque,
    required this.destaque2,
    required this.destaqueSuave,
    required this.degrade,
    required this.fundoDegrade,
  });

  final Color fundo; // --bg
  final Color superficie; // --surface
  final Color superficie2; // --surface-2
  final Color borda; // --border
  final Color texto; // --text
  final Color apagado; // --muted
  final Color destaque; // --accent (azul)
  final Color destaque2; // --accent-2 (vermelho)
  final Color destaqueSuave; // --accent-soft
  final Gradient degrade; // --gradient
  final Gradient fundoDegrade; // fundo colorido das telas (body do site)

  static const claro = CoresMangeFlix(
    fundo: Color(0xFFF3F6FC),
    superficie: Colors.white,
    superficie2: Color(0xFFEAF0FA),
    borda: Color(0xFFD9E2F1),
    texto: Color(0xFF0F1B33),
    apagado: Color(0xFF5A6680),
    destaque: Color(0xFF1D4ED8),
    destaque2: Color(0xFFDC2626),
    destaqueSuave: Color(0xFFE0E9FF),
    degrade: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFFDC2626)],
      stops: [0, 0.45, 1],
    ),
    fundoDegrade: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD6E2FF), Color(0xFFEFF3FD), Color(0xFFF3F1FB), Color(0xFFFDE4E4)],
      stops: [0, 0.4, 0.7, 1],
    ),
  );

  static const escuro = CoresMangeFlix(
    fundo: Color(0xFF081023),
    superficie: Color(0xFF0F1A33),
    superficie2: Color(0xFF172442),
    borda: Color(0xFF233355),
    texto: Color(0xFFEDF2FF),
    apagado: Color(0xFF93A3C4),
    destaque: Color(0xFF60A5FA),
    destaque2: Color(0xFFF87171),
    destaqueSuave: Color(0x2960A5FA),
    degrade: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFFEF4444)],
      stops: [0, 0.45, 1],
    ),
    fundoDegrade: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF10275E), Color(0xFF0A1430), Color(0xFF0A1229), Color(0xFF34101F)],
      stops: [0, 0.4, 0.7, 1],
    ),
  );

  static CoresMangeFlix of(BuildContext context) => Theme.of(context).extension<CoresMangeFlix>()!;

  @override
  CoresMangeFlix copyWith() => this;

  @override
  CoresMangeFlix lerp(CoresMangeFlix? other, double t) => t < 0.5 ? this : (other ?? this);
}

class TemaMangeFlix {
  static const Color corNota = Color(0xFFE0A100);
  static const double raio = 16;

  static ThemeData claro() => _tema(Brightness.light, CoresMangeFlix.claro);
  static ThemeData escuro() => _tema(Brightness.dark, CoresMangeFlix.escuro);

  static ThemeData _tema(Brightness brilho, CoresMangeFlix c) {
    final cores = ColorScheme.fromSeed(
      seedColor: c.destaque,
      brightness: brilho,
      primary: c.destaque,
      onPrimary: Colors.white,
      secondary: c.destaque2,
      onSecondary: Colors.white,
      surface: c.fundo,
      onSurface: c.texto,
      onSurfaceVariant: c.apagado,
      outline: c.borda,
      surfaceContainerHighest: c.superficie2,
    );
    final borda = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.borda, width: 1.5),
    );
    return ThemeData(
      colorScheme: cores,
      useMaterial3: true,
      // As telas ficam transparentes e o degradê vem de _TransicaoComFundo (um por página).
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {for (final plataforma in TargetPlatform.values) plataforma: const _TransicaoComFundo()},
      ),
      extensions: [c],
      appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, foregroundColor: c.texto, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.superficie,
        border: borda,
        enabledBorder: borda,
        focusedBorder: borda.copyWith(borderSide: BorderSide(color: c.destaque, width: 2)),
        prefixIconColor: c.apagado,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.superficie,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raio),
          side: BorderSide(color: c.borda, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.superficie,
        indicatorColor: c.destaqueSuave,
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.texto)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.superficie,
        indicatorColor: c.destaqueSuave,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}

/// Fundo em degradê azul → vermelho, igual ao do site, atrás de cada tela.
class FundoMangeFlix extends StatelessWidget {
  const FundoMangeFlix({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: CoresMangeFlix.of(context).fundoDegrade),
      child: child,
    );
  }
}

/// Transição padrão do Android, mas com o fundo colorido em cada página.
/// Assim, durante a animação, uma tela não aparece "por cima" da outra.
class _TransicaoComFundo extends PageTransitionsBuilder {
  const _TransicaoComFundo();

  static const _padrao = ZoomPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _padrao.buildTransitions(route, context, animation, secondaryAnimation, FundoMangeFlix(child: child));
  }
}
