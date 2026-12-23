import 'package:forui/forui.dart';

import '../../theme/moveria_design.dart';

import 'package:material_ui/material_ui.dart';

import 'ficha_treino_modelos.dart';

const Color _moveriaFundo = Color(0xFF0C1219);
const Color _moveriaCard = Color(0xFF151E28);
const Color _moveriaBorda = Color(0xFF2B3946);
const Color _moveriaTextoSuave = Color(0xFFA0ADB9);
const Color _moveriaLima = Color(0xFF70D8CB);

class MontarTreinoPage extends StatefulWidget {
  const MontarTreinoPage({super.key, this.fichaInicial});

  final FichaTreino? fichaInicial;

  @override
  State<MontarTreinoPage> createState() => _MontarTreinoPageState();
}

class _MontarTreinoPageState extends State<MontarTreinoPage> {
  final _nomeCtrl = TextEditingController();
  final _observacoesCtrl = TextEditingController();
  final _duracaoCtrl = TextEditingController(text: '55');

  String _grupoPrincipal = 'Peito / Tríceps';
  double _intensidadeAlvo = 8.0;
  final List<int> _diasSelecionados = [];
  final List<ExercicioFicha> _exercicios = [];
  bool _editorExercicioAberto = false;
  ExercicioFicha? _exercicioEditando;
  int? _indiceExercicioEditando;

  static const _grupos = [
    'Peito / Tríceps',
    'Costas / Bíceps',
    'Pernas',
    'Ombros / Core',
    'Full Body',
    'Superior',
    'Inferior',
    'Cardio / Funcional',
  ];

  static const _rotulosDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  void initState() {
    super.initState();
    final f = widget.fichaInicial;
    if (f != null) {
      _nomeCtrl.text = f.nome;
      _observacoesCtrl.text = f.observacoes;
      _duracaoCtrl.text = '${f.duracaoEstimadaMin}';
      _grupoPrincipal = f.grupoPrincipal;
      _intensidadeAlvo = f.intensidadeAlvo;
      _diasSelecionados.addAll(f.diasSemana);
      _exercicios.addAll(f.exercicios);
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _observacoesCtrl.dispose();
    _duracaoCtrl.dispose();
    super.dispose();
  }

  void _alternarDia(int index) {
    setState(() {
      if (_diasSelecionados.contains(index)) {
        _diasSelecionados.remove(index);
      } else {
        _diasSelecionados.add(index);
        _diasSelecionados.sort();
      }
    });
  }

  Future<void> _abrirModalExercicio({
    ExercicioFicha? existente,
    int? index,
  }) async {
    setState(() {
      _exercicioEditando = existente;
      _indiceExercicioEditando = index;
      _editorExercicioAberto = true;
    });
  }

  void _cancelarEdicaoExercicio() {
    setState(() {
      _editorExercicioAberto = false;
      _exercicioEditando = null;
      _indiceExercicioEditando = null;
    });
  }

  void _adicionarExercicio(ExercicioFicha exercicio) {
    setState(() {
      final index = _indiceExercicioEditando;
      if (index != null) {
        _exercicios[index] = exercicio;
      } else {
        _exercicios.add(exercicio);
      }
      _editorExercicioAberto = false;
      _exercicioEditando = null;
      _indiceExercicioEditando = null;
    });
  }

  void _salvarFicha() {
    final nome = _nomeCtrl.text.trim();
    if (nome.isEmpty) {
      showFToast(
        context: context,
        title: Text('Informe um nome para o treino.'),
      );
      return;
    }

    final duracao = int.tryParse(_duracaoCtrl.text.trim()) ?? 50;

    final ficha = FichaTreino(
      id:
          widget.fichaInicial?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      grupoPrincipal: _grupoPrincipal,
      diasSemana: List<int>.from(_diasSelecionados),
      duracaoEstimadaMin: duracao,
      intensidadeAlvo: _intensidadeAlvo,
      observacoes: _observacoesCtrl.text.trim(),
      exercicios: List<ExercicioFicha>.from(_exercicios),
    );

    Navigator.pop(context, ficha);
  }

  InputDecoration _decoracaoCampo(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _moveriaTextoSuave, fontSize: 13),
      filled: true,
      fillColor: _moveriaFundo,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _moveriaBorda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _moveriaLima),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_editorExercicioAberto) {
      return _EditarExercicioPage(
        key: const ValueKey('editor-exercicio'),
        existente: _exercicioEditando,
        grupoPadrao: _grupoPrincipal,
        onCancel: _cancelarEdicaoExercicio,
        onSave: _adicionarExercicio,
      );
    }

    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(
          widget.fichaInicial == null ? 'Montar treino' : 'Editar treino',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        prefixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.arrowLeft),
            semanticsLabel: 'Voltar',
            onPress: Navigator.of(context).maybePop,
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.check),
            semanticsTooltip: 'Salvar / finalizar',
            onPress: _salvarFicha,
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Dados gerais do treino
          const _SecaoLabel('INFORMAÇÕES DO TREINO'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _moveriaCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _moveriaBorda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FTextField(control: .managed(controller: _nomeCtrl)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FSelect<String>.rich(
                        format: (value) => value.toString(),
                        control: .lifted(
                          value: _grupoPrincipal,
                          onChange: (v) {
                            if (v != null) setState(() => _grupoPrincipal = v);
                          },
                        ),
                        children: _grupos
                            .map((g) => FSelectItem(value: g, title: Text(g)))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FTextField(
                        control: .managed(controller: _duracaoCtrl),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Dias da semana',
                  style: TextStyle(fontSize: 12, color: _moveriaTextoSuave),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < 7; i++)
                      FButton(
                        variant: _diasSelecionados.contains(i)
                            ? .primary
                            : .outline,
                        size: .sm,
                        onPress: () => _alternarDia(i),
                        child: Text(_rotulosDias[i]),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Intensidade alvo (RPE)',
                      style: TextStyle(fontSize: 12, color: _moveriaTextoSuave),
                    ),
                    Text(
                      '${_intensidadeAlvo.toStringAsFixed(1).replaceAll('.', ',')} / 10',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _moveriaLima,
                      ),
                    ),
                  ],
                ),
                MoveriaSlider(
                  value: _intensidadeAlvo,
                  min: 1,
                  max: 10,
                  divisions: 18,
                  onChanged: (v) => setState(() => _intensidadeAlvo = v),
                ),
                FTextField(
                  control: .managed(controller: _observacoesCtrl),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Cabeçalho da lista de exercícios
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SecaoLabel('EXERCÍCIOS (${_exercicios.length})'),
              FButton(
                variant: .primary,
                onPress: () => _abrirModalExercicio(),
                prefix: const Icon(FLucideIcons.plus, size: 18),
                child: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (_exercicios.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _moveriaCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _moveriaBorda),
              ),
              child: const Column(
                children: [
                  Icon(
                    FLucideIcons.dumbbell,
                    size: 36,
                    color: _moveriaTextoSuave,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Nenhum exercício adicionado ainda.',
                    style: TextStyle(color: _moveriaTextoSuave),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Toque em "Adicionar" para montar suas séries e cargas.',
                    style: TextStyle(fontSize: 12, color: _moveriaTextoSuave),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < _exercicios.length; i++)
              _CardExercicioMontagem(
                exercicio: _exercicios[i],
                onEditar: () =>
                    _abrirModalExercicio(existente: _exercicios[i], index: i),
                onRemoverExercicio: () {
                  setState(() => _exercicios.removeAt(i));
                },
                onAtualizar: () => setState(() {}),
              ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _EditarExercicioPage extends StatefulWidget {
  const _EditarExercicioPage({
    required this.grupoPadrao,
    required this.onCancel,
    required this.onSave,
    this.existente,
    super.key,
  });
  final String grupoPadrao;
  final ExercicioFicha? existente;
  final VoidCallback onCancel;
  final ValueChanged<ExercicioFicha> onSave;

  @override
  State<_EditarExercicioPage> createState() => _EditarExercicioPageState();
}

class _EditarExercicioPageState extends State<_EditarExercicioPage> {
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _observacoesCtrl;
  late final TextEditingController _descansoCtrl;
  late String _grupo;
  late String _equipamento;
  late TecnicaExercicio _tecnica;

  static const _grupos = [
    'Peito / Tríceps',
    'Costas / Bíceps',
    'Pernas',
    'Ombros / Core',
    'Full Body',
    'Superior',
    'Inferior',
    'Cardio / Funcional',
  ];
  static const _equipamentos = [
    'Barra',
    'Halteres',
    'Máquina',
    'Polia / Cabo',
    'Peso corporal',
    'Kettlebell',
    'Elástico',
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.existente;
    _nomeCtrl = TextEditingController(text: item?.nome ?? '');
    _observacoesCtrl = TextEditingController(text: item?.observacoes ?? '');
    _descansoCtrl = TextEditingController(
      text: (item?.descansoSegundos ?? 90).toString(),
    );
    _grupo = item?.grupoMuscular ?? widget.grupoPadrao;
    _equipamento = item?.equipamento ?? _equipamentos.first;
    _tecnica = item?.tecnica ?? TecnicaExercicio.normal;
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _observacoesCtrl.dispose();
    _descansoCtrl.dispose();
    super.dispose();
  }

  InputDecoration _decoracao(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: _moveriaTextoSuave),
    filled: true,
    fillColor: _moveriaFundo,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _moveriaBorda),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _moveriaLima),
    ),
  );

  SerieFicha _copiarSerie(SerieFicha s) =>
      SerieFicha(cargaKg: s.cargaKg, repeticoes: s.repeticoes, tipo: s.tipo);

  void _salvar() {
    final nome = _nomeCtrl.text.trim();
    if (nome.isEmpty) return;
    final item = widget.existente;
    final exercicio = ExercicioFicha(
      id: item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      nome: nome,
      grupoMuscular: _grupo,
      equipamento: _equipamento,
      descansoSegundos: int.tryParse(_descansoCtrl.text.trim()) ?? 90,
      tecnica: _tecnica,
      observacoes: _observacoesCtrl.text.trim(),
      series:
          item?.series.map(_copiarSerie).toList() ??
          [
            SerieFicha(cargaKg: 20, repeticoes: 12),
            SerieFicha(cargaKg: 20, repeticoes: 10),
            SerieFicha(cargaKg: 20, repeticoes: 10),
          ],
    );
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onSave(exercicio);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.existente;
    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(item == null ? 'Adicionar Exercício' : 'Editar Exercício'),
        prefixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.arrowLeft),
            semanticsLabel: 'Voltar',
            onPress: Navigator.of(context).maybePop,
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.check),
            semanticsTooltip: 'Salvar / finalizar',
            onPress: _salvar,
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FTextField(control: .managed(controller: _nomeCtrl), autofocus: true),
          const SizedBox(height: 12),
          FSelect<String>.rich(
            format: (value) => value.toString(),
            control: .lifted(
              value: _grupos.contains(_grupo) ? _grupo : _grupos.first,
              onChange: (v) {
                if (v != null) setState(() => _grupo = v);
              },
            ),
            children: _grupos
                .map((v) => FSelectItem(value: v, title: Text(v)))
                .toList(),
          ),
          const SizedBox(height: 12),
          FSelect<String>.rich(
            format: (value) => value.toString(),
            control: .lifted(
              value: _equipamentos.contains(_equipamento)
                  ? _equipamento
                  : _equipamentos.first,
              onChange: (v) {
                if (v != null) setState(() => _equipamento = v);
              },
            ),
            children: _equipamentos
                .map((v) => FSelectItem(value: v, title: Text(v)))
                .toList(),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: .managed(controller: _descansoCtrl),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          FSelect<TecnicaExercicio>.rich(
            format: (value) => switch (value) {
              TecnicaExercicio.normal => 'Normal',
              TecnicaExercicio.biset => 'Bi-set',
              TecnicaExercicio.dropSet => 'Drop-set',
              TecnicaExercicio.restPause => 'Rest-pause',
              TecnicaExercicio.piramide => 'Pirâmide',
            },
            control: .lifted(
              value: _tecnica,
              onChange: (v) {
                if (v != null) setState(() => _tecnica = v);
              },
            ),
            children: TecnicaExercicio.values
                .map(
                  (v) => FSelectItem(
                    value: v,
                    title: Text(switch (v) {
                      TecnicaExercicio.normal => 'Normal',
                      TecnicaExercicio.biset => 'Bi-set',
                      TecnicaExercicio.dropSet => 'Drop-set',
                      TecnicaExercicio.restPause => 'Rest-pause',
                      TecnicaExercicio.piramide => 'Pirâmide',
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: .managed(controller: _observacoesCtrl),
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          FButton(
            variant: .primary,
            onPress: _salvar,
            prefix: const Icon(FLucideIcons.check),
            child: const Text('Adicionar à ficha'),
          ),
        ],
      ),
    );
  }
}

class _SecaoLabel extends StatelessWidget {
  const _SecaoLabel(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1.0,
        fontWeight: FontWeight.w700,
        color: _moveriaTextoSuave,
      ),
    );
  }
}

class _CardExercicioMontagem extends StatelessWidget {
  const _CardExercicioMontagem({
    required this.exercicio,
    required this.onEditar,
    required this.onRemoverExercicio,
    required this.onAtualizar,
  });

  final ExercicioFicha exercicio;
  final VoidCallback onEditar;
  final VoidCallback onRemoverExercicio;
  final VoidCallback onAtualizar;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _moveriaBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercicio.nome,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${exercicio.grupoMuscular} · ${exercicio.equipamento} · '
                      '${exercicio.descansoSegundos}s · ${exercicio.rotuloTecnica}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _moveriaTextoSuave,
                      ),
                    ),
                  ],
                ),
              ),
              FButton.icon(
                variant: .outline,
                onPress: onEditar,
                child: const Icon(
                  FLucideIcons.pencil,
                  color: _moveriaTextoSuave,
                  size: 20,
                ),
              ),
              FButton.icon(
                variant: .outline,
                onPress: onRemoverExercicio,
                child: const Icon(
                  FLucideIcons.circleHelp,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
            ],
          ),
          if (exercicio.observacoes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              exercicio.observacoes,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: _moveriaTextoSuave,
              ),
            ),
          ],
          const SizedBox(height: 10),
          // Séries configuráveis
          for (var s = 0; s < exercicio.series.length; s++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _moveriaFundo,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _moveriaBorda),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${s + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _moveriaTextoSuave,
                        ),
                      ),
                    ),
                    Expanded(
                      child: FSelect<TipoSerie>.rich(
                        format: (value) => switch (value) {
                          TipoSerie.aquecimento => 'Aquec.',
                          TipoSerie.trabalho => 'Trabalho',
                          TipoSerie.falha => 'Falha',
                          TipoSerie.dropSet => 'Drop-set',
                        },
                        control: .lifted(
                          value: exercicio.series[s].tipo,
                          onChange: (v) {
                            if (v != null) {
                              exercicio.series[s].tipo = v;
                              onAtualizar();
                            }
                          },
                        ),
                        children: TipoSerie.values
                            .map(
                              (t) => FSelectItem(
                                value: t,
                                title: Text(switch (t) {
                                  TipoSerie.aquecimento => 'Aquec.',
                                  TipoSerie.trabalho => 'Trabalho',
                                  TipoSerie.falha => 'Falha',
                                  TipoSerie.dropSet => 'Drop-set',
                                }),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    SizedBox(
                      width: 58,
                      child: TextFormField(
                        initialValue: exercicio.series[s].cargaKg
                            .toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          suffixText: 'kg',
                          suffixStyle: TextStyle(
                            fontSize: 10,
                            color: _moveriaTextoSuave,
                          ),
                          border: InputBorder.none,
                        ),
                        onChanged: (v) {
                          final val = double.tryParse(
                            v.trim().replaceAll(',', '.'),
                          );
                          if (val != null) exercicio.series[s].cargaKg = val;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 54,
                      child: TextFormField(
                        initialValue: '${exercicio.series[s].repeticoes}',
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          suffixText: 'r',
                          suffixStyle: TextStyle(
                            fontSize: 10,
                            color: _moveriaTextoSuave,
                          ),
                          border: InputBorder.none,
                        ),
                        onChanged: (v) {
                          final val = int.tryParse(v.trim());
                          if (val != null) exercicio.series[s].repeticoes = val;
                        },
                      ),
                    ),
                    FButton.icon(
                      variant: .outline,
                      onPress: () {
                        exercicio.series.removeAt(s);
                        onAtualizar();
                      },
                      child: const Icon(
                        FLucideIcons.x,
                        size: 16,
                        color: _moveriaTextoSuave,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: FButton(
              variant: .ghost,
              onPress: () {
                final ultima = exercicio.series.isNotEmpty
                    ? exercicio.series.last
                    : SerieFicha(cargaKg: 20, repeticoes: 10);
                exercicio.series.add(
                  SerieFicha(
                    cargaKg: ultima.cargaKg,
                    repeticoes: ultima.repeticoes,
                    tipo: ultima.tipo,
                  ),
                );
                onAtualizar();
              },
              prefix: const Icon(FLucideIcons.plus, size: 18),
              child: const Text('Adicionar série'),
            ),
          ),
        ],
      ),
    );
  }
}
