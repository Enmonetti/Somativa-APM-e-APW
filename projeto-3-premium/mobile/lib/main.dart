import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'theme.dart';

void main() {
  runApp(MangeFlixApp(api: ApiService()));
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key, required this.api});

  final ApiService api;

  @override
  Widget build(BuildContext context) {
    // Reconstrói o app quando o usuário troca o tema (botão "Tema").
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoDoTema,
      builder: (context, modo, _) => MaterialApp(
        title: 'MangeFlix',
        debugShowCheckedModeBanner: false,
        theme: TemaMangeFlix.claro(),
        darkTheme: TemaMangeFlix.escuro(),
        themeMode: modo,
        home: LoginScreen(api: api),
      ),
    );
  }
}
