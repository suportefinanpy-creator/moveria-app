import 'package:material_ui/material_ui.dart';

import 'ficha_treino_modelos.dart';
import 'treinos_modelos.dart';

const Color _bgSheet = Color(0xFF161B22);
const Color _bgInterno = Color(0xFF0E1117);
const Color _borda = Color(0xFF2A313C);
const Color _textoSuave = Color(0xFF9AA4B2);
const Color _lima = Color(0xFFB4F000);

Future<void> mostrarDetalheTreino(
  BuildContext context, {
  required RegistroTreino treino,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: _bgSheet,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DetalheTreinoSheet(treino: treino),
  );
}

class _DetalheTreinoSheet extends StatelessWidget {
  const _DetalheTreinoSheet({required this.treino});

  final RegistroTreino treino;

  String _rotuloTecnica(TecnicaExercicio tecnica) => switch (tecnica) {
    TecnicaExercicio.normal => 'Normal',
    TecnicaExercicio.biset => 'Bi-set',
    TecnicaExercicio.dropSet => 'Drop-set',
    TecnicaExercicio.restPause => 'Rest-pause',
    TecnicaExercicio.piramide => 'Pirâmide',
  };

  String? _rotuloTipoSerie(TipoSerie? tipo) => switch (tipo) {
    TipoSerie.aquecimento => 'Aquecimento',
    TipoSerie.trabalho => 'Trabalho',
    TipoSerie.falha => 'Falha',
    TipoSerie.dropSet => 'Drop-set',
    null => null,
  };

  String _formatarData(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    final ano = d.year;
    return '$dia/$mes/$ano';
  }

  @override
  Widget build(BuildContext context) {
    final alturaMax = MediaQuery.of(context).size.height * 0.82;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: alturaMax),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _borda,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                treino.nome,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${treino.grupoMuscular} · ${_formatarData(treino.dataHora)}',
                style: const TextStyle(fontSize: 13, color: _textoSuave),
              ),
              const SizedBox(height: 16),

              // Resumo numérico
              Row(
                children: [
                  _MiniInfo(
                    titulo: 'Duração',
                    valor: '${treino.duracaoMinutos} min',
                    cor: Colors.purpleAccent,
                  ),
                  const SizedBox(width: 10),
                  _MiniInfo(
                    titulo: 'Intensidade',
                    valor: treino.intensidade > 0
                        ? '${treino.intensidade.toStringAsFixed(1).replaceAll('.', ',')} / 10'
                        : '--',
                    cor: Colors.orangeAccent,
                  ),
                  const SizedBox(width: 10),
                  _MiniInfo(
                    titulo: 'Volume',
                    valor: '${treino.volumeKg.round()} kg',
                    cor: _lima,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              const Text(
                'EXERCÍCIOS REALIZADOS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w700,
                  color: _textoSuave,
                ),
              ),
              const SizedBox(height: 10),

              if (treino.exercicios.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _bgInterno,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borda),
                  ),
                  child: const Text(
                    'Nenhum exercício detalhado registrado nesta sessão.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: _textoSuave),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: treino.exercicios.length,
                    itemBuilder: (_, idx) {
                      final ex = treino.exercicios[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _bgInterno,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borda),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    ex.nome,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${ex.volumeTotalKg.round()} kg',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _lima,
                                  ),
                                ),
                              ],
                            ),
                            if (ex.tecnica != TecnicaExercicio.normal) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Técnica: ${_rotuloTecnica(ex.tecnica)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: _textoSuave,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            const Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  child: Text(
                                    'Série',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _textoSuave,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Carga',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _textoSuave,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Reps',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _textoSuave,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 64,
                                  child: Text(
                                    'Volume',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _textoSuave,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            for (var i = 0; i < ex.series.length; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_rotuloTipoSerie(ex.series[i].tipo) !=
                                        null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 2,
                                        ),
                                        child: Text(
                                          _rotuloTipoSerie(ex.series[i].tipo)!,
                                          style: const TextStyle(
                                            fontSize: 9,
                                            color: _textoSuave,
                                          ),
                                        ),
                                      ),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 44,
                                          child: Text(
                                            '${i + 1}ª',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: _textoSuave,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            '${ex.series[i].cargaKg.toStringAsFixed(ex.series[i].cargaKg == ex.series[i].cargaKg.roundToDouble() ? 0 : 1)} kg',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            '${ex.series[i].repeticoes} reps',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 64,
                                          child: Text(
                                            '${ex.series[i].volumeKg.round()} kg',
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: _textoSuave,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo({
    required this.titulo,
    required this.valor,
    required this.cor,
  });

  final String titulo;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: _bgInterno,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borda),
        ),
        child: Column(
          children: [
            Text(
              titulo,
              style: const TextStyle(fontSize: 11, color: _textoSuave),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valor,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: cor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

