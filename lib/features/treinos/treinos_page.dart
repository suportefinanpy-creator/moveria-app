import 'package:material_ui/material_ui.dart';

import '../../data/moveria_store.dart';
import 'detalhe_treino_sheet.dart';
import 'execucao_treino_page.dart';
import 'ficha_treino_modelos.dart';
import 'montar_treino_page.dart';
import 'treinos_modelos.dart';

const Color _moveriaCard = Color(0xFF161B22);
const Color _moveriaCardDestaque = Color(0xFF1C2318);
const Color _moveriaBorda = Color(0xFF2A313C);
const Color _moveriaTextoSuave = Color(0xFF9AA4B2);
const Color _moveriaLima = Color(0xFFB4F000);

enum _TipoDestaque { emAndamento, agendado, ultimo }

class TreinosPage extends StatefulWidget {
  const TreinosPage({
    super.key,
    this.resumo,
    this.onIniciarTreino,
    this.onRegistrarManual,
    this.onExcluirTreino,
  });

  final ResumoTreinamentos? resumo;
  final VoidCallback? onIniciarTreino;
  final VoidCallback? onRegistrarManual;
  final ValueChanged<RegistroTreino>? onExcluirTreino;

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

class _TreinosPageState extends State<TreinosPage> {
  late List<RegistroTreino> _historico;
  final List<FichaTreino> _fichas = [];
  RegistroTreino? _emAndamento;
  RegistroTreino? _proximoTreino;
  RegistroTreino? _ultimoTreino;

  @override
  void initState() {
    super.initState();
    MoveriaStore.revision.addListener(_aoMudarDados);
    _carregarDados(widget.resumo ?? ResumoTreinamentos.vazio());
    _carregarTreinosSalvos();
  }

  @override
  void dispose() {
    MoveriaStore.revision.removeListener(_aoMudarDados);
    super.dispose();
  }

  void _aoMudarDados() => _carregarTreinosSalvos();

  Future<void> _carregarTreinosSalvos() async {
    try {
      final dadosLocais = await Future.wait([
        MoveriaStore.instance.listarTreinos(),
        MoveriaStore.instance.listarFichas(),
      ]);
      final treinos = dadosLocais[0] as List<RegistroTreino>;
      final fichas = dadosLocais[1] as List<FichaTreino>;
      if (!mounted) return;
      setState(() {
        _historico
          ..clear()
          ..addAll(treinos);
        final concluidos = treinos
            .where((t) => t.status == StatusTreino.concluido)
            .toList();
        _ultimoTreino = concluidos.isEmpty ? null : concluidos.first;
        final emAndamento = treinos
            .where((t) => t.status == StatusTreino.emAndamento)
            .toList();
        _emAndamento = emAndamento.isEmpty ? null : emAndamento.first;
        final agendados = treinos
            .where((t) => t.status == StatusTreino.agendado)
            .toList();
        _proximoTreino = agendados.isEmpty ? null : agendados.first;
        _fichas
          ..clear()
          ..addAll(fichas);
      });
    } catch (erro) {
      _avisoAcao(
        'Não foi possível carregar os treinos salvos no aparelho: $erro',
      );
    }
  }

  @override
  void didUpdateWidget(covariant TreinosPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resumo != widget.resumo && widget.resumo != null) {
      _carregarDados(widget.resumo!);
    }
  }

  void _carregarDados(ResumoTreinamentos resumo) {
    _historico = List<RegistroTreino>.from(resumo.historicoRecente);
    _emAndamento = resumo.treinoEmAndamento;
    _proximoTreino = resumo.proximoTreino;
    _ultimoTreino = resumo.ultimoTreinoRealizado;
  }

  ResumoTreinamentos _resumoDosRegistros() {
    final agora = DateTime.now();
    final inicioSemana = DateTime(
      agora.year,
      agora.month,
      agora.day,
    ).subtract(Duration(days: agora.weekday - 1));
    final semana = _historico
        .where((treino) => !treino.dataHora.isBefore(inicioSemana))
        .toList();
    final concluidos = semana
        .where((treino) => treino.status == StatusTreino.concluido)
        .toList();
    final dias = List<bool>.filled(7, false);
    final grupos = <String, int>{};
    for (final treino in concluidos) {
      dias[treino.dataHora.weekday - 1] = true;
      grupos.update(
        treino.grupoMuscular,
        (quantidade) => quantidade + 1,
        ifAbsent: () => 1,
      );
    }
    final diasTreino =
        _historico
            .where((treino) => treino.status == StatusTreino.concluido)
            .map(
              (treino) => DateTime(
                treino.dataHora.year,
                treino.dataHora.month,
                treino.dataHora.day,
              ),
            )
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    var sequencia = 0;
    var diaEsperado = DateTime(agora.year, agora.month, agora.day);
    for (final dia in diasTreino) {
      if (dia == diaEsperado ||
          dia == diaEsperado.subtract(const Duration(days: 1))) {
        sequencia++;
        diaEsperado = dia.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    final quantidade = grupos.values.fold<int>(
      0,
      (soma, valor) => soma + valor,
    );
    final intensidadeInformada = concluidos
        .where((t) => t.intensidade > 0)
        .toList();
    return ResumoTreinamentos(
      proximoTreino: _proximoTreino,
      treinoEmAndamento: _emAndamento,
      ultimoTreinoRealizado: _ultimoTreino,
      historicoRecente: _historico,
      cancelados: semana
          .where((t) => t.status == StatusTreino.cancelado)
          .length,
      naoRealizados: semana
          .where((t) => t.status == StatusTreino.naoRealizado)
          .length,
      aguardandoConclusao: semana
          .where((t) => t.status == StatusTreino.aguardandoConclusao)
          .length,
      programadosSemana: semana
          .where((t) => t.status == StatusTreino.agendado)
          .length,
      tempoMedioMinutos: concluidos.isEmpty
          ? 0
          : (concluidos.fold<int>(0, (soma, t) => soma + t.duracaoMinutos) /
                    concluidos.length)
                .round(),
      intensidadeMedia: intensidadeInformada.isEmpty
          ? 0
          : intensidadeInformada.fold<double>(
                  0,
                  (soma, t) => soma + t.intensidade,
                ) /
                intensidadeInformada.length,
      volumeSemanalKg: concluidos.fold<double>(
        0,
        (soma, t) => soma + t.volumeKg,
      ),
      frequenciaSemanal: concluidos.length,
      diasAtivosSemana: dias,
      seriesConcluidasSemana: concluidos.fold<int>(
        0,
        (soma, t) =>
            soma +
            t.exercicios.fold<int>(
              0,
              (sub, exercicio) => sub + exercicio.series.length,
            ),
      ),
      seriesMetaSemana: 0,
      diasSeguidosTreinando: sequencia,
      distribuicaoMuscular: grupos.entries
          .map(
            (entry) => DistribuicaoMuscular(
              grupo: entry.key,
              percentual: quantidade == 0 ? 0 : entry.value * 100 / quantidade,
              treinosNaSemana: entry.value,
              idealPercentual: 0,
            ),
          )
          .toList(),
    );
  }

  String _formatarData(DateTime data) {
    final d = data.day.toString().padLeft(2, '0');
    final m = data.month.toString().padLeft(2, '0');
    return '$d/$m';
  }

  String _rotuloStatus(StatusTreino status) {
    return switch (status) {
      StatusTreino.agendado => 'Agendado',
      StatusTreino.emAndamento => 'Em andamento',
      StatusTreino.concluido => 'Concluído',
      StatusTreino.aguardandoConclusao => 'Aguardando',
      StatusTreino.cancelado => 'Cancelado',
      StatusTreino.naoRealizado => 'Não realizado',
    };
  }

  Color _corStatus(StatusTreino status) {
    return switch (status) {
      StatusTreino.agendado => Colors.lightBlueAccent,
      StatusTreino.emAndamento => _moveriaLima,
      StatusTreino.concluido => _moveriaLima,
      StatusTreino.aguardandoConclusao => Colors.amberAccent,
      StatusTreino.cancelado => Colors.redAccent,
      StatusTreino.naoRealizado => Colors.orangeAccent,
    };
  }

  void _avisoAcao(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _abrirExecucaoTreino({
    required String nomeTreino,
    required String grupoMuscular,
    FichaTreino? ficha,
  }) async {
    final historicoRecente =
        _historico
            .where((treino) => treino.status == StatusTreino.concluido)
            .toList()
          ..sort((a, b) => b.dataHora.compareTo(a.dataHora));
    final exerciciosIniciais = ficha?.exercicios.map((exercicio) {
      ExercicioRealizado? anterior;
      for (final treino in historicoRecente) {
        for (final registrado in treino.exercicios) {
          if (registrado.nome.toLowerCase() == exercicio.nome.toLowerCase()) {
            anterior = registrado;
            break;
          }
        }
        if (anterior != null) break;
      }

      return ExercicioExecucao(
        nome: exercicio.nome,
        descansoSegundos: exercicio.descansoSegundos,
        tecnica: exercicio.tecnica,
        series: exercicio.series.asMap().entries.map((entry) {
          final anteriores = anterior?.series ?? const <SerieRealizada>[];
          final serieAnterior = anteriores.isEmpty
              ? null
              : anteriores[entry.key.clamp(0, anteriores.length - 1)];
          return SerieExecucao(
            cargaKg: serieAnterior?.cargaKg ?? entry.value.cargaKg,
            repeticoes: serieAnterior?.repeticoes ?? entry.value.repeticoes,
            tipo: entry.value.tipo,
          );
        }).toList(),
      );
    }).toList();

    final resultado = await Navigator.of(context).push<RegistroTreino>(
      MaterialPageRoute(
        builder: (_) => ExecucaoTreinoPage(
          nomeTreino: nomeTreino,
          grupoMuscular: grupoMuscular,
          exerciciosIniciais: exerciciosIniciais,
        ),
      ),
    );
    if (resultado != null && mounted) {
      try {
        await MoveriaStore.instance.salvarTreino(resultado);
      } catch (erro) {
        _avisoAcao('Treino não foi salvo no aparelho: $erro');
        return;
      }
      setState(() {
        _ultimoTreino = resultado;
        _historico.insert(0, resultado);
      });
      _avisoAcao(
        'Treino "${resultado.nome}" concluído! Volume: ${resultado.volumeKg.round()} kg',
      );
    }
  }

  Future<void> _abrirMontarTreino({
    FichaTreino? fichaExistente,
    int? index,
  }) async {
    final ficha = await Navigator.of(context).push<FichaTreino>(
      MaterialPageRoute(
        builder: (_) => MontarTreinoPage(fichaInicial: fichaExistente),
      ),
    );
    if (ficha != null && mounted) {
      try {
        await MoveriaStore.instance.salvarFicha(ficha);
      } catch (erro) {
        _avisoAcao('Não foi possível salvar a ficha no aparelho: $erro');
        return;
      }
      setState(() {
        if (index != null) {
          _fichas[index] = ficha;
        } else {
          _fichas.add(ficha);
        }
      });
      _avisoAcao(
        'Ficha "${ficha.nome}" salva com ${ficha.exercicios.length} exercícios e ${ficha.totalSeries} séries!',
      );
    }
  }

  Future<void> _confirmarExclusaoFicha(int index) async {
    final ficha = _fichas[index];
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _moveriaCard,
        title: const Text(
          'Excluir ficha?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Deseja remover a ficha "${ficha.nome}"? Essa ação não pode ser desfeita.',
          style: const TextStyle(color: _moveriaTextoSuave),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
      await MoveriaStore.instance.excluirFicha(ficha.id);
    } catch (erro) {
      _avisoAcao('Não foi possível excluir a ficha salva: $erro');
      return;
    }
    setState(() => _fichas.removeAt(index));
    _avisoAcao('Ficha "${ficha.nome}" excluída.');
  }

  Future<void> _editarDestaque(
    _TipoDestaque tipo,
    RegistroTreino treino,
  ) async {
    final nomeCtrl = TextEditingController(text: treino.nome);
    final grupoCtrl = TextEditingController(text: treino.grupoMuscular);
    final duracaoCtrl = TextEditingController(text: '${treino.duracaoMinutos}');

    final atualizado = await showModalBottomSheet<RegistroTreino>(
      context: context,
      backgroundColor: _moveriaCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Editar treino',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nomeCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Nome do treino',
                labelStyle: TextStyle(color: _moveriaTextoSuave),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaBorda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaLima),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: grupoCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Grupo muscular',
                labelStyle: TextStyle(color: _moveriaTextoSuave),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaBorda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaLima),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: duracaoCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Duração (min)',
                labelStyle: TextStyle(color: _moveriaTextoSuave),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaBorda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _moveriaLima),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final novoNome = nomeCtrl.text.trim();
                  final novoGrupo = grupoCtrl.text.trim();
                  final novaDuracao =
                      int.tryParse(duracaoCtrl.text.trim()) ??
                      treino.duracaoMinutos;

                  Navigator.pop(
                    ctx,
                    RegistroTreino(
                      id: treino.id,
                      nome: novoNome.isEmpty ? treino.nome : novoNome,
                      grupoMuscular: novoGrupo.isEmpty
                          ? treino.grupoMuscular
                          : novoGrupo,
                      dataHora: treino.dataHora,
                      duracaoMinutos: novaDuracao,
                      intensidade: treino.intensidade,
                      volumeKg: treino.volumeKg,
                      status: treino.status,
                      exercicios: treino.exercicios,
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _moveriaLima,
                  foregroundColor: const Color(0xFF0E1117),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
                child: const Text('Salvar alterações'),
              ),
            ),
          ],
        ),
      ),
    );

    nomeCtrl.dispose();
    grupoCtrl.dispose();
    duracaoCtrl.dispose();

    if (atualizado == null || !mounted) return;

    try {
      await MoveriaStore.instance.salvarTreino(atualizado);
    } catch (erro) {
      _avisoAcao('Não foi possível salvar a alteração: $erro');
      return;
    }

    setState(() {
      switch (tipo) {
        case _TipoDestaque.emAndamento:
          _emAndamento = atualizado;
        case _TipoDestaque.agendado:
          _proximoTreino = atualizado;
        case _TipoDestaque.ultimo:
          _ultimoTreino = atualizado;
      }
      final idx = _historico.indexWhere((t) => t.id == atualizado.id);
      if (idx != -1) _historico[idx] = atualizado;
    });
    _avisoAcao('Treino "${atualizado.nome}" atualizado.');
  }

  Future<void> _confirmarExclusaoDestaque(
    _TipoDestaque tipo,
    RegistroTreino treino,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _moveriaCard,
        title: const Text(
          'Excluir treino?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Deseja remover "${treino.nome}"? Essa ação não pode ser desfeita.',
          style: const TextStyle(color: _moveriaTextoSuave),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
      await MoveriaStore.instance.excluirTreino(treino.id);
    } catch (erro) {
      _avisoAcao('Não foi possível excluir o treino salvo: $erro');
      return;
    }

    setState(() {
      switch (tipo) {
        case _TipoDestaque.emAndamento:
          _emAndamento = null;
        case _TipoDestaque.agendado:
          _proximoTreino = null;
        case _TipoDestaque.ultimo:
          _ultimoTreino = null;
      }
      _historico.removeWhere((item) => item.id == treino.id);
    });
    widget.onExcluirTreino?.call(treino);
    _avisoAcao('Treino "${treino.nome}" excluído.');
  }

  Future<void> _confirmarExclusao(RegistroTreino treino) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _moveriaCard,
        title: const Text(
          'Excluir treino?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Deseja remover "${treino.nome}" do histórico? '
          'Essa ação não pode ser desfeita.',
          style: const TextStyle(color: _moveriaTextoSuave),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
      await MoveriaStore.instance.excluirTreino(treino.id);
    } catch (erro) {
      _avisoAcao('Não foi possível excluir o treino salvo: $erro');
      return;
    }

    setState(() {
      _historico.removeWhere((item) => item.id == treino.id);
      if (_emAndamento?.id == treino.id) _emAndamento = null;
      if (_proximoTreino?.id == treino.id) _proximoTreino = null;
      if (_ultimoTreino?.id == treino.id) _ultimoTreino = null;
    });
    widget.onExcluirTreino?.call(treino);
    _avisoAcao('Treino "${treino.nome}" excluído.');
  }

  @override
  Widget build(BuildContext context) {
    final dados = widget.resumo ?? _resumoDosRegistros();
    final tema = Theme.of(context);
    final alertaFadiga = dados.alertaFadiga;
    final avisoMuscular = dados.avisoEquilibrioMuscular;
    final recordes = ResumoTreinamentos.calcularRecordesAutomaticos(_historico);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Cabeçalho
        Text(
          'Treinos',
          style: tema.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Gerencie sua rotina, monte fichas e registre sessões.',
          style: TextStyle(fontSize: 13, color: _moveriaTextoSuave),
        ),
        const SizedBox(height: 16),

        // 14. Atalho para iniciar + Montar treino
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed:
                    widget.onIniciarTreino ??
                    () => _abrirExecucaoTreino(
                      nomeTreino:
                          _proximoTreino?.nome ?? 'Treino A — Peito e Tríceps',
                      grupoMuscular:
                          _proximoTreino?.grupoMuscular ?? 'Superior',
                    ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Iniciar treino'),
                style: FilledButton.styleFrom(
                  backgroundColor: _moveriaLima,
                  foregroundColor: const Color(0xFF0E1117),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    widget.onRegistrarManual ?? () => _abrirMontarTreino(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Montar treino'),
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

        // ALERTA INTELIGENTE DE FADIGA / RECUPERAÇÃO
        if (alertaFadiga != null) ...[
          _CardAlertaFadiga(
            mensagem: alertaFadiga,
            diasSeguidos: dados.diasSeguidosTreinando,
            intensidade: dados.intensidadeMedia,
          ),
          const SizedBox(height: 16),
        ],

        // 2. Treino em andamento (com editar e excluir)
        if (_emAndamento != null) ...[
          _CardDestaqueTreino(
            etiqueta: 'EM ANDAMENTO AGORA',
            titulo: _emAndamento!.nome,
            subtitulo:
                '${_emAndamento!.duracaoMinutos} min decorridos · '
                '${_emAndamento!.volumeKg.round()} kg',
            icone: Icons.bolt_rounded,
            corDestaque: _moveriaLima,
            fundoDestaque: true,
            onTap: () => _abrirExecucaoTreino(
              nomeTreino: _emAndamento!.nome,
              grupoMuscular: _emAndamento!.grupoMuscular,
            ),
            onEditar: () =>
                _editarDestaque(_TipoDestaque.emAndamento, _emAndamento!),
            onExcluir: () => _confirmarExclusaoDestaque(
              _TipoDestaque.emAndamento,
              _emAndamento!,
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 1. Próximo treino agendado (com editar e excluir)
        if (_proximoTreino != null) ...[
          _CardDestaqueTreino(
            etiqueta: 'PRÓXIMO TREINO AGENDADO',
            titulo: _proximoTreino!.nome,
            subtitulo:
                '${_formatarData(_proximoTreino!.dataHora)} · '
                '${_proximoTreino!.duracaoMinutos} min previstos',
            icone: Icons.event_rounded,
            corDestaque: Colors.lightBlueAccent,
            onEditar: () =>
                _editarDestaque(_TipoDestaque.agendado, _proximoTreino!),
            onExcluir: () => _confirmarExclusaoDestaque(
              _TipoDestaque.agendado,
              _proximoTreino!,
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 3. Último treino realizado (com editar e excluir)
        if (_ultimoTreino != null) ...[
          _CardDestaqueTreino(
            etiqueta: 'ÚLTIMO TREINO REALIZADO',
            titulo: _ultimoTreino!.nome,
            subtitulo:
                '${_formatarData(_ultimoTreino!.dataHora)} · '
                '${_ultimoTreino!.duracaoMinutos} min · '
                '${_ultimoTreino!.volumeKg.round()} kg',
            icone: Icons.check_circle_rounded,
            corDestaque: _moveriaLima,
            onTap: () => mostrarDetalheTreino(context, treino: _ultimoTreino!),
            onEditar: () =>
                _editarDestaque(_TipoDestaque.ultimo, _ultimoTreino!),
            onExcluir: () => _confirmarExclusaoDestaque(
              _TipoDestaque.ultimo,
              _ultimoTreino!,
            ),
          ),
          const SizedBox(height: 20),
        ],

        // MINHAS FICHAS DE TREINO
        if (_fichas.isNotEmpty) ...[
          const _TituloSecao(titulo: 'Minhas fichas de treino'),
          const SizedBox(height: 10),
          for (var i = 0; i < _fichas.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CardDestaqueTreino(
                etiqueta: _fichas[i].grupoPrincipal.toUpperCase(),
                titulo: _fichas[i].nome,
                subtitulo:
                    '${_fichas[i].exercicios.length} exercícios · '
                    '${_fichas[i].totalSeries} séries · '
                    '${_fichas[i].duracaoEstimadaMin} min',
                icone: Icons.list_alt_rounded,
                corDestaque: _moveriaLima,
                onTap: () => _abrirExecucaoTreino(
                  nomeTreino: _fichas[i].nome,
                  grupoMuscular: _fichas[i].grupoPrincipal,
                  ficha: _fichas[i],
                ),
                onEditar: () =>
                    _abrirMontarTreino(fichaExistente: _fichas[i], index: i),
                onExcluir: () => _confirmarExclusaoFicha(i),
              ),
            ),
          const SizedBox(height: 12),
        ],

        // 13. Calendário resumido de atividades
        const _TituloSecao(titulo: 'Calendário da semana'),
        const SizedBox(height: 10),
        _CalendarioSemanal(diasAtivos: dados.diasAtivosSemana),
        const SizedBox(height: 20),

        // 8, 9, 10, 11, 12 — Métricas da semana
        const _TituloSecao(titulo: 'Resumo de desempenho'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _CardMetrica(
              titulo: 'Programados (sem.)',
              valor: '${dados.programadosSemana}',
              icone: Icons.calendar_month_rounded,
              cor: Colors.lightBlueAccent,
            ),
            _CardMetrica(
              titulo: 'Tempo médio',
              valor: dados.frequenciaSemanal == 0
                  ? '--'
                  : '${dados.tempoMedioMinutos} min',
              icone: Icons.timer_outlined,
              cor: Colors.purpleAccent,
            ),
            _CardMetrica(
              titulo: 'Intensidade média',
              valor: dados.intensidadeMedia <= 0
                  ? '--'
                  : '${dados.intensidadeMedia.toStringAsFixed(1).replaceAll('.', ',')} / 10',
              icone: Icons.speed_rounded,
              cor: Colors.orangeAccent,
            ),
            _CardMetrica(
              titulo: 'Volume semanal',
              valor: dados.frequenciaSemanal == 0
                  ? '--'
                  : '${dados.volumeSemanalKg.round()} kg',
              icone: Icons.bar_chart_rounded,
              cor: _moveriaLima,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // SÉRIES CONCLUÍDAS NA SEMANA
        _CardSeriesSemana(
          concluidas: dados.seriesConcluidasSemana,
          meta: dados.seriesMetaSemana,
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _moveriaCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _moveriaBorda),
          ),
          child: Row(
            children: [
              const Icon(Icons.repeat_rounded, size: 20, color: _moveriaLima),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Frequência de treinamento',
                  style: TextStyle(fontSize: 13, color: _moveriaTextoSuave),
                ),
              ),
              Text(
                '${dados.frequenciaSemanal}x / semana',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // EQUILÍBRIO / DISTRIBUIÇÃO POR GRUPO MUSCULAR
        const _TituloSecao(titulo: 'Equilíbrio muscular (semana)'),
        const SizedBox(height: 10),
        _CardEquilibrioMuscular(
          distribuicao: dados.distribuicaoMuscular,
          aviso: avisoMuscular,
        ),
        const SizedBox(height: 20),

        // RECORDES PESSOAIS (RPs) AUTOMÁTICOS
        const _TituloSecao(titulo: 'Recordes pessoais (RPs)'),
        const SizedBox(height: 10),
        _CardRecordesPessoais(recordes: recordes, formatarData: _formatarData),
        const SizedBox(height: 20),

        // 5, 6, 7 — Status e pendências
        const _TituloSecao(titulo: 'Status dos treinamentos'),
        const SizedBox(height: 10),
        Row(
          children: [
            _MiniStatus(
              titulo: 'Aguardando',
              quantidade: dados.aguardandoConclusao,
              cor: Colors.amberAccent,
            ),
            const SizedBox(width: 10),
            _MiniStatus(
              titulo: 'Cancelados',
              quantidade: dados.cancelados,
              cor: Colors.redAccent,
            ),
            const SizedBox(width: 10),
            _MiniStatus(
              titulo: 'Não realizados',
              quantidade: dados.naoRealizados,
              cor: Colors.orangeAccent,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 4. Histórico dos últimos treinamentos (clicável para abrir detalhes)
        const _TituloSecao(titulo: 'Últimos treinamentos'),
        const SizedBox(height: 10),
        if (_historico.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _moveriaCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _moveriaBorda),
            ),
            child: const Center(
              child: Text(
                'Nenhum treino no histórico.',
                style: TextStyle(color: _moveriaTextoSuave),
              ),
            ),
          )
        else
          ..._historico.map((treino) {
            final cor = _corStatus(treino.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: _moveriaCard,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => mostrarDetalheTreino(context, treino: treino),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _moveriaBorda),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: cor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.fitness_center_rounded,
                            color: cor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                treino.nome,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatarData(treino.dataHora)} · '
                                '${treino.duracaoMinutos} min · '
                                '${treino.volumeKg.round()} kg',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _moveriaTextoSuave,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _rotuloStatus(treino.status),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: cor,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Opções',
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: _moveriaTextoSuave,
                            size: 20,
                          ),
                          color: _moveriaCard,
                          onSelected: (opcao) {
                            if (opcao == 'detalhes') {
                              mostrarDetalheTreino(context, treino: treino);
                            } else if (opcao == 'excluir') {
                              _confirmarExclusao(treino);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem<String>(
                              value: 'detalhes',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.visibility_outlined,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Ver detalhes',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'excluir',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Excluir',
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _TituloSecao extends StatelessWidget {
  const _TituloSecao({required this.titulo});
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

class _CardAlertaFadiga extends StatelessWidget {
  const _CardAlertaFadiga({
    required this.mensagem,
    required this.diasSeguidos,
    required this.intensidade,
  });

  final String mensagem;
  final int diasSeguidos;
  final double intensidade;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2113),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orangeAccent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ALERTA DE RECUPERAÇÃO ($diasSeguidos dias seguidos · RPE ${intensidade.toStringAsFixed(1).replaceAll('.', ',')})',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                    color: Colors.orangeAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mensagem,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSeriesSemana extends StatelessWidget {
  const _CardSeriesSemana({required this.concluidas, required this.meta});

  final int concluidas;
  final int meta;

  @override
  Widget build(BuildContext context) {
    final progresso = meta <= 0 ? 0.0 : (concluidas / meta).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _moveriaBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.layers_rounded, size: 18, color: _moveriaLima),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Séries concluídas na semana',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _moveriaTextoSuave,
                  ),
                ),
              ),
              Text(
                meta <= 0 ? '$concluidas séries' : '$concluidas / $meta séries',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          if (meta > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progresso,
                minHeight: 8,
                color: _moveriaLima,
                backgroundColor: const Color(0xFF262D38),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardEquilibrioMuscular extends StatelessWidget {
  const _CardEquilibrioMuscular({required this.distribuicao, this.aviso});

  final List<DistribuicaoMuscular> distribuicao;
  final String? aviso;

  static const _cores = [
    _moveriaLima,
    Colors.lightBlueAccent,
    Colors.orangeAccent,
    Colors.purpleAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _moveriaBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < distribuicao.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  distribuicao[i].grupo,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${distribuicao[i].percentual.round()}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _cores[i % _cores.length],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (distribuicao[i].percentual / 100).clamp(0.0, 1.0),
                minHeight: 8,
                color: _cores[i % _cores.length],
                backgroundColor: const Color(0xFF262D38),
              ),
            ),
            if (i < distribuicao.length - 1) const SizedBox(height: 12),
          ],
          if (aviso != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1117),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _moveriaBorda),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: Colors.amberAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      aviso!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _moveriaTextoSuave,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardRecordesPessoais extends StatelessWidget {
  const _CardRecordesPessoais({
    required this.recordes,
    required this.formatarData,
  });

  final List<RecordePessoal> recordes;
  final String Function(DateTime) formatarData;

  @override
  Widget build(BuildContext context) {
    final top = recordes.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _moveriaBorda),
      ),
      child: top.isEmpty
          ? const Text(
              'Conclua treinos com carga para registrar seus RPs automaticamente.',
              style: TextStyle(fontSize: 12, color: _moveriaTextoSuave),
            )
          : Column(
              children: [
                for (var i = 0; i < top.length; i++) ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.amberAccent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 18,
                          color: Colors.amberAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              top[i].exercicio,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Atualizado em ${formatarData(top[i].data)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: _moveriaTextoSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${top[i].cargaKg.toStringAsFixed(top[i].cargaKg == top[i].cargaKg.roundToDouble() ? 0 : 1)} kg × ${top[i].repeticoes}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _moveriaLima,
                        ),
                      ),
                    ],
                  ),
                  if (i < top.length - 1) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: _moveriaBorda),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
    );
  }
}

class _CardDestaqueTreino extends StatelessWidget {
  const _CardDestaqueTreino({
    required this.etiqueta,
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.corDestaque,
    this.fundoDestaque = false,
    this.onTap,
    this.onEditar,
    this.onExcluir,
  });

  final String etiqueta;
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final Color corDestaque;
  final bool fundoDestaque;
  final VoidCallback? onTap;
  final VoidCallback? onEditar;
  final VoidCallback? onExcluir;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fundoDestaque ? _moveriaCardDestaque : _moveriaCard,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 6, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: fundoDestaque
                  ? corDestaque.withValues(alpha: 0.45)
                  : _moveriaBorda,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: corDestaque.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icone, color: corDestaque, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      etiqueta,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w800,
                        color: corDestaque,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _moveriaTextoSuave,
                      ),
                    ),
                  ],
                ),
              ),
              if (onEditar != null || onExcluir != null)
                PopupMenuButton<String>(
                  tooltip: 'Opções',
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: _moveriaTextoSuave,
                    size: 20,
                  ),
                  color: _moveriaCard,
                  onSelected: (opcao) {
                    if (opcao == 'editar') {
                      onEditar?.call();
                    } else if (opcao == 'excluir') {
                      onExcluir?.call();
                    }
                  },
                  itemBuilder: (_) => [
                    if (onEditar != null)
                      const PopupMenuItem<String>(
                        value: 'editar',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Editar',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    if (onExcluir != null)
                      const PopupMenuItem<String>(
                        value: 'excluir',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Excluir',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarioSemanal extends StatelessWidget {
  const _CalendarioSemanal({required this.diasAtivos});
  final List<bool> diasAtivos;

  static const _rotulos = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _moveriaBorda),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < 7; i++)
            Column(
              children: [
                Text(
                  _rotulos[i],
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _moveriaTextoSuave,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < diasAtivos.length && diasAtivos[i]
                        ? _moveriaLima
                        : const Color(0xFF212834),
                  ),
                  child: Icon(
                    i < diasAtivos.length && diasAtivos[i]
                        ? Icons.check_rounded
                        : Icons.remove_rounded,
                    size: 16,
                    color: i < diasAtivos.length && diasAtivos[i]
                        ? const Color(0xFF0E1117)
                        : _moveriaTextoSuave,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CardMetrica extends StatelessWidget {
  const _CardMetrica({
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
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: _moveriaTextoSuave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatus extends StatelessWidget {
  const _MiniStatus({
    required this.titulo,
    required this.quantidade,
    required this.cor,
  });

  final String titulo;
  final int quantidade;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: _moveriaCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _moveriaBorda),
        ),
        child: Column(
          children: [
            Text(
              '$quantidade',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: cor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              titulo,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: _moveriaTextoSuave),
            ),
          ],
        ),
      ),
    );
  }
}

