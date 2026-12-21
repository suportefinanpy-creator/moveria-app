import 'package:material_ui/material_ui.dart';

import 'data/moveria_store.dart';

import 'features/painel/painel_page.dart';
import 'features/treinos/treinos_page.dart';
import 'features/recuperacao/recuperacao_page.dart';
import 'features/corrida/corrida_dashboard_page.dart';
import 'features/corrida/corrida_calculadoras_page.dart';
import 'features/corrida/corrida_recordes_page.dart';
import 'features/corrida/corrida_metas_page.dart';

import 'features/corrida/corrida_integracoes_page.dart';

import 'features/corrida/corrida_configuracoes_page.dart';
import 'features/corrida/corrida_seguranca_page.dart';
import 'features/historico/historico_page.dart';
import 'features/sobre/sobre_page.dart';
import 'features/perfil/perfil_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await MoveriaStore.instance.initialize();
  } catch (erro) {
    debugPrint('Falha ao abrir o armazenamento local: $erro');
  }
  runApp(const MoveriaApp());
}

class MoveriaApp extends StatelessWidget {
  const MoveriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moveria',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFB4F000),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFB4F000),
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1117),
      ),
      home: const MoveriaShell(),
    );
  }
}

class _ItemMenu {
  const _ItemMenu({
    required this.icone,
    required this.iconeAtivo,
    required this.rotulo,
    this.indicePagina,
    this.subitens = const [],
  });

  final IconData icone;
  final IconData iconeAtivo;
  final String rotulo;
  final int? indicePagina;
  final List<_ItemMenu> subitens;
}

class MoveriaShell extends StatefulWidget {
  const MoveriaShell({super.key});

  @override
  State<MoveriaShell> createState() => _MoveriaShellState();
}

class _MoveriaShellState extends State<MoveriaShell> {
  int _abaAtual = 0;
  bool _corridaExpandido = true;

  static const _corLima = Color(0xFFB4F000);
  static const _corSuperficie = Color(0xFF161B22);
  static const _corBorda = Color(0xFF2A313C);
  static const _corTextoSuave = Color(0xFF9AA4B2);

  static const List<Widget> _paginas = [
    PainelPage(), // 0
    TreinosPage(), // 1
    RecuperacaoPage(), // 2
    CorridaDashboardPage(), // 3
    CorridaCalculadorasPage(), // 4
    CorridaRecordesPage(), // 5
    CorridaMetasPage(), // 6
    CorridaIntegracoesPage(), // 7
    CorridaConfiguracoesPage(), // 8
    CorridaSegurancaPage(), // 9
    HistoricoPage(), // 10
    SobrePage(), // 11
    PerfilPage(), // 12
  ];

  static const List<String> _titulosPaginas = [
    'Painel', // 0
    'Treinos', // 1
    'Recuperação', // 2
    'Corrida · Dashboard', // 3
    'Corrida · Calculadoras', // 4
    'Corrida · Recordes', // 5
    'Corrida · Metas', // 6
    'Corrida · Integrações', // 7
    'Corrida · Configurações', // 8
    'Corrida · Segurança', // 9
    'Histórico', // 10
    'Sobre', // 11
    'Perfil', // 12
  ];

  static const List<_ItemMenu> _itensMenu = [
    _ItemMenu(
      icone: Icons.dashboard_outlined,
      iconeAtivo: Icons.dashboard_rounded,
      rotulo: 'Painel',
      indicePagina: 0,
    ),
    _ItemMenu(
      icone: Icons.fitness_center_outlined,
      iconeAtivo: Icons.fitness_center_rounded,
      rotulo: 'Treinos',
      indicePagina: 1,
    ),
    _ItemMenu(
      icone: Icons.favorite_outline_rounded,
      iconeAtivo: Icons.favorite_rounded,
      rotulo: 'Recuperação',
      indicePagina: 2,
    ),
    _ItemMenu(
      icone: Icons.directions_run_outlined,
      iconeAtivo: Icons.directions_run_rounded,
      rotulo: 'Corrida',
      subitens: [
        _ItemMenu(
          icone: Icons.speed_outlined,
          iconeAtivo: Icons.speed_rounded,
          rotulo: 'Dashboard',
          indicePagina: 3,
        ),
        _ItemMenu(
          icone: Icons.calculate_outlined,
          iconeAtivo: Icons.calculate_rounded,
          rotulo: 'Calculadoras',
          indicePagina: 4,
        ),
        _ItemMenu(
          icone: Icons.emoji_events_outlined,
          iconeAtivo: Icons.emoji_events_rounded,
          rotulo: 'Recordes',
          indicePagina: 5,
        ),
        _ItemMenu(
          icone: Icons.flag_outlined,
          iconeAtivo: Icons.flag_rounded,
          rotulo: 'Metas',
          indicePagina: 6,
        ),
        _ItemMenu(
          icone: Icons.sync_outlined,
          iconeAtivo: Icons.sync_rounded,
          rotulo: 'Integrações',
          indicePagina: 7,
        ),
        _ItemMenu(
          icone: Icons.settings_outlined,
          iconeAtivo: Icons.settings_rounded,
          rotulo: 'Configurações',
          indicePagina: 8,
        ),
        _ItemMenu(
          icone: Icons.shield_outlined,
          iconeAtivo: Icons.shield_rounded,
          rotulo: 'Segurança',
          indicePagina: 9,
        ),
      ],
    ),
    _ItemMenu(
      icone: Icons.history_outlined,
      iconeAtivo: Icons.history_rounded,
      rotulo: 'Histórico',
      indicePagina: 10,
    ),
    _ItemMenu(
      icone: Icons.info_outline_rounded,
      iconeAtivo: Icons.info_rounded,
      rotulo: 'Sobre',
      indicePagina: 11,
    ),
    _ItemMenu(
      icone: Icons.person_outline_rounded,
      iconeAtivo: Icons.person_rounded,
      rotulo: 'Perfil',
      indicePagina: 12,
    ),
  ];

  void _selecionarAba(int indice, {bool fecharDrawer = false}) {
    setState(() => _abaAtual = indice);
    if (fecharDrawer) {
      Navigator.of(context).pop();
    }
  }

  Widget _construirItemSimples({
    required _ItemMenu item,
    required bool ehDrawer,
    bool ehSubitem = false,
  }) {
    final indice = item.indicePagina!;
    final ativo = _abaAtual == indice;

    return Padding(
      padding: EdgeInsets.only(bottom: 4, left: ehSubitem ? 14 : 0),
      child: Material(
        color: ativo ? _corLima.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _selecionarAba(indice, fecharDrawer: ehDrawer),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ehSubitem ? 12 : 14,
              vertical: ehSubitem ? 10 : 12,
            ),
            child: Row(
              children: [
                Icon(
                  ativo ? item.iconeAtivo : item.icone,
                  size: ehSubitem ? 19 : 22,
                  color: ativo ? _corLima : _corTextoSuave,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.rotulo,
                    style: TextStyle(
                      fontSize: ehSubitem ? 13 : 14,
                      fontWeight: ativo ? FontWeight.w800 : FontWeight.w500,
                      color: ativo ? _corLima : Colors.white,
                    ),
                  ),
                ),
                if (ativo)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: _corLima,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirGrupoExpansivel({
    required _ItemMenu item,
    required bool ehDrawer,
  }) {
    final algumSubitemAtivo = item.subitens.any(
      (sub) => sub.indicePagina == _abaAtual,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        children: [
          Material(
            color: algumSubitemAtivo
                ? _corLima.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () =>
                  setState(() => _corridaExpandido = !_corridaExpandido),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      algumSubitemAtivo ? item.iconeAtivo : item.icone,
                      size: 22,
                      color: algumSubitemAtivo ? _corLima : _corTextoSuave,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.rotulo,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: algumSubitemAtivo
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: algumSubitemAtivo ? _corLima : Colors.white,
                        ),
                      ),
                    ),
                    Icon(
                      _corridaExpandido
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: algumSubitemAtivo ? _corLima : _corTextoSuave,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_corridaExpandido) ...[
            const SizedBox(height: 4),
            for (final sub in item.subitens)
              _construirItemSimples(
                item: sub,
                ehDrawer: ehDrawer,
                ehSubitem: true,
              ),
          ],
        ],
      ),
    );
  }

  Widget _construirConteudoMenu({required bool ehDrawer}) {
    return Container(
      width: 248,
      color: _corSuperficie,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _corLima.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: _corLima,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'MOVERIA',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _corBorda),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in _itensMenu)
                    if (item.subitens.isNotEmpty)
                      _construirGrupoExpansivel(item: item, ehDrawer: ehDrawer)
                    else
                      _construirItemSimples(item: item, ehDrawer: ehDrawer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ehTelaGrande = constraints.maxWidth >= 720;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0E1117),
            title: Text(
              ehTelaGrande ? _titulosPaginas[_abaAtual] : 'Moveria',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'Recuperação e bem-estar',
                icon: Icon(
                  _abaAtual == 2
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  color: _corLima,
                ),
                onPressed: () => _selecionarAba(2),
              ),
            ],
          ),
          drawer: ehTelaGrande
              ? null
              : Drawer(
                  backgroundColor: _corSuperficie,
                  child: _construirConteudoMenu(ehDrawer: true),
                ),
          body: Row(
            children: [
              if (ehTelaGrande) ...[
                _construirConteudoMenu(ehDrawer: false),
                const VerticalDivider(width: 1, color: _corBorda),
              ],
              Expanded(
                child: IndexedStack(index: _abaAtual, children: _paginas),
              ),
            ],
          ),
        );
      },
    );
  }
}
