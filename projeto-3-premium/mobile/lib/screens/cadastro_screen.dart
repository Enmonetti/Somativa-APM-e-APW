import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/tela_formulario.dart';

/// Cadastro de novo usuário → POST /api/usuarios/cadastro/.
///
/// Em caso de sucesso a conta já fica logada; o login abre a tela inicial direto.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmarSenha = TextEditingController();

  bool _carregando = false;
  String? _erro;

  /// Erros por campo vindos do Django (ex.: e-mail já cadastrado, senha fraca).
  Map<String, String> _errosDaApi = {};

  static final _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _regexUsuario = RegExp(r'^[\w.@+-]+$');

  @override
  void dispose() {
    for (final campo in [_nome, _usuario, _email, _senha, _confirmarSenha]) {
      campo.dispose();
    }
    super.dispose();
  }

  Future<void> _cadastrar() async {
    setState(() {
      _erro = null;
      _errosDaApi = {};
    });
    if (!_formulario.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      final mensagem = await widget.api.cadastrar(
        nome: _nome.text,
        usuario: _usuario.text,
        email: _email.text,
        senha: _senha.text,
        confirmarSenha: _confirmarSenha.text,
      );
      if (mounted) Navigator.of(context).pop(mensagem);
    } on ApiException catch (erro) {
      setState(() {
        _erro = erro.mensagem;
        _errosDaApi = erro.campos;
      });
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Widget _campo({
    required String chave,
    required TextEditingController controlador,
    required String rotulo,
    required IconData icone,
    required String? Function(String valor) validar,
    TextInputType? teclado,
    bool senha = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: Key('cadastro-$chave'),
        controller: controlador,
        enabled: !_carregando,
        obscureText: senha,
        keyboardType: teclado,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: rotulo,
          prefixIcon: Icon(icone),
          errorText: _errosDaApi[chave],
          errorMaxLines: 3,
        ),
        validator: (valor) => validar(valor ?? ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    return Scaffold(
      body: Form(
        key: _formulario,
        child: TelaFormulario(
          titulo: 'Criar conta',
          subtitulo: 'Leva menos de um minuto. Depois é só entrar.',
          aoVoltar: _carregando ? null : () => Navigator.of(context).pop(),
          rodape: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Já tem conta?', style: TextStyle(color: cores.apagado)),
              TextButton(
                onPressed: _carregando ? null : () => Navigator.of(context).pop(),
                child: const Text('Entrar', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          filhos: [
            if (_erro != null) MensagemErro(_erro!),
            _campo(
              chave: 'nome',
              controlador: _nome,
              rotulo: 'Nome',
              icone: Icons.badge_outlined,
              validar: (v) => v.trim().isEmpty ? 'Informe seu nome.' : null,
            ),
            _campo(
              chave: 'usuario',
              controlador: _usuario,
              rotulo: 'Usuário',
              icone: Icons.person_outline,
              validar: (v) {
                if (v.trim().isEmpty) return 'Escolha um nome de usuário.';
                if (!_regexUsuario.hasMatch(v.trim())) return 'Use letras, números e . _ - (sem espaços).';
                return null;
              },
            ),
            _campo(
              chave: 'email',
              controlador: _email,
              rotulo: 'E-mail',
              icone: Icons.alternate_email,
              teclado: TextInputType.emailAddress,
              validar: (v) => _regexEmail.hasMatch(v.trim()) ? null : 'Informe um e-mail válido.',
            ),
            _campo(
              chave: 'senha',
              controlador: _senha,
              rotulo: 'Senha',
              icone: Icons.lock_outline,
              senha: true,
              validar: (v) => v.length < 8 ? 'A senha deve ter pelo menos 8 caracteres.' : null,
            ),
            _campo(
              chave: 'confirmar_senha',
              controlador: _confirmarSenha,
              rotulo: 'Confirmar senha',
              icone: Icons.lock_reset,
              senha: true,
              validar: (v) => v != _senha.text ? 'As senhas não conferem.' : null,
            ),
            const SizedBox(height: 8),
            BotaoCarregando(texto: 'Criar conta', carregando: _carregando, aoPressionar: _cadastrar),
          ],
        ),
      ),
    );
  }
}
