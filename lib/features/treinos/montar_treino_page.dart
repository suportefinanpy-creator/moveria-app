import 'package:material_ui/material_ui.dart';

import 'ficha_treino_modelos.dart';

const Color _moveriaFundo = Color(0xFF0B1016);
const Color _moveriaCard = Color(0xFF151C25);
const Color _moveriaBorda = Color(0xFF293440);
const Color _moveriaTextoSuave = Color(0xFFA5B0BC);
const Color _moveriaLima = Color(0xFFC5E878);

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um nome para o treino.')),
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

    return Scaffold(
      backgroundColor: _moveriaFundo,
      appBar: AppBar(
        backgroundColor: _moveriaFundo,
        title: Text(
          widget.fichaInicial == null ? 'Montar treino' : 'Editar treino',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: _salvarFicha,
            child: const Text(
              'Salvar',
              style: TextStyle(
                color: _moveriaLima,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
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
                TextField(
                  controller: _nomeCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoracaoCampo(
                    'Nome da ficha (ex.: Treino A — Peito)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _grupoPrincipal,
                        dropdownColor: _moveriaCard,
                        style: const TextStyle(color: Colors.white),
                        decoration: _decoracaoCampo('Foco principal'),
                        items: _grupos
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _grupoPrincipal = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _duracaoCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: _decoracaoCampo('Minutos'),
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
                      ChoiceChip(
                        label: Text(_rotulosDias[i]),
                        selected: _diasSelecionados.contains(i),
                        onSelected: (_) => _alternarDia(i),
                        selectedColor: _moveriaLima,
                        backgroundColor: _moveriaFundo,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _diasSelecionados.contains(i)
                              ? _moveriaFundo
                              : Colors.white,
                        ),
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
                Slider(
                  value: _intensidadeAlvo,
                  min: 1,
                  max: 10,
                  divisions: 18,
                  activeColor: _moveriaLima,
                  inactiveColor: _moveriaBorda,
                  onChanged: (v) => setState(() => _intensidadeAlvo = v),
                ),
                TextField(
                  controller: _observacoesCtrl,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoracaoCampo('Observações gerais do treino'),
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
              FilledButton.icon(
                onPressed: () => _abrirModalExercicio(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Adicionar'),
                style: FilledButton.styleFrom(
                  backgroundColor: _moveriaLima,
                  foregroundColor: _moveriaFundo,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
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
                    Icons.fitness_center_rounded,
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
    return Scaffold(
      backgroundColor: _moveriaFundo,
      appBar: AppBar(
        backgroundColor: _moveriaFundo,
        automaticallyImplyLeading: false,
        title: Text(item == null ? 'Adicionar Exercício' : 'Editar Exercício'),
        leading: IconButton(
          onPressed: widget.onCancel,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          TextButton(
            onPressed: _salvar,
            child: const Text('Salvar', style: TextStyle(color: _moveriaLima)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nomeCtrl,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Nome do exercício'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _grupos.contains(_grupo) ? _grupo : _grupos.first,
            dropdownColor: _moveriaCard,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Grupo muscular'),
            items: _grupos
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _grupo = v);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _equipamentos.contains(_equipamento)
                ? _equipamento
                : _equipamentos.first,
            dropdownColor: _moveriaCard,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Equipamento'),
            items: _equipamentos
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _equipamento = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descansoCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Descanso (segundos)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TecnicaExercicio>(
            initialValue: _tecnica,
            dropdownColor: _moveriaCard,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Técnica'),
            items: TecnicaExercicio.values
                .map(
                  (v) => DropdownMenuItem(
                    value: v,
                    child: Text(switch (v) {
                      TecnicaExercicio.normal => 'Normal',
                      TecnicaExercicio.biset => 'Bi-set',
                      TecnicaExercicio.dropSet => 'Drop-set',
                      TecnicaExercicio.restPause => 'Rest-pause',
                      TecnicaExercicio.piramide => 'Pirâmide',
                    }),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _tecnica = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _observacoesCtrl,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: _decoracao('Observações'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _salvar,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Adicionar à ficha'),
            style: FilledButton.styleFrom(
              backgroundColor: _moveriaLima,
              foregroundColor: _moveriaFundo,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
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
              IconButton(
                onPressed: onEditar,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: _moveriaTextoSuave,
                  size: 20,
                ),
              ),
              IconButton(
                onPressed: onRemoverExercicio,
                icon: const Icon(
                  Icons.delete_outline_rounded,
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
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TipoSerie>(
                          value: exercicio.series[s].tipo,
                          dropdownColor: _moveriaCard,
                          isDense: true,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _moveriaLima,
                            fontWeight: FontWeight.w700,
                          ),
                          items: TipoSerie.values
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(switch (t) {
                                    TipoSerie.aquecimento => 'Aquec.',
                                    TipoSerie.trabalho => 'Trabalho',
                                    TipoSerie.falha => 'Falha',
                                    TipoSerie.dropSet => 'Drop-set',
                                  }),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              exercicio.series[s].tipo = v;
                              onAtualizar();
                            }
                          },
                        ),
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
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28),
                      onPressed: () {
                        exercicio.series.removeAt(s);
                        onAtualizar();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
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
            child: TextButton.icon(
              onPressed: () {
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
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Adicionar série'),
              style: TextButton.styleFrom(foregroundColor: _moveriaLima),
            ),
          ),
        ],
      ),
    );
  }
}

