import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/tela_formulario.dart';
import 'cadastro_screen.dart';
import 'home_screen.dart';

/// Tela inicial: usuário e senha → POST /api/token/.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.api, this.aviso});

  final ApiService api;

  /// Mensagem exibida ao abrir a tela (ex.: "Sua sessão expirou").
  final String? aviso;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formulario = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _senha = TextEditingController();

  bool _carregando = false;
  bool _senhaVisivel = false;
  String? _erro;
  String? _sucesso;

  @override
  void initState() {
    super.initState();
    _sucesso = widget.aviso;
  }

  @override
  void dispose() {
    _usuario.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() {
      _erro = null;
      _sucesso = null;
    });
    if (!_formulario.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      await widget.api.login(_usuario.text, _senha.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(api: widget.api)),
      );
    } on ApiException catch (erro) {
      setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirCadastro() async {
    final mensagem = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CadastroScreen(api: widget.api)),
    );
    if (!mounted) return;
    // O cadastro já entra na conta: vai direto para a tela inicial.
    if (widget.api.autenticado) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(api: widget.api)),
      );
      return;
    }
    if (mensagem != null) {
      setState(() {
        _erro = null;
        _sucesso = mensagem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Scaffold(
      body: Form(
        key: _formulario,
        child: TelaFormulario(
          titulo: 'Bem-vindo de volta',
          subtitulo: 'Entre para ver o catálogo e seus favoritos.',
          rodape: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Ainda não tem conta?', style: TextStyle(color: cores.apagado)),
              TextButton(
                onPressed: _carregando ? null : _abrirCadastro,
                child: const Text('Cadastre-se', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          filhos: [
            if (_sucesso != null) MensagemErro(_sucesso!, sucesso: true),
            if (_erro != null) MensagemErro(_erro!),
            TextFormField(
              key: const Key('campo-usuario'),
              controller: _usuario,
              enabled: !_carregando,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: 'Usuário ou e-mail',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (valor) => (valor ?? '').trim().isEmpty ? 'Informe seu usuário.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('campo-senha'),
              controller: _senha,
              enabled: !_carregando,
              obscureText: !_senhaVisivel,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _entrar(),
              decoration: InputDecoration(
                labelText: 'Senha',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _senhaVisivel ? 'Ocultar senha' : 'Mostrar senha',
                  icon: Icon(_senhaVisivel ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
                ),
              ),
              validator: (valor) => (valor ?? '').isEmpty ? 'Informe sua senha.' : null,
            ),
            const SizedBox(height: 24),
            BotaoCarregando(texto: 'Entrar', carregando: _carregando, aoPressionar: _entrar),
          ],
        ),
      ),
    );
  }
}
