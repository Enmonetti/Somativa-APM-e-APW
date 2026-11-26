import 'package:flutter/foundation.dart';

/// Endereço da API Django.
///
/// Por padrão:
/// * Emulador Android → `http://10.0.2.2:8000/api` (10.0.2.2 é o "localhost" do computador visto pelo emulador);
/// * Web, Windows e simulador iOS → `http://127.0.0.1:8000/api`.
///
/// Para um celular físico na mesma rede Wi-Fi, informe o IP do computador:
/// `flutter run --dart-define=API_URL=http://192.168.0.10:8000/api`
class ApiConfig {
  static const String _urlInformada = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_urlInformada.isNotEmpty) return _urlInformada;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static const Duration tempoLimite = Duration(seconds: 15);
}
