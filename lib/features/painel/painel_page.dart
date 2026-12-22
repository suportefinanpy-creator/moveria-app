import 'package:material_ui/material_ui.dart';

import '../../data/moveria_store.dart';
import '../corrida/corrida_registro_modelos.dart';
import '../recuperacao/recuperacao_modelos.dart';
import '../treinos/treinos_modelos.dart';
import 'painel_detalhe_sheet.dart';
import 'painel_modelos.dart';

const Color _corFundo = Color(0xFF0B1016);
const Color _corCard = Color(0xFF151C25);
const Color _corBorda = Color(0xFF293440);
const Color _corTextoSuave = Color(0xFFA5B0BC);
const Color _corLima = Color(0xFFC5E878);

enum _PeriodoPainel {
  seteDias('7D', 7),
  trintaDias('30D', 30),
  noventaDias('90D', 90),
  tudo('Tudo', null);

  const _PeriodoPainel(this.rotulo, this.dias);
  final String rotulo;
  final int? dias;
}

class PainelPage extends StatefulWidget {
  const PainelPage({super.key});

  @override
  State<PainelPage> createState() => _PainelPageState();
}

class _PainelPageState extends State<PainelPage> {
  _PeriodoPainel _periodo = _PeriodoPainel.trintaDias;
  List<SessaoCorrida> _corridas = [];
  List<RegistroTreino> _treinos = [];
  List<RegistroBemEstar> _checkIns = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    MoveriaStore.revision.addListener(_aoMudarDados);
    _carregar();
  }

  @override
  void dispose() {
    MoveriaStore.revision.removeListener(_aoMudarDados);
    super.dispose();
  }

  void _aoMudarDados() => _carregar();

  Future<void> _carregar() async {
    try {
      final dados = await Future.wait([
        MoveriaStore.instance.listarCorridas(),
        MoveriaStore.instance.listarTreinos(),
        MoveriaStore.instance.listarCheckIns(),
      ]);
      if (!mounted) return;
      setState(() {
        _corridas = dados[0] as List<SessaoCorrida>;
        _treinos = dados[1] as List<RegistroTreino>;
        _checkIns = dados[2] as List<RegistroBemEstar>;
        _carregando = false;
      });
    } catch (_) {
      if (mounted) setState(() => _carregando = false);
    }
  }

  DateTime? get _dataCorte {
    final dias = _periodo.dias;
    if (dias == null) return null;
    final agora = DateTime.now();
    return DateTime(
      agora.year,
      agora.month,
      agora.day,
    ).subtract(Duration(days: dias - 1));
  }

  List<SessaoCorrida> get _corridasFiltradas {
    final corte = _dataCorte;
    if (corte == null) return _corridas;
    return _corridas.where((c) => !c.dataHora.isBefore(corte)).toList();
  }

  List<RegistroTreino> get _treinosFiltrados {
    final corte = _dataCorte;
    if (corte == null) return _treinos;
    return _treinos.where((t) => !t.dataHora.isBefore(corte)).toList();
  }

  List<RegistroBemEstar> get _checkInsFiltrados {
    final corte = _dataCorte;
    if (corte == null) return _checkIns;
    return _checkIns.where((c) => !c.data.isBefore(corte)).toList();
  }

  int _calcularSequenciaDias() {
    final diasAtivos = <String>{};
    for (final c in _corridas) {
      diasAtivos.add(
        '${c.dataHora.year}-${c.dataHora.month}-${c.dataHora.day}',
      );
    }
    for (final t in _treinos) {
      diasAtivos.add(
        '${t.dataHora.year}-${t.dataHora.month}-${t.dataHora.day}',
      );
    }
    if (diasAtivos.isEmpty) return 0;

    final hoje = DateTime.now();
    var cursor = DateTime(hoje.year, hoje.month, hoje.day);
    var streak = 0;

    // Permite manter a sequência se treinou hoje ou ontem
    String chave(DateTime d) => '${d.year}-${d.month}-${d.day}';
    if (!diasAtivos.contains(chave(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (diasAtivos.contains(chave(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Set<int> _diasAtivosUltimaSemana() {
    final agora = DateTime.now();
    final inicioSemana = DateTime(
      agora.year,
      agora.month,
      agora.day,
    ).subtract(Duration(days: agora.weekday - 1));
    final dias = <int>{};

    for (final c in _corridas) {
      if (!c.dataHora.isBefore(inicioSemana)) dias.add(c.dataHora.weekday);
    }
    for (final t in _treinos) {
      if (!t.dataHora.isBefore(inicioSemana)) dias.add(t.dataHora.weekday);
    }
    return dias;
  }

  List<PontoGrafico> _pontosDistanciaPorDia(List<SessaoCorrida> lista) {
    final mapa = <String, double>{};
    for (final c in lista.take(7).toList().reversed) {
      final rotulo =
          '${c.dataHora.day.toString().padLeft(2, '0')}/${c.dataHora.month.toString().padLeft(2, '0')}';
      mapa[rotulo] = (mapa[rotulo] ?? 0) + c.distanciaTotalKm;
    }
    return mapa.entries
        .map((e) => PontoGrafico(rotulo: e.key, valor: e.value))
        .toList();
  }

  List<PontoGrafico> _pontosTempoPorDia(
    List<SessaoCorrida> corridas,
    List<RegistroTreino> treinos,
  ) {
    final mapa = <String, double>{};
    for (final c in corridas) {
      final rotulo =
          '${c.dataHora.day.toString().padLeft(2, '0')}/${c.dataHora.month.toString().padLeft(2, '0')}';
      mapa[rotulo] = (mapa[rotulo] ?? 0) + c.tempoTotal.inMinutes.toDouble();
    }
    for (final t in treinos) {
      final rotulo =
          '${t.dataHora.day.toString().padLeft(2, '0')}/${t.dataHora.month.toString().padLeft(2, '0')}';
      mapa[rotulo] = (mapa[rotulo] ?? 0) + t.duracaoMinutos.toDouble();
    }
    final entradas = mapa.entries.toList();
    final recentes = entradas.length > 7
        ? entradas.sublist(entradas.length - 7)
        : entradas;
    return recentes
        .map((e) => PontoGrafico(rotulo: e.key, valor: e.value))
        .toList();
  }

  List<PontoGrafico> _pontosVolumeTreino(List<RegistroTreino> treinos) {
    return treinos
        .take(7)
        .toList()
        .reversed
        .map(
          (t) => PontoGrafico(
            rotulo:
                '${t.dataHora.day.toString().padLeft(2, '0')}/${t.dataHora.month.toString().padLeft(2, '0')}',
            valor: t.volumeKg,
          ),
        )
        .toList();
  }

  List<_ItemAtividade> _ultimasAtividades() {
    final itens = <_ItemAtividade>[];
    for (final c in _corridas) {
      itens.add(
        _ItemAtividade(
          titulo: c.tipo.rotulo,
          subtitulo:
              '${c.distanciaTotalKm.toStringAsFixed(2)} km · ${_fmtMinutos(c.tempoTotal.inMinutes)}',
          data: c.dataHora,
          icone: Icons.directions_run_rounded,
          cor: _corLima,
        ),
      );
    }
    for (final t in _treinos) {
      itens.add(
        _ItemAtividade(
          titulo: t.nome,
          subtitulo:
              '${t.grupoMuscular} · ${t.duracaoMinutos} min · ${t.volumeKg.round()} kg',
          data: t.dataHora,
          icone: Icons.fitness_center_rounded,
          cor: Colors.lightBlueAccent,
        ),
      );
    }
    for (final ci in _checkIns) {
      itens.add(
        _ItemAtividade(
          titulo: 'Check-in de bem-estar',
          subtitulo:
              'Sono ${ci.qualidadeSono}/5 · Disposição ${ci.disposicaoFisica}/5',
          data: ci.data,
          icone: Icons.favorite_rounded,
          cor: Colors.pinkAccent,
        ),
      );
    }
    itens.sort((a, b) => b.data.compareTo(a.data));
    return itens.take(6).toList();
  }

  String _fmtMinutos(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
    return '$m min';
  }

  String _fmtDataCurta(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final corridas = _corridasFiltradas;
    final treinos = _treinosFiltrados;
    final checkIns = _checkInsFiltrados;

    final km = corridas.fold<double>(0, (s, c) => s + c.distanciaTotalKm);
    final calorias = corridas.fold<int>(0, (s, c) => s + c.caloriasEstimadas);
    final minutosCorrida = corridas.fold<int>(
      0,
      (s, c) => s + c.tempoTotal.inMinutes,
    );
    final minutosTreino = treinos.fold<int>(0, (s, t) => s + t.duracaoMinutos);
    final minutosTotal = minutosCorrida + minutosTreino;
    final volumeKg = treinos.fold<double>(0, (s, t) => s + t.volumeKg);
    final totalSessoes = corridas.length + treinos.length;
    final tempoMedio = totalSessoes > 0
        ? (minutosTotal / totalSessoes).round()
        : 0;

    final streak = _calcularSequenciaDias();
    final diasSemanaAtivos = _diasAtivosUltimaSemana();
    final recentes = _ultimasAtividades();
    final semDadosGeral =
        _corridas.isEmpty && _treinos.isEmpty && _checkIns.isEmpty;

    return Scaffold(
      backgroundColor: _corFundo,
      body: RefreshIndicator(
        color: _corLima,
        backgroundColor: _corCard,
        onRefresh: _carregar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // Cabeçalho
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Painel Moveria',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.9,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Seu movimento, em perspectiva.',
                        style: TextStyle(fontSize: 13, color: _corTextoSuave),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _corCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _corBorda),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: Colors.orangeAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak d',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Seletor de período
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _corBorda),
              ),
              child: Row(
                children: _PeriodoPainel.values.map((p) {
                  final ativo = _periodo == p;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _periodo = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: ativo ? _corLima : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          p.rotulo,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: ativo ? _corFundo : _corTextoSuave,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            if (_carregando)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(
                  child: CircularProgressIndicator(color: _corLima),
                ),
              )
            else if (semDadosGeral)
              const _EstadoVazioProfissional()
            else ...[
              // Hero Card de Resumo
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B2A27), Color(0xFF151C25)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _corLima.withValues(alpha: 0.24)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TEMPO ATIVO (${_periodo.rotulo})',
                          style: const TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w800,
                            color: _corLima,
                          ),
                        ),
                        const Icon(
                          Icons.bolt_rounded,
                          color: _corLima,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _fmtMinutos(minutosTotal),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: _corBorda),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MiniHeroStat('SESSÕES', '$totalSessoes'),
                        _MiniHeroStat('CORRIDAS', '${corridas.length}'),
                        _MiniHeroStat('TREINOS', '${treinos.length}'),
                        _MiniHeroStat('CALORIAS', '$calorias kcal'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Consistência Semanal
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _corCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _corBorda),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CONSISTÊNCIA DA SEMANA',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w700,
                            color: _corTextoSuave,
                          ),
                        ),
                        Text(
                          '${diasSemanaAtivos.length} / 7 dias',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _corLima,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 1; i <= 7; i++)
                          _BolhaDiaSemana(
                            letra: const [
                              'S',
                              'T',
                              'Q',
                              'Q',
                              'S',
                              'S',
                              'D',
                            ][i - 1],
                            ativo: diasSemanaAtivos.contains(i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Grid de KPIs clicáveis (abrem painel_detalhe_sheet)
              const Text(
                'INDICADORES (TOQUE PARA DETALHAR)',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w700,
                  color: _corTextoSuave,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.45,
                children: [
                  _CardKpiClicavel(
                    titulo: 'Distância',
                    valor: '${km.toStringAsFixed(1)} km',
                    subtitulo: '${corridas.length} corrida(s)',
                    icone: Icons.directions_run_rounded,
                    cor: _corLima,
                    onTap: () {
                      mostrarDetalheIndicador(
                        context,
                        corDestaque: _corLima,
                        detalhe: DetalheIndicador(
                          titulo: 'Distância percorrida',
                          subtitulo: 'Evolução recente das suas corridas',
                          valorPrincipal: km.toStringAsFixed(2),
                          unidade: 'km',
                          pontos: _pontosDistanciaPorDia(corridas),
                        ),
                      );
                    },
                  ),
                  _CardKpiClicavel(
                    titulo: 'Tempo médio',
                    valor: '$tempoMedio min',
                    subtitulo: 'por sessão',
                    icone: Icons.timer_rounded,
                    cor: Colors.orangeAccent,
                    onTap: () {
                      mostrarDetalheIndicador(
                        context,
                        corDestaque: Colors.orangeAccent,
                        detalhe: DetalheIndicador(
                          titulo: 'Tempo de atividade',
                          subtitulo: 'Minutos somados por dia',
                          valorPrincipal: '$minutosTotal',
                          unidade: 'min',
                          pontos: _pontosTempoPorDia(corridas, treinos),
                        ),
                      );
                    },
                  ),
                  _CardKpiClicavel(
                    titulo: 'Volume total',
                    valor: '${volumeKg.round()} kg',
                    subtitulo: '${treinos.length} treino(s)',
                    icone: Icons.fitness_center_rounded,
                    cor: Colors.lightBlueAccent,
                    onTap: () {
                      mostrarDetalheIndicador(
                        context,
                        corDestaque: Colors.lightBlueAccent,
                        detalhe: DetalheIndicador(
                          titulo: 'Volume de musculação',
                          subtitulo: 'Carga total movida nos últimos treinos',
                          valorPrincipal: volumeKg.round().toString(),
                          unidade: 'kg',
                          pontos: _pontosVolumeTreino(treinos),
                        ),
                      );
                    },
                  ),
                  _CardKpiClicavel(
                    titulo: 'Bem-estar',
                    valor: '${checkIns.length}',
                    subtitulo: 'check-in(s) no período',
                    icone: Icons.favorite_rounded,
                    cor: Colors.pinkAccent,
                    onTap: () {
                      mostrarDetalheIndicador(
                        context,
                        corDestaque: Colors.pinkAccent,
                        detalhe: DetalheIndicador(
                          titulo: 'Check-ins de bem-estar',
                          subtitulo: 'Qualidade do sono nos últimos registros',
                          valorPrincipal: '${checkIns.length}',
                          unidade: 'pts',
                          pontos: checkIns
                              .take(7)
                              .toList()
                              .reversed
                              .map(
                                (c) => PontoGrafico(
                                  rotulo: _fmtDataCurta(c.data),
                                  valor: c.qualidadeSono.toDouble(),
                                ),
                              )
                              .toList(),
                          metaReferencia: 5,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Feed de Atividade Recente
              const Text(
                'ATIVIDADE RECENTE',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w700,
                  color: _corTextoSuave,
                ),
              ),
              const SizedBox(height: 10),
              if (recentes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _corCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _corBorda),
                  ),
                  child: const Text(
                    'Nenhuma atividade neste período.',
                    style: TextStyle(color: _corTextoSuave, fontSize: 13),
                  ),
                )
              else
                for (final item in recentes)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: _corCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _corBorda),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: item.cor.withValues(alpha: 0.14),
                        child: Icon(item.icone, color: item.cor, size: 18),
                      ),
                      title: Text(
                        item.titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        item.subtitulo,
                        style: const TextStyle(
                          color: _corTextoSuave,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Text(
                        _fmtDataCurta(item.data),
                        style: const TextStyle(
                          color: _corTextoSuave,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniHeroStat extends StatelessWidget {
  const _MiniHeroStat(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w700,
            color: _corTextoSuave,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _BolhaDiaSemana extends StatelessWidget {
  const _BolhaDiaSemana({required this.letra, required this.ativo});
  final String letra;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ativo ? _corLima : _corFundo,
        shape: BoxShape.circle,
        border: Border.all(color: ativo ? _corLima : _corBorda),
      ),
      child: Text(
        letra,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: ativo ? _corFundo : _corTextoSuave,
        ),
      ),
    );
  }
}

class _CardKpiClicavel extends StatelessWidget {
  const _CardKpiClicavel({
    required this.titulo,
    required this.valor,
    required this.subtitulo,
    required this.icone,
    required this.cor,
    required this.onTap,
  });

  final String titulo;
  final String valor;
  final String subtitulo;
  final IconData icone;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _corCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _corBorda),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icone, size: 18, color: cor),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: _corTextoSuave,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    valor,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  '$titulo · $subtitulo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: _corTextoSuave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemAtividade {
  const _ItemAtividade({
    required this.titulo,
    required this.subtitulo,
    required this.data,
    required this.icone,
    required this.cor,
  });

  final String titulo;
  final String subtitulo;
  final DateTime data;
  final IconData icone;
  final Color cor;
}

class _EstadoVazioProfissional extends StatelessWidget {
  const _EstadoVazioProfissional();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _corBorda),
      ),
      child: const Column(
        children: [
          Icon(Icons.insights_rounded, size: 46, color: _corLima),
          SizedBox(height: 14),
          Text(
            'Seu painel está pronto',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Assim que você registrar uma corrida, treino ou check-in de bem-estar, seus gráficos e indicadores aparecerão aqui.',
            style: TextStyle(fontSize: 13, color: _corTextoSuave),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
