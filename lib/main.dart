import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import 'data/moveria_store.dart';
import 'theme/moveria_design.dart';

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
      theme: ThemeData.light(useMaterial3: false).copyWith(
        colorScheme: ColorScheme.light(
          primary: moveriaForuiDark.colors.primary,
          onPrimary: moveriaForuiDark.colors.primaryForeground,
          secondary: moveriaForuiDark.colors.secondary,
          onSecondary: moveriaForuiDark.colors.secondaryForeground,
          surface: moveriaForuiDark.colors.background,
          onSurface: moveriaForuiDark.colors.foreground,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0C1219),
          foregroundColor: Color(0xFFEAF1F4),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: moveriaForuiDark.colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: moveriaForuiDark.colors.border),
          ),
        ),
        inputDecorationTheme: _inputDecorationTheme,
        dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFF151E28),
          surfaceTintColor: Color(0xFF151E28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: false).copyWith(
        colorScheme: ColorScheme.dark(
          primary: moveriaForuiDark.colors.primary,
          onPrimary: moveriaForuiDark.colors.primaryForeground,
          secondary: moveriaForuiDark.colors.secondary,
          onSecondary: moveriaForuiDark.colors.secondaryForeground,
          surface: moveriaForuiDark.colors.background,
          onSurface: moveriaForuiDark.colors.foreground,
          error: moveriaForuiDark.colors.error,
          outline: moveriaForuiDark.colors.border,
        ),
        scaffoldBackgroundColor: moveriaForuiDark.colors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0C1219),
          foregroundColor: Color(0xFFEAF1F4),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: moveriaForuiDark.colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: moveriaForuiDark.colors.border),
          ),
        ),
        inputDecorationTheme: _inputDecorationTheme,
        dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFF151E28),
          surfaceTintColor: Color(0xFF151E28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
      builder: (context, child) => FTheme(
        data: moveriaForuiDark,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
      home: const MoveriaShell(),
    );
  }
}

final InputDecorationTheme _inputDecorationTheme = InputDecorationTheme(
  filled: true,
  fillColor: const Color(0xFF151E28),
  labelStyle: const TextStyle(color: Color(0xFFA0ADB9)),
  hintStyle: const TextStyle(color: Color(0xFF788692)),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFF2B3946)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFF2B3946)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFF70D8CB), width: 1.5),
  ),
);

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
  bool _menuMobileAberto = false;

  static const _corLima = Color(0xFF70D8CB);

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
      icone: FLucideIcons.layoutDashboard,
      iconeAtivo: FLucideIcons.layoutDashboard,
      rotulo: 'Painel',
      indicePagina: 0,
    ),
    _ItemMenu(
      icone: FLucideIcons.dumbbell,
      iconeAtivo: FLucideIcons.dumbbell,
      rotulo: 'Treinos',
      indicePagina: 1,
    ),
    _ItemMenu(
      icone: FLucideIcons.heart,
      iconeAtivo: FLucideIcons.heart,
      rotulo: 'Recuperação',
      indicePagina: 2,
    ),
    _ItemMenu(
      icone: FLucideIcons.activity,
      iconeAtivo: FLucideIcons.activity,
      rotulo: 'Corrida',
      subitens: [
        _ItemMenu(
          icone: FLucideIcons.gauge,
          iconeAtivo: FLucideIcons.gauge,
          rotulo: 'Dashboard',
          indicePagina: 3,
        ),
        _ItemMenu(
          icone: FLucideIcons.calculator,
          iconeAtivo: FLucideIcons.calculator,
          rotulo: 'Calculadoras',
          indicePagina: 4,
        ),
        _ItemMenu(
          icone: FLucideIcons.trophy,
          iconeAtivo: FLucideIcons.trophy,
          rotulo: 'Recordes',
          indicePagina: 5,
        ),
        _ItemMenu(
          icone: FLucideIcons.flag,
          iconeAtivo: FLucideIcons.flag,
          rotulo: 'Metas',
          indicePagina: 6,
        ),
        _ItemMenu(
          icone: FLucideIcons.refreshCw,
          iconeAtivo: FLucideIcons.refreshCw,
          rotulo: 'Integrações',
          indicePagina: 7,
        ),
        _ItemMenu(
          icone: FLucideIcons.settings,
          iconeAtivo: FLucideIcons.settings,
          rotulo: 'Configurações',
          indicePagina: 8,
        ),
        _ItemMenu(
          icone: FLucideIcons.shield,
          iconeAtivo: FLucideIcons.shield,
          rotulo: 'Segurança',
          indicePagina: 9,
        ),
      ],
    ),
    _ItemMenu(
      icone: FLucideIcons.history,
      iconeAtivo: FLucideIcons.history,
      rotulo: 'Histórico',
      indicePagina: 10,
    ),
    _ItemMenu(
      icone: FLucideIcons.circleHelp,
      iconeAtivo: FLucideIcons.circleHelp,
      rotulo: 'Sobre',
      indicePagina: 11,
    ),
    _ItemMenu(
      icone: FLucideIcons.userRound,
      iconeAtivo: FLucideIcons.userRound,
      rotulo: 'Perfil',
      indicePagina: 12,
    ),
  ];

  void _selecionarAba(int indice, {bool fecharDrawer = false}) {
    setState(() {
      _abaAtual = indice;
      if (fecharDrawer) _menuMobileAberto = false;
    });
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
      child: FSidebarItem(
        icon: Icon(ativo ? item.iconeAtivo : item.icone),
        label: Text(item.rotulo),
        selected: ativo,
        onPress: () => _selecionarAba(indice, fecharDrawer: ehDrawer),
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

    return FSidebarItem(
      icon: Icon(algumSubitemAtivo ? item.iconeAtivo : item.icone),
      label: Text(item.rotulo),
      selected: algumSubitemAtivo,
      initiallyExpanded: true,
      children: [
        for (final sub in item.subitens)
          _construirItemSimples(item: sub, ehDrawer: ehDrawer, ehSubitem: true),
      ],
    );
  }

  Widget _construirConteudoMenu({required bool ehDrawer}) {
    return SizedBox(
      width: 286,
      child: FSidebar.raw(
        header: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 16, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _corLima.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _corLima.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(
                    FLucideIcons.zap,
                    color: _corLima,
                    size: 23,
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
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'MOVIMENTO COM PROP\u00d3SITO',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
          children: [
            for (final item in _itensMenu)
              if (item.subitens.isNotEmpty)
                _construirGrupoExpansivel(item: item, ehDrawer: ehDrawer)
              else
                _construirItemSimples(item: item, ehDrawer: ehDrawer),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ehTelaGrande = constraints.maxWidth >= 860;
        return FScaffold(
          header: FHeader.nested(
            title: Text(
              ehTelaGrande ? _titulosPaginas[_abaAtual] : 'Moveria',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            titleAlignment: AlignmentDirectional.centerStart,
            prefixes: ehTelaGrande
                ? const []
                : [
                    FHeaderAction(
                      icon: const Icon(FLucideIcons.menu),
                      semanticsLabel: 'Abrir menu',
                      onPress: () => setState(
                        () => _menuMobileAberto = !_menuMobileAberto,
                      ),
                    ),
                  ],
            suffixes: [
              FHeaderAction(
                icon: Icon(
                  _abaAtual == 2
                      ? FLucideIcons.heartHandshake
                      : FLucideIcons.heart,
                ),
                semanticsTooltip: 'Recupera\u00e7\u00e3o e bem-estar',
                onPress: () => _selecionarAba(2),
              ),
            ],
          ),
          sidebar: ehTelaGrande
              ? _construirConteudoMenu(ehDrawer: false)
              : null,
          childPad: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              IndexedStack(index: _abaAtual, children: _paginas),
              if (!ehTelaGrande && _menuMobileAberto)
                Positioned.fill(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _menuMobileAberto = false),
                          child: const ColoredBox(color: Color(0xAA05090D)),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _construirConteudoMenu(ehDrawer: true),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
