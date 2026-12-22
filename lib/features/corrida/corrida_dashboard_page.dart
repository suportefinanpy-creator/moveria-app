import 'package:material_ui/material_ui.dart';

import '../../data/moveria_store.dart';
import 'corrida_graficos.dart';
import 'corrida_mapa_resumo_page.dart';
import 'corrida_modelos.dart';
import 'corrida_registro_modelos.dart';
import 'execucao_corrida_page.dart';

const Color _corCard = Color(0xFF151C25);
const Color _corBorda = Color(0xFF293440);
const Color _corTextoSuave = Color(0xFFA5B0BC);
const Color _corLima = Color(0xFFC5E878);

enum _FiltroGrafico { volume, desempenho, comparativos, distribuicao }

class CorridaDashboardPage extends StatefulWidget {
  const CorridaDashboardPage({super.key, this.resumo, this.onIniciarCorrida});

  final ResumoDashboardCorrida? resumo;
  final VoidCallback? onIniciarCorrida;

  @override
  State<CorridaDashboardPage> createState() => _CorridaDashboardPageState();
}

class _CorridaDashboardPageState extends State<CorridaDashboardPage> {
  _FiltroGrafico _filtroAtivo = _FiltroGrafico.volume;
  final List<SessaoCorrida> _corridasSalvas = [];

  @override
  void initState() {
    super.initState();
    MoveriaStore.revision.addListener(_aoMudarDados);
    _carregarCorridas();
  }

  @override
  void dispose() {
    MoveriaStore.revision.removeListener(_aoMudarDados);
    super.dispose();
  }

  void _aoMudarDados() => _carregarCorridas();

  Future<void> _carregarCorridas() async {
    try {
      final corridas = await MoveriaStore.instance.listarCorridas();
      if (mounted) {
        setState(() {
          _corridasSalvas
            ..clear()
            ..addAll(corridas);
        });
      }
    } catch (erro) {
      if (mounted) _mostrarErroArmazenamento(erro);
    }
  }

  void _mostrarErroArmazenamento(Object erro) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Não foi possível salvar/carregar os dados locais: $erro',
        ),
      ),
    );
  }

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes';
  }

  String _formatarTempo(Duration d) {
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  Future<void> _iniciarNovaCorrida() async {
    if (widget.onIniciarCorrida != null) {
      widget.onIniciarCorrida!.call();
      return;
    }

    final sessao = await Navigator.of(context).push<SessaoCorrida>(
      MaterialPageRoute(builder: (_) => const ExecucaoCorridaPage()),
    );

    if (sessao != null && mounted) {
      try {
        await MoveriaStore.instance.salvarCorrida(sessao);
      } catch (erro) {
        if (!mounted) return;
        _mostrarErroArmazenamento(erro);
        return;
      }
      if (!mounted) return;
      setState(() {
        _corridasSalvas.removeWhere((corrida) => corrida.id == sessao.id);
        _corridasSalvas.insert(0, sessao);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Corrida salva! ${sessao.distanciaTotalKm.toStringAsFixed(2)} km · '
            '${sessao.tipo.rotulo}',
          ),
        ),
      );
    }
  }

  Future<void> _confirmarExclusaoCorrida(int index) async {
    final corrida = _corridasSalvas[index];
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _corCard,
        title: const Text(
          'Excluir corrida?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Deseja remover "${corrida.tipo.rotulo}" (${corrida.distanciaTotalKm.toStringAsFixed(2)} km)?',
          style: const TextStyle(color: _corTextoSuave),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;
    try {
      await MoveriaStore.instance.excluirCorrida(corrida.id);
    } catch (erro) {
      if (!mounted) return;
      _mostrarErroArmazenamento(erro);
      return;
    }
    if (!mounted) return;
    setState(() => _corridasSalvas.removeAt(index));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Corrida excluída.')));
  }

  ResumoDashboardCorrida _calcularResumoAtual() {
    if (widget.resumo != null && _corridasSalvas.isEmpty) {
      return widget.resumo!;
    }
    if (_corridasSalvas.isEmpty) {
      return ResumoDashboardCorrida.vazio();
    }

    final base = ResumoDashboardCorrida.vazio();
    double kmTotal = 0;
    int tempoTotalSeg = 0;
    int melhorRitmo = 0;
    double maiorDist = 0;
    int maiorDuracaoMin = 0;
    int calorias = 0;
    double elevacao = 0;
    final diasUnicos = <String>{};

    for (final c in _corridasSalvas) {
      kmTotal += c.distanciaTotalKm;
      tempoTotalSeg += c.tempoTotal.inSeconds;
      calorias += c.caloriasEstimadas;
      elevacao += c.elevacaoAcumuladaM;
      diasUnicos.add(
        '${c.dataHora.year}-${c.dataHora.month}-${c.dataHora.day}',
      );

      if (c.distanciaTotalKm > maiorDist) maiorDist = c.distanciaTotalKm;
      final durMin = (c.tempoTotal.inSeconds / 60).round();
      if (durMin > maiorDuracaoMin) maiorDuracaoMin = durMin;

      final ritmo = c.ritmoMedioSegPorKm;
      if (ritmo > 0 && (melhorRitmo == 0 || ritmo < melhorRitmo)) {
        melhorRitmo = ritmo;
      }
    }

    final qtd = _corridasSalvas.length;
    final tempoTotalMin = (tempoTotalSeg / 60).round();
    final ritmoMedio = kmTotal > 0 ? (tempoTotalSeg / kmTotal).round() : 0;
    final velMedia = tempoTotalSeg > 0 ? kmTotal / (tempoTotalSeg / 3600) : 0.0;
    final ultima = _corridasSalvas.first;

    return ResumoDashboardCorrida(
      kmMes: kmTotal,
      kmSemana: kmTotal,
      kmAno: kmTotal,
      totalCorridas: qtd,
      tempoTotalMin: tempoTotalMin,
      ritmoMedioSegPorKm: ritmoMedio,
      melhorRitmoSegPorKm: melhorRitmo,
      maiorDistanciaKm: maiorDist,
      maiorDuracaoMin: maiorDuracaoMin,
      mediaKmPorTreino: kmTotal / qtd,
      mediaTreinosPorSemana: qtd.toDouble(),
      caloriasTotaisMes: calorias,
      fcMediaBpm: base.fcMediaBpm,
      fcMaxBpm: base.fcMaxBpm,
      velocidadeMediaKmh: velMedia,
      elevacaoPositivaM: elevacao.round(),
      diasAtivosMes: diasUnicos.length,
      sequenciaMetas: base.sequenciaMetas,
      percentualPlanejamento: base.percentualPlanejamento,
      recordesRecentes: base.recordesRecentes,
      kmPorDia: _corridasSalvas
          .take(7)
          .toList()
          .reversed
          .map((c) => PontoSerie(_formatarData(c.dataHora), c.distanciaTotalKm))
          .toList(),
      kmPorSemana: base.kmPorSemana,
      kmPorMes: base.kmPorMes,
      evolucaoRitmo: _corridasSalvas
          .take(6)
          .toList()
          .reversed
          .map(
            (c) => PontoSerie(
              _formatarData(c.dataHora),
              c.ritmoMedioSegPorKm / 60.0,
            ),
          )
          .toList(),
      evolucaoVelocidade: _corridasSalvas
          .take(6)
          .toList()
          .reversed
          .map(
            (c) => PontoSerie(_formatarData(c.dataHora), c.velocidadeMediaKmh),
          )
          .toList(),
      evolucaoFc: base.evolucaoFc,
      evolucaoVolume: _corridasSalvas
          .take(6)
          .toList()
          .reversed
          .map((c) => PontoSerie(_formatarData(c.dataHora), c.distanciaTotalKm))
          .toList(),
      evolucaoDistanciaMax: base.evolucaoDistanciaMax,
      evolucaoTempo: _corridasSalvas
          .take(6)
          .toList()
          .reversed
          .map(
            (c) => PontoSerie(
              _formatarData(c.dataHora),
              c.tempoTotal.inMinutes.toDouble(),
            ),
          )
          .toList(),
      comparativoSemanas: base.comparativoSemanas,
      comparativoMeses: base.comparativoMeses,
      comparativoAnos: base.comparativoAnos,
      distribuicaoTiposTreino: base.distribuicaoTiposTreino,
      distribuicaoZonasFc: base.distribuicaoZonasFc,
      evolucaoCarga: base.evolucaoCarga,
      proximoTreinoTitulo: base.proximoTreinoTitulo,
      proximoTreinoSubtitulo: base.proximoTreinoSubtitulo,
      ultimaCorridaTitulo:
          '${ultima.tipo.rotulo} — ${ultima.distanciaTotalKm.toStringAsFixed(2)} km',
      ultimaCorridaSubtitulo:
          '${_formatarData(ultima.dataHora)} · ${_formatarTempo(ultima.tempoTotal)} · '
          '${ResumoDashboardCorrida.formatarRitmo(ultima.ritmoMedioSegPorKm)}',
      metaSemanalKm: base.metaSemanalKm,
      metaMensalKm: base.metaMensalKm,
      proximaProvaNome: base.proximaProvaNome,
      diasParaProximaProva: base.diasParaProximaProva,
      progressoProximaProva: base.progressoProximaProva,
      proximoRecordeAlvo: base.proximoRecordeAlvo,
      alertas: base.alertas,
      sugestaoRecuperacao: base.sugestaoRecuperacao,
      resumoSemanaTexto:
          'Você já registrou $qtd corrida(s), totalizando ${kmTotal.toStringAsFixed(2)} km '
          'com ritmo médio de ${ResumoDashboardCorrida.formatarRitmo(ritmoMedio)}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _calcularResumoAtual();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Cabeçalho + Atalho para iniciar corrida
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Corrida',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Dashboard de desempenho, metas e evolução.',
                    style: TextStyle(fontSize: 13, color: _corTextoSuave),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: _iniciarNovaCorrida,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Iniciar'),
              style: FilledButton.styleFrom(
                backgroundColor: _corLima,
                foregroundColor: const Color(0xFF0B1016),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Resumo da semana
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF19221D),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _corLima.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: _corLima, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  d.resumoSemanaTexto,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Próximo treino & Última corrida
        Row(
          children: [
            Expanded(
              child: _CardDestaqueRapido(
                etiqueta: 'PRÓXIMO TREINO',
                titulo: d.proximoTreinoTitulo,
                subtitulo: d.proximoTreinoSubtitulo,
                icone: Icons.event_rounded,
                cor: Colors.lightBlueAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CardDestaqueRapido(
                etiqueta: 'ÚLTIMA CORRIDA',
                titulo: d.ultimaCorridaTitulo,
                subtitulo: d.ultimaCorridaSubtitulo,
                icone: Icons.directions_run_rounded,
                cor: _corLima,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Meta semanal e mensal
        _CardMetas(
          kmSemana: d.kmSemana,
          metaSemana: d.metaSemanalKm,
          kmMes: d.kmMes,
          metaMes: d.metaMensalKm,
        ),
        const SizedBox(height: 20),

        // Histórico de corridas salvas (com abrir mapa e excluir)
        if (_corridasSalvas.isNotEmpty) ...[
          const _SecaoTitulo('Corridas salvas'),
          const SizedBox(height: 10),
          for (var i = 0; i < _corridasSalvas.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: _corCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _corBorda),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CorridaMapaResumoPage(sessao: _corridasSalvas[i]),
                    ),
                  );
                },
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF19221D),
                  child: Icon(Icons.map_rounded, color: _corLima, size: 20),
                ),
                title: Text(
                  '${_corridasSalvas[i].tipo.rotulo} · '
                  '${_corridasSalvas[i].distanciaTotalKm.toStringAsFixed(2)} km',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${_formatarData(_corridasSalvas[i].dataHora)} · '
                  '${_formatarTempo(_corridasSalvas[i].tempoTotal)} · '
                  '${ResumoDashboardCorrida.formatarRitmo(_corridasSalvas[i].ritmoMedioSegPorKm)}',
                  style: const TextStyle(color: _corTextoSuave, fontSize: 12),
                ),
                trailing: IconButton(
                  tooltip: 'Excluir corrida',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _confirmarExclusaoCorrida(i),
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],

        // 1.1 Indicadores principais
        const _SecaoTitulo('Indicadores principais'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _CardKpi(
              'Km no mês',
              '${d.kmMes.toStringAsFixed(1)} km',
              Icons.calendar_view_month_rounded,
              _corLima,
            ),
            _CardKpi(
              'Km na semana',
              '${d.kmSemana.toStringAsFixed(1)} km',
              Icons.view_week_rounded,
              Colors.lightBlueAccent,
            ),
            _CardKpi(
              'Km no ano',
              '${d.kmAno.toStringAsFixed(1)} km',
              Icons.public_rounded,
              _corLima,
            ),
            _CardKpi(
              'Corridas realizadas',
              '${d.totalCorridas}',
              Icons.directions_run_rounded,
              Colors.purpleAccent,
            ),
            _CardKpi(
              'Tempo total',
              ResumoDashboardCorrida.formatarTempoTotal(d.tempoTotalMin),
              Icons.timer_rounded,
              Colors.orangeAccent,
            ),
            _CardKpi(
              'Ritmo médio geral',
              d.ritmoMedioSegPorKm > 0
                  ? ResumoDashboardCorrida.formatarRitmo(d.ritmoMedioSegPorKm)
                  : '--:-- /km',
              Icons.speed_rounded,
              _corLima,
            ),
            _CardKpi(
              'Melhor ritmo',
              d.melhorRitmoSegPorKm > 0
                  ? ResumoDashboardCorrida.formatarRitmo(d.melhorRitmoSegPorKm)
                  : '--:-- /km',
              Icons.flash_on_rounded,
              Colors.amberAccent,
            ),
            _CardKpi(
              'Maior distância',
              '${d.maiorDistanciaKm.toStringAsFixed(1)} km',
              Icons.route_rounded,
              Colors.lightBlueAccent,
            ),
            _CardKpi(
              'Maior duração',
              ResumoDashboardCorrida.formatarTempoTotal(d.maiorDuracaoMin),
              Icons.hourglass_bottom_rounded,
              Colors.purpleAccent,
            ),
            _CardKpi(
              'Média km / treino',
              '${d.mediaKmPorTreino.toStringAsFixed(1)} km',
              Icons.straighten_rounded,
              Colors.tealAccent,
            ),
            _CardKpi(
              'Treinos / semana',
              '${d.mediaTreinosPorSemana.toStringAsFixed(1)}x',
              Icons.repeat_rounded,
              _corLima,
            ),
            _CardKpi(
              'Calorias estimadas',
              '${d.caloriasTotaisMes} kcal',
              Icons.local_fire_department_rounded,
              Colors.deepOrangeAccent,
            ),
            _CardKpi(
              'FC média',
              d.fcMediaBpm > 0 ? '${d.fcMediaBpm} bpm' : '-- bpm',
              Icons.favorite_rounded,
              Colors.pinkAccent,
            ),
            _CardKpi(
              'FC máxima',
              d.fcMaxBpm > 0 ? '${d.fcMaxBpm} bpm' : '-- bpm',
              Icons.monitor_heart_rounded,
              Colors.redAccent,
            ),
            _CardKpi(
              'Velocidade média',
              '${d.velocidadeMediaKmh.toStringAsFixed(1)} km/h',
              Icons.air_rounded,
              Colors.lightBlueAccent,
            ),
            _CardKpi(
              'Elevação positiva',
              '+${d.elevacaoPositivaM} m',
              Icons.terrain_rounded,
              Colors.greenAccent,
            ),
            _CardKpi(
              'Dias ativos',
              '${d.diasAtivosMes} dias',
              Icons.today_rounded,
              Colors.amberAccent,
            ),
            _CardKpi(
              'Sequência metas',
              '${d.sequenciaMetas} sem.',
              Icons.workspace_premium_rounded,
              _corLima,
            ),
            _CardKpi(
              'Planejamento',
              '${d.percentualPlanejamento.round()}%',
              Icons.check_circle_rounded,
              _corLima,
            ),
          ],
        ),
        const SizedBox(height: 22),

        // 1.2 Gráficos do dashboard
        const _SecaoTitulo('Gráficos de evolução'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chipFiltro('Volume (km)', _FiltroGrafico.volume),
            _chipFiltro('Desempenho', _FiltroGrafico.desempenho),
            _chipFiltro('Comparativos', _FiltroGrafico.comparativos),
            _chipFiltro('Distribuição', _FiltroGrafico.distribuicao),
          ],
        ),
        const SizedBox(height: 12),

        if (_filtroAtivo == _FiltroGrafico.volume) ...[
          CardGrafico(
            titulo: 'Quilometragem por corrida',
            subtitulo: 'Distância real registrada (km)',
            child: d.kmPorDia.isEmpty
                ? const _SemDadosGrafico()
                : GraficoBarras(dados: d.kmPorDia),
          ),
          const SizedBox(height: 12),
          CardGrafico(
            titulo: 'Evolução do volume de treinamento',
            subtitulo: 'Sessões recentes (km)',
            child: d.evolucaoVolume.length < 2
                ? const _SemDadosGrafico(
                    'Registre ao menos 2 corridas para ver a linha.',
                  )
                : GraficoLinha(dados: d.evolucaoVolume, unidade: 'km'),
          ),
          const SizedBox(height: 12),
          CardGrafico(
            titulo: 'Evolução do tempo de corrida',
            subtitulo: 'Minutos por sessão',
            child: d.evolucaoTempo.isEmpty
                ? const _SemDadosGrafico()
                : GraficoBarras(
                    dados: d.evolucaoTempo,
                    cor: Colors.purpleAccent,
                  ),
          ),
        ] else if (_filtroAtivo == _FiltroGrafico.desempenho) ...[
          CardGrafico(
            titulo: 'Evolução do ritmo médio',
            subtitulo: 'Minutos por km',
            child: d.evolucaoRitmo.length < 2
                ? const _SemDadosGrafico(
                    'Registre ao menos 2 corridas para ver a linha.',
                  )
                : GraficoLinha(dados: d.evolucaoRitmo, unidade: 'min/km'),
          ),
          const SizedBox(height: 12),
          CardGrafico(
            titulo: 'Evolução da velocidade',
            subtitulo: 'Velocidade média (km/h)',
            child: d.evolucaoVelocidade.length < 2
                ? const _SemDadosGrafico(
                    'Registre ao menos 2 corridas para ver a linha.',
                  )
                : GraficoLinha(
                    dados: d.evolucaoVelocidade,
                    cor: Colors.lightBlueAccent,
                    unidade: 'km/h',
                  ),
          ),
        ] else if (_filtroAtivo == _FiltroGrafico.comparativos) ...[
          CardGrafico(
            titulo: 'Comparativo entre semanas',
            subtitulo: 'Atual vs. anterior',
            child: d.comparativoSemanas.isEmpty
                ? const _SemDadosGrafico()
                : GraficoBarras(dados: d.comparativoSemanas, comparativo: true),
          ),
        ] else ...[
          CardGrafico(
            titulo: 'Distribuição dos tipos de treino',
            subtitulo: 'Proporção no mês atual',
            child: d.distribuicaoTiposTreino.isEmpty
                ? const _SemDadosGrafico()
                : GraficoDistribuicao(itens: d.distribuicaoTiposTreino),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _chipFiltro(String rotulo, _FiltroGrafico filtro) {
    final ativo = _filtroAtivo == filtro;
    return ChoiceChip(
      label: Text(rotulo),
      selected: ativo,
      onSelected: (_) => setState(() => _filtroAtivo = filtro),
      selectedColor: _corLima,
      backgroundColor: _corCard,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: ativo ? const Color(0xFF0B1016) : Colors.white,
      ),
    );
  }
}

class _SemDadosGrafico extends StatelessWidget {
  const _SemDadosGrafico([this.mensagem = 'Nenhuma corrida registrada ainda.']);
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          mensagem,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: _corTextoSuave),
        ),
      ),
    );
  }
}

class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1.0,
        fontWeight: FontWeight.w700,
        color: _corTextoSuave,
      ),
    );
  }
}

class _CardDestaqueRapido extends StatelessWidget {
  const _CardDestaqueRapido({
    required this.etiqueta,
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.cor,
  });

  final String etiqueta;
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, size: 16, color: cor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  etiqueta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                    color: cor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: _corTextoSuave),
          ),
        ],
      ),
    );
  }
}

class _CardMetas extends StatelessWidget {
  const _CardMetas({
    required this.kmSemana,
    required this.metaSemana,
    required this.kmMes,
    required this.metaMes,
  });

  final double kmSemana;
  final double metaSemana;
  final double kmMes;
  final double metaMes;

  @override
  Widget build(BuildContext context) {
    final progSem = metaSemana <= 0
        ? 0.0
        : (kmSemana / metaSemana).clamp(0.0, 1.0);
    final progMes = metaMes <= 0 ? 0.0 : (kmMes / metaMes).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Meta semanal',
                style: TextStyle(fontSize: 12, color: _corTextoSuave),
              ),
              Text(
                '${kmSemana.toStringAsFixed(1)} / ${metaSemana.toStringAsFixed(0)} km',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progSem,
              minHeight: 7,
              color: Colors.lightBlueAccent,
              backgroundColor: const Color(0xFF262D38),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Meta mensal',
                style: TextStyle(fontSize: 12, color: _corTextoSuave),
              ),
              Text(
                '${kmMes.toStringAsFixed(1)} / ${metaMes.toStringAsFixed(0)} km',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progMes,
              minHeight: 7,
              color: _corLima,
              backgroundColor: const Color(0xFF262D38),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardKpi extends StatelessWidget {
  const _CardKpi(this.titulo, this.valor, this.icone, this.cor);

  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icone, size: 18, color: cor),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: _corTextoSuave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
