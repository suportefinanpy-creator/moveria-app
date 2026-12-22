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
    const scheme = ColorScheme.dark(
      primary: Color(0xFFC5E878),
      onPrimary: Color(0xFF17200D),
      secondary: Color(0xFF8BD5C2),
      onSecondary: Color(0xFF10231E),
      surface: Color(0xFF151C25),
      onSurface: Color(0xFFF2F5F7),
      error: Color(0xFFFF8A80),
      outline: Color(0xFF34404D),
    );
    const lightScheme = ColorScheme.light(
      primary: Color(0xFF4B6517),
      onPrimary: Colors.white,
      secondary: Color(0xFF286558),
      onSecondary: Colors.white,
      surface: Color(0xFFF6F8F3),
      onSurface: Color(0xFF182019),
      error: Color(0xFFBA1A1A),
      outline: Color(0xFF74796D),
    );
    return MaterialApp(
      title: 'Moveria',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1016),
        canvasColor: const Color(0xFF0B1016),
        dividerColor: const Color(0xFF293440),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1016),
          foregroundColor: Color(0xFFF2F5F7),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF151C25),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF293440)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF151C25),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF34404D)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF34404D)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFC5E878), width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            side: const BorderSide(color: Color(0xFF34404D)),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFF19232B),
          selectedColor: const Color(0xFF26351E),
          secondarySelectedColor: const Color(0xFF26351E),
          side: const BorderSide(color: Color(0xFF34404D)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          labelStyle: const TextStyle(
            color: Color(0xFFF2F5F7),
            fontWeight: FontWeight.w600,
          ),
        ),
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

  static const _corLima = Color(0xFFC5E878);
  static const _corSuperficie = Color(0xFF101720);
  static const _corBorda = Color(0xFF293440);
  static const _corTextoSuave = Color(0xFFA5B0BC);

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
    'Painel',
    'Treinos',
    'Recupera\u00e7\u00e3o',
    'Corrida \u00b7 Vis\u00e3o geral',
    'Corrida \u00b7 Calculadoras',
    'Corrida \u00b7 Recordes',
    'Corrida \u00b7 Metas',
    'Corrida \u00b7 Integra\u00e7\u00f5es',
    'Corrida \u00b7 Configura\u00e7\u00f5es',
    'Corrida \u00b7 Seguran\u00e7a',
    'Hist\u00f3rico',
    'Sobre',
    'Perfil',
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
      width: 276,
      decoration: const BoxDecoration(
        color: _corSuperficie,
        border: Border(right: BorderSide(color: _corBorda)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: _corLima.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: _corLima,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MOVERIA',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'MOVIMENTO COM PROPÓSITO',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: _corTextoSuave,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 12, 8),
              child: Text(
                'SEU ESPAÇO',
                style: TextStyle(
                  color: _corTextoSuave.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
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
            backgroundColor: const Color(0xFF0B1016),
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
