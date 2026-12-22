import 'package:material_ui/material_ui.dart';

import '../../data/moveria_store.dart';
import '../corrida/corrida_registro_modelos.dart';
import '../treinos/treinos_modelos.dart';

enum TipoAtividade { corrida, musculacao }

class ItemHistorico {
  const ItemHistorico({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.dataHora,
    required this.duracaoMin,
    this.calorias,
    this.distanciaKm,
    this.paceMedio,
    this.seriesTotais,
    this.volumeKg,
    this.observacao,
  });

  final String id;
  final String titulo;
  final TipoAtividade tipo;
  final DateTime dataHora;
  final int duracaoMin;
  final int? calorias;

  // Campos de corrida
  final double? distanciaKm;
  final String? paceMedio;

  // Campos de musculação
  final int? seriesTotais;
  final int? volumeKg;

  final String? observacao;
}

class HistoricoPage extends StatefulWidget {
  const HistoricoPage({super.key});

  @override
  State<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  static const _corFundo = Color(0xFF0B1016);
  static const _corCard = Color(0xFF151C25);
  static const _corBorda = Color(0xFF293440);
  static const _corTextoSuave = Color(0xFFA5B0BC);
  static const _corLima = Color(0xFFC5E878);

  String _filtro = 'Todos';

  final List<ItemHistorico> _itens = [];

  @override
  void initState() {
    super.initState();
    MoveriaStore.revision.addListener(_aoMudarDados);
    _carregarHistorico();
  }

  @override
  void dispose() {
    MoveriaStore.revision.removeListener(_aoMudarDados);
    super.dispose();
  }

  void _aoMudarDados() => _carregarHistorico();

  Future<void> _carregarHistorico() async {
    try {
      final resultados = await Future.wait([
        MoveriaStore.instance.listarCorridas(),
        MoveriaStore.instance.listarTreinos(),
      ]);
      final corridas = resultados[0] as List<SessaoCorrida>;
      final treinos = resultados[1] as List<RegistroTreino>;
      final itens = <ItemHistorico>[
        for (final corrida in corridas)
          ItemHistorico(
            id: corrida.id,
            titulo: corrida.tipo.rotulo,
            tipo: TipoAtividade.corrida,
            dataHora: corrida.dataHora,
            duracaoMin: corrida.tempoTotal.inMinutes,
            calorias: corrida.caloriasEstimadas,
            distanciaKm: corrida.distanciaTotalKm,
            paceMedio: _formatarRitmo(corrida.ritmoMedioSegPorKm),
          ),
        for (final treino in treinos)
          ItemHistorico(
            id: treino.id,
            titulo: treino.nome,
            tipo: TipoAtividade.musculacao,
            dataHora: treino.dataHora,
            duracaoMin: treino.duracaoMinutos,
            calorias: 0,
            seriesTotais: treino.exercicios.fold<int>(
              0,
              (total, exercicio) => total + exercicio.series.length,
            ),
            volumeKg: treino.volumeKg.round(),
          ),
      ]..sort((a, b) => b.dataHora.compareTo(a.dataHora));
      if (mounted) {
        setState(
          () => _itens
            ..clear()
            ..addAll(itens),
        );
      }
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Não foi possível carregar o histórico local: $erro'),
          ),
        );
      }
    }
  }

  String _formatarRitmo(int segundosPorKm) {
    if (segundosPorKm <= 0) return '--';
    return '${segundosPorKm ~/ 60}:${(segundosPorKm % 60).toString().padLeft(2, '0')} /km';
  }

  List<ItemHistorico> get _itensFiltrados {
    if (_filtro == 'Corrida') {
      return _itens.where((e) => e.tipo == TipoAtividade.corrida).toList();
    }
    if (_filtro == 'Musculação') {
      return _itens.where((e) => e.tipo == TipoAtividade.musculacao).toList();
    }
    return _itens;
  }

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    final hora = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year} · $hora:$min';
  }

  String _formatarDuracaoTotal(int minutosTotais) {
    final h = minutosTotais ~/ 60;
    final m = minutosTotais % 60;
    if (h == 0) return '${m}min';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  Future<void> _excluirItem(ItemHistorico item) async {
    try {
      if (item.tipo == TipoAtividade.corrida) {
        await MoveriaStore.instance.excluirCorrida(item.id);
      } else {
        await MoveriaStore.instance.excluirTreino(item.id);
      }
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Não foi possível excluir o registro salvo: $erro'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _itens.removeWhere((e) => e.id == item.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${item.titulo}" removido do histórico.')),
    );
  }

  void _abrirDetalhes(ItemHistorico item) {
    final ehCorrida = item.tipo == TipoAtividade.corrida;

    showModalBottomSheet(
      context: context,
      backgroundColor: _corCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _corBorda,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    ehCorrida
                        ? Icons.directions_run_rounded
                        : Icons.fitness_center_rounded,
                    color: _corLima,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.titulo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _formatarData(item.dataHora),
                style: const TextStyle(color: _corTextoSuave, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniMetrica('DURAÇÃO', '${item.duracaoMin} min'),
                  _MiniMetrica(
                    ehCorrida ? 'CAL. EST.' : 'CALORIAS',
                    item.calorias == null ? '--' : '${item.calorias} kcal',
                  ),
                  if (ehCorrida) ...[
                    _MiniMetrica(
                      'DISTÂNCIA',
                      '${(item.distanciaKm ?? 0).toStringAsFixed(2)} km',
                    ),
                    _MiniMetrica('PACE', item.paceMedio ?? '--'),
                  ] else ...[
                    _MiniMetrica('SÉRIES', '${item.seriesTotais ?? 0}'),
                    _MiniMetrica('VOLUME', '${item.volumeKg ?? 0} kg'),
                  ],
                ],
              ),
              if (item.observacao != null && item.observacao!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _corFundo,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _corBorda),
                  ),
                  child: Text(
                    item.observacao!,
                    style: const TextStyle(color: _corTextoSuave, fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _excluirItem(item);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Excluir registro'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = _itensFiltrados;
    final minutosTotais = lista.fold<int>(
      0,
      (soma, item) => soma + item.duracaoMin,
    );
    final caloriasConhecidas = lista.where((item) => item.calorias != null);
    final caloriasTotais = caloriasConhecidas.isEmpty
        ? null
        : caloriasConhecidas.fold<int>(
            0,
            (soma, item) => soma + item.calorias!,
          );

    return Scaffold(
      backgroundColor: _corFundo,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Resumo do filtro atual
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _corBorda),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniMetrica('ATIVIDADES', '${lista.length}'),
                _MiniMetrica(
                  'TEMPO TOTAL',
                  _formatarDuracaoTotal(minutosTotais),
                ),
                _MiniMetrica(
                  'CALORIAS',
                  caloriasTotais == null ? '--' : '$caloriasTotais kcal',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Filtros rápidos
          Wrap(
            spacing: 8,
            children: ['Todos', 'Corrida', 'Musculação'].map((opcao) {
              final ativo = _filtro == opcao;
              return ChoiceChip(
                label: Text(opcao),
                selected: ativo,
                onSelected: (_) => setState(() => _filtro = opcao),
                selectedColor: _corLima,
                backgroundColor: _corCard,
                side: BorderSide(color: ativo ? _corLima : _corBorda),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ativo ? _corFundo : Colors.white,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'Nenhuma atividade encontrada para este filtro.',
                  style: TextStyle(color: _corTextoSuave),
                ),
              ),
            )
          else
            for (final item in lista)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: _corCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _corBorda),
                ),
                child: ListTile(
                  onTap: () => _abrirDetalhes(item),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _corLima.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.tipo == TipoAtividade.corrida
                          ? Icons.directions_run_rounded
                          : Icons.fitness_center_rounded,
                      color: _corLima,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    item.titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.tipo == TipoAtividade.corrida
                          ? '${_formatarData(item.dataHora)} · '
                                '${(item.distanciaKm ?? 0).toStringAsFixed(2)} km · '
                                '${item.paceMedio ?? "--"}'
                          : '${_formatarData(item.dataHora)} · '
                                '${item.seriesTotais ?? 0} séries · '
                                '${item.volumeKg ?? 0} kg',
                      style: const TextStyle(
                        color: _corTextoSuave,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  trailing: Text(
                    '${item.duracaoMin}m',
                    style: const TextStyle(
                      color: _corLima,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _MiniMetrica extends StatelessWidget {
  const _MiniMetrica(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFFA5B0BC),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
