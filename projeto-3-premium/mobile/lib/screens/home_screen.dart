import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/marca.dart';
import 'favoritos_screen.dart';
import 'login_screen.dart';
import 'movies_screen.dart';

/// Estrutura depois do login, igual ao `Navbar.vue` do site:
/// menu lateral em telas largas e barra inferior no celular (Catálogo, Meus favoritos, Tema, Sair).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double larguraParaMenuLateral = 860;

  int _aba = 0;

  void _sair({String aviso = 'Você saiu da sua conta.'}) {
    widget.api.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(api: widget.api, aviso: aviso)),
      (_) => false,
    );
  }

  void _sessaoExpirada() => _sair(aviso: 'Sua sessão expirou. Entre novamente.');

  void _irPara(int aba) => setState(() => _aba = aba);

  /// As telas são recriadas a cada troca de aba, então sempre buscam dados novos na API.
  Widget _telaAtual() {
    if (_aba == 0) {
      return MoviesScreen(key: const ValueKey('catalogo'), api: widget.api, aoSessaoExpirada: _sessaoExpirada);
    }
    return FavoritosScreen(
      key: const ValueKey('favoritos'),
      api: widget.api,
      aoSessaoExpirada: _sessaoExpirada,
      aoExplorarCatalogo: () => _irPara(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= larguraParaMenuLateral;
    final escuro = Theme.of(context).brightness == Brightness.dark;

    if (largo) {
      return Scaffold(
        body: Row(
          children: [
            _MenuLateral(
              aba: _aba,
              nome: widget.api.nomeUsuario ?? '',
              email: widget.api.emailUsuario ?? '',
              aoEscolher: _irPara,
              aoSair: _sair,
            ),
            Expanded(child: SafeArea(child: _telaAtual())),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(bottom: false, child: _telaAtual()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (indice) {
          if (indice == 2) return alternarTema(context);
          if (indice == 3) return _sair();
          _irPara(indice);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie_rounded),
            label: 'Catálogo',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            label: 'Tema',
          ),
          const NavigationDestination(icon: Icon(Icons.logout_rounded), label: 'Sair'),
        ],
      ),
    );
  }
}

class _MenuLateral extends StatelessWidget {
  const _MenuLateral({
    required this.aba,
    required this.nome,
    required this.email,
    required this.aoEscolher,
    required this.aoSair,
  });

  final int aba;
  final String nome;
  final String email;
  final ValueChanged<int> aoEscolher;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 264,
      decoration: BoxDecoration(color: cores.superficie, border: Border(right: BorderSide(color: cores.borda))),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(padding: EdgeInsets.only(left: 8), child: Align(alignment: Alignment.centerLeft, child: Marca())),
            const SizedBox(height: 32),
            _ItemMenu(icone: Icons.movie_rounded, texto: 'Catálogo', ativo: aba == 0, aoTocar: () => aoEscolher(0)),
            _ItemMenu(icone: Icons.favorite_rounded, texto: 'Meus favoritos', ativo: aba == 1, aoTocar: () => aoEscolher(1)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: cores.superficie2, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: Colors.transparent,
                    child: CaixaDegrade(
                      raio: 19,
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                          child: Text(
                            nome.isEmpty ? '?' : nome[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nome, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: cores.texto)),
                        Text(email, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cores.apagado)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _ItemMenu(
              icone: escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              texto: 'Tema',
              aoTocar: () => alternarTema(context),
            ),
            _ItemMenu(icone: Icons.logout_rounded, texto: 'Sair', aoTocar: aoSair, perigo: true),
          ],
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({required this.icone, required this.texto, required this.aoTocar, this.ativo = false, this.perigo = false});

  final IconData icone;
  final String texto;
  final VoidCallback aoTocar;
  final bool ativo;
  final bool perigo;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMangeFlix.of(context);
    final cor = ativo ? Colors.white : (perigo ? cores.destaque2 : cores.apagado);
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 21),
          const SizedBox(width: 12),
          Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(gradient: ativo ? cores.degrade : null, borderRadius: BorderRadius.circular(12)),
          child: InkWell(borderRadius: BorderRadius.circular(12), onTap: aoTocar, child: conteudo),
        ),
      ),
    );
  }
}
