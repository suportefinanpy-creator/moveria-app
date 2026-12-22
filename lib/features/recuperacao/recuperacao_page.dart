import 'package:material_ui/material_ui.dart';

import '../../data/moveria_store.dart';
import 'check_in_bem_estar_sheet.dart';
import 'recuperacao_modelos.dart';

const Color _moveriaCard = Color(0xFF151C25);
const Color _moveriaBorda = Color(0xFF293440);
const Color _moveriaTextoSuave = Color(0xFFA5B0BC);
const Color _moveriaLima = Color(0xFFC5E878);

class RecuperacaoPage extends StatefulWidget {
  const RecuperacaoPage({super.key, this.resumo});

  final ResumoRecuperacao? resumo;

  @override
  State<RecuperacaoPage> createState() => _RecuperacaoPageState();
}

class _RecuperacaoPageState extends State<RecuperacaoPage> {
  late int _diasConsecutivos;
  late int _descansosSemana;
  late List<RegistroBemEstar> _historico;

  @override
  void initState() {
    super.initState();
    MoveriaStore.revision.addListener(_aoMudarDados);
    final dados = widget.resumo ?? ResumoRecuperacao.vazio();
    _diasConsecutivos = dados.diasConsecutivosTreino;
    _descansosSemana = dados.descansosNaSemana;
    _historico = List<RegistroBemEstar>.from(dados.historico);
    _carregarDadosLocais();
  }

  @override
  void dispose() {
    MoveriaStore.revision.removeListener(_aoMudarDados);
    super.dispose();
  }

  void _aoMudarDados() => _carregarDadosLocais();

  Future<void> _carregarDadosLocais() async {
    try {
      final resultados = await Future.wait([
        MoveriaStore.instance.listarCheckIns(),
        MoveriaStore.instance.carregarEstadoRecuperacao(),
      ]);
      if (!mounted) return;
      final historico = resultados[0] as List<RegistroBemEstar>;
      final estado = resultados[1] as Map<String, int>?;
      setState(() {
        _historico
          ..clear()
          ..addAll(historico);
        if (estado != null) {
          _diasConsecutivos = estado['diasConsecutivos']!;
          _descansosSemana = estado['descansosNaSemana']!;
        }
      });
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Não foi possível carregar os dados locais: $erro'),
          ),
        );
      }
    }
  }

  ResumoRecuperacao get _resumoAtual => ResumoRecuperacao(
    diasConsecutivosTreino: _diasConsecutivos,
    descansosNaSemana: _descansosSemana,
    historico: _historico,
  );

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes';
  }

  Color _corScore(int score) {
    if (score >= 75) return _moveriaLima;
    if (score >= 55) return Colors.amberAccent;
    return Colors.redAccent;
  }

  Future<void> _fazerCheckIn() async {
    final novo = await abrirCheckInBemEstar(context);
    if (novo != null && mounted) {
      try {
        await MoveriaStore.instance.salvarCheckIn(novo);
      } catch (erro) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Check-in não foi salvo no aparelho: $erro')),
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        _historico.removeWhere((item) => item.id == novo.id);
        _historico.insert(0, novo);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Check-in salvo! Score de recuperação: ${novo.scoreRecuperacao}%',
          ),
        ),
      );
    }
  }

  Future<void> _registrarDescanso() async {
    final novosDescansos = _descansosSemana + 1;
    try {
      await MoveriaStore.instance.salvarEstadoRecuperacao(
        diasConsecutivos: 0,
        descansosNaSemana: novosDescansos,
      );
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dia de descanso não foi salvo: $erro')),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _diasConsecutivos = 0;
      _descansosSemana += 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dia de descanso registrado! Sequência zerada.'),
      ),
    );
  }

  Future<void> _excluirCheckIn(RegistroBemEstar item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir check-in?'),
        content: const Text('O registro será removido deste aparelho.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    try {
      await MoveriaStore.instance.excluirCheckIn(item.id);
      if (!mounted) return;
      setState(
        () => _historico.removeWhere((registro) => registro.id == item.id),
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Check-in excluído.')));
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível excluir o check-in: $erro')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resumo = _resumoAtual;
    final hoje = resumo.registroHoje;
    final alertas = resumo.alertas;
    final corHoje = _corScore(hoje?.scoreRecuperacao ?? 0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Recuperação e bem-estar',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const SizedBox(height: 4),
        const Text(
          'Acompanhe sono, fadiga, estresse e sinais do seu corpo.',
          style: TextStyle(fontSize: 13, color: _moveriaTextoSuave),
        ),
        const SizedBox(height: 16),

        // 13. Questionário diário + 12. Registro de descanso
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _fazerCheckIn,
                icon: const Icon(Icons.assignment_turned_in_rounded),
                label: const Text('Check-in diário'),
                style: FilledButton.styleFrom(
                  backgroundColor: _moveriaLima,
                  foregroundColor: const Color(0xFF0B1016),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _registrarDescanso,
                icon: const Icon(Icons.bedtime_rounded),
                label: const Text('Registrar descanso'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: _moveriaBorda),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 15. Alertas de recuperação insuficiente
        if (alertas.isNotEmpty) ...[
          for (final alerta in alertas)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF2B1C19),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.redAccent.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alerta,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
        ],

        // Score principal de hoje
        if (hoje != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _moveriaCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: corHoje.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: hoje.scoreRecuperacao / 100,
                        strokeWidth: 7,
                        color: corHoje,
                        backgroundColor: const Color(0xFF262D38),
                      ),
                      Center(
                        child: Text(
                          '${hoje.scoreRecuperacao}%',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: corHoje,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SCORE DE RECUPERAÇÃO',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w800,
                          color: corHoje,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hoje.classificacao,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (hoje.observacao.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          hoje.observacao,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _moveriaTextoSuave,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 1 a 9 — Indicadores de hoje
          const _SecaoTitulo('Indicadores de hoje'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _CardIndicador(
                titulo: 'Qualidade do sono',
                valor: '${hoje.qualidadeSono} / 5',
                icone: Icons.bedtime_rounded,
                cor: Colors.lightBlueAccent,
              ),
              _CardIndicador(
                titulo: 'Horas dormidas',
                valor: '${hoje.horasDormidas.toStringAsFixed(1)} h',
                icone: Icons.schedule_rounded,
                cor: Colors.lightBlueAccent,
              ),
              _CardIndicador(
                titulo: 'Fadiga',
                valor: '${hoje.nivelFadiga} / 5',
                icone: Icons.battery_alert_rounded,
                cor: Colors.orangeAccent,
              ),
              _CardIndicador(
                titulo: 'Estresse',
                valor: '${hoje.nivelEstresse} / 5',
                icone: Icons.psychology_rounded,
                cor: Colors.orangeAccent,
              ),
              _CardIndicador(
                titulo: 'Disposição física',
                valor: '${hoje.disposicaoFisica} / 5',
                icone: Icons.bolt_rounded,
                cor: _moveriaLima,
              ),
              _CardIndicador(
                titulo: 'Recup. muscular',
                valor: '${hoje.recuperacaoMuscular} / 5',
                icone: Icons.fitness_center_rounded,
                cor: _moveriaLima,
              ),
              _CardIndicador(
                titulo: 'Dor muscular',
                valor: '${hoje.dorMuscular} / 5',
                icone: Icons.healing_rounded,
                cor: Colors.redAccent,
              ),
              _CardIndicador(
                titulo: 'FC repouso / HRV',
                valor:
                    '${hoje.fcRepousoBpm ?? "--"} bpm · ${hoje.hrvMs ?? "--"} ms',
                icone: Icons.favorite_rounded,
                cor: Colors.pinkAccent,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // 11. Dias consecutivos de treinamento & 12. Descansos na semana
        Row(
          children: [
            Expanded(
              child: _CardIndicador(
                titulo: 'Dias seguidos treinando',
                valor: '$_diasConsecutivos dias',
                icone: Icons.local_fire_department_rounded,
                cor: Colors.orangeAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CardIndicador(
                titulo: 'Descansos na semana',
                valor: '$_descansosSemana dia(s)',
                icone: Icons.self_improvement_rounded,
                cor: Colors.tealAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 10 & 14 — Histórico de recuperação e respostas aos questionários
        const _SecaoTitulo('Histórico de recuperação e check-ins'),
        const SizedBox(height: 10),
        for (final item in _historico)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _moveriaCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _moveriaBorda),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _corScore(item.scoreRecuperacao)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${item.scoreRecuperacao}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: _corScore(item.scoreRecuperacao),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_formatarData(item.data)} · ${item.classificacao}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sono ${item.horasDormidas.toStringAsFixed(1)}h · '
                        'Fadiga ${item.nivelFadiga}/5 · '
                        'Dor ${item.dorMuscular}/5'
                        '${item.hrvMs != null ? ' · HRV ${item.hrvMs}ms' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: _moveriaTextoSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir check-in',
                  onPressed: () => _excluirCheckIn(item),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Text(
      titulo.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1.0,
        fontWeight: FontWeight.w700,
        color: _moveriaTextoSuave,
      ),
    );
  }
}

class _CardIndicador extends StatelessWidget {
  const _CardIndicador({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _moveriaBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icone, size: 20, color: cor),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: _moveriaTextoSuave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
