import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const Color _corFundo = Color(0xFF0E1117);
const Color _corCard = Color(0xFF161B22);
const Color _corBorda = Color(0xFF2A313C);
const Color _corTextoSuave = Color(0xFF9AA4B2);
const Color _corLima = Color(0xFFB4F000);

enum _CategoriaCalc { basicas, provas, fisiologia }

class CorridaCalculadorasPage extends StatefulWidget {
  const CorridaCalculadorasPage({super.key});

  @override
  State<CorridaCalculadorasPage> createState() =>
      _CorridaCalculadorasPageState();
}

class _CorridaCalculadorasPageState extends State<CorridaCalculadorasPage> {
  _CategoriaCalc _categoria = _CategoriaCalc.basicas;

  // Entradas gerais
  final _distCtrl = TextEditingController(text: '10');
  final _tempoMinCtrl = TextEditingController(text: '50');
  final _paceMinCtrl = TextEditingController(text: '5.0');
  final _velKmhCtrl = TextEditingController(text: '12');
  final _fcMaxCtrl = TextEditingController(text: '190');
  final _elevacaoCtrl = TextEditingController(text: '150');
  final _diasSemanaCtrl = TextEditingController(text: '4');
  final _kmTreinoCtrl = TextEditingController(text: '8');

  @override
  void dispose() {
    _distCtrl.dispose();
    _tempoMinCtrl.dispose();
    _paceMinCtrl.dispose();
    _velKmhCtrl.dispose();
    _fcMaxCtrl.dispose();
    _elevacaoCtrl.dispose();
    _diasSemanaCtrl.dispose();
    _kmTreinoCtrl.dispose();
    super.dispose();
  }

  double _num(TextEditingController c, double padrao) {
    return double.tryParse(c.text.replaceAll(',', '.')) ?? padrao;
  }

  String _fmtTempoMin(double minutos) {
    if (minutos <= 0 || minutos.isNaN || minutos.isInfinite) return '--:--';
    final segTotal = (minutos * 60).round();
    final h = segTotal ~/ 3600;
    final m = (segTotal % 3600) ~/ 60;
    final s = segTotal % 60;
    final mStr = m.toString().padLeft(2, '0');
    final sStr = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mStr:$sStr' : '$mStr:$sStr';
  }

  String _fmtPace(double minPorKm) {
    if (minPorKm <= 0 || minPorKm.isNaN || minPorKm.isInfinite) {
      return '--:-- /km';
    }
    final seg = (minPorKm * 60).round();
    final m = seg ~/ 60;
    final s = (seg % 60).toString().padLeft(2, '0');
    return '$m:$s /km';
  }

  /// Fórmula de Riegel: T2 = T1 * (D2 / D1)^1.06
  double _preverRiegel(double distBaseKm, double tempoBaseMin, double alvoKm) {
    if (distBaseKm <= 0 || tempoBaseMin <= 0) return 0;
    return tempoBaseMin * math.pow(alvoKm / distBaseKm, 1.06);
  }

  /// Estimativa simplificada de VO2max / VDOT (Jack Daniels)
  double _estimarVdot(double distKm, double tempoMin) {
    if (distKm <= 0 || tempoMin <= 0) return 0;
    final v = (distKm * 1000) / tempoMin; // metros por minuto
    final pctMax =
        0.8 +
        0.1894393 * math.exp(-0.012778 * tempoMin) +
        0.2989558 * math.exp(-0.1932605 * tempoMin);
    final vo2 = -4.60 + 0.182258 * v + 0.000104 * v * v;
    return (vo2 / pctMax).clamp(20, 85);
  }

  @override
  Widget build(BuildContext context) {
    final dist = _num(_distCtrl, 10);
    final tempoMin = _num(_tempoMinCtrl, 50);
    final paceMin = _num(_paceMinCtrl, 5.0);
    final velKmh = _num(_velKmhCtrl, 12);
    final fcMax = _num(_fcMaxCtrl, 190);
    final elevM = _num(_elevacaoCtrl, 150);
    final diasSem = _num(_diasSemanaCtrl, 4);
    final kmTreino = _num(_kmTreinoCtrl, 8);

    // 1 a 9 e 21, 22
    final paceCalc = dist > 0 ? tempoMin / dist : 0.0;
    final velCalc = tempoMin > 0 ? dist / (tempoMin / 60.0) : 0.0;
    final kmhDePace = paceMin > 0 ? 60.0 / paceMin : 0.0;
    final paceMilha = paceMin * 1.60934;
    final mphDeMilha = paceMilha > 0 ? 60.0 / paceMilha : 0.0;
    final distPorTempo = paceMin > 0 ? tempoMin / paceMin : 0.0;
    final tempoPorDist = dist * paceMin;
    final distNoRitmo = velKmh > 0 ? (velKmh * (tempoMin / 60.0)) : 0.0;

    // 10 a 14 (Riegel)
    final prev5k = _preverRiegel(dist, tempoMin, 5);
    final prev10k = _preverRiegel(dist, tempoMin, 10);
    final prev21k = _preverRiegel(dist, tempoMin, 21.0975);
    final prev42k = _preverRiegel(dist, tempoMin, 42.195);

    // 17 a 20 e 23 a 25
    final vdot = _estimarVdot(dist, tempoMin);
    final volumeSemanal = diasSem * kmTreino;
    final ganhoPorKm = dist > 0 ? elevM / dist : 0.0;
    final pace1Metade =
        paceCalc * 1.02; // Pace negativo: 2% mais lento no início
    final pace2Metade = paceCalc * 0.98; // e 2% mais rápido no fim
    final recuperacaoIntervaloMin = (paceCalc * 0.5).clamp(0.5, 5.0);

    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        backgroundColor: _corFundo,
        title: const Text(
          'Calculadoras de Corrida',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Abas de categoria
          Wrap(
            spacing: 8,
            children: [
              _chipCat('Básicas & Conversões', _CategoriaCalc.basicas),
              _chipCat('Provas & Previsões', _CategoriaCalc.provas),
              _chipCat('Fisiologia & Treino', _CategoriaCalc.fisiologia),
            ],
          ),
          const SizedBox(height: 14),

          // Painel de entradas
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _corBorda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PARÂMETROS BASE',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: _corTextoSuave,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _campo('Distância (km)', _distCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _campo('Tempo (min)', _tempoMinCtrl)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _campo('Pace (min/km)', _paceMinCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _campo('Velocidade (km/h)', _velKmhCtrl)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _campo('FC Máxima (bpm)', _fcMaxCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _campo('Elevação + (m)', _elevacaoCtrl)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _campo('Dias / semana', _diasSemanaCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _campo('Km / treino', _kmTreinoCtrl)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_categoria == _CategoriaCalc.basicas) ...[
            _cardRes('1. Ritmo (Pace)', _fmtPace(paceCalc)),
            _cardRes(
              '2. Velocidade média',
              '${velCalc.toStringAsFixed(2)} km/h',
            ),
            _cardRes(
              '3. Conversor min/km → km/h',
              '${kmhDePace.toStringAsFixed(2)} km/h',
            ),
            _cardRes(
              '4. Conversor min/milha → mph',
              '${_fmtPace(paceMilha).replaceAll('/km', '/mi')} · ${mphDeMilha.toStringAsFixed(2)} mph',
            ),
            _cardRes(
              '6. Distância por tempo (no pace base)',
              '${distPorTempo.toStringAsFixed(2)} km',
            ),
            _cardRes(
              '7. Tempo por distância (no pace base)',
              _fmtTempoMin(tempoPorDist),
            ),
            _cardRes(
              '8. Parciais por km (5 primeiros km)',
              List.generate(
                5,
                (i) => 'Km ${i + 1}: ${_fmtTempoMin(paceCalc * (i + 1))}',
              ).join('  |  '),
            ),
            _cardRes('9. Ritmo médio', _fmtPace(paceCalc)),
            _cardRes(
              '22. Distância em determinada velocidade',
              '${distNoRitmo.toStringAsFixed(2)} km',
            ),
          ] else if (_categoria == _CategoriaCalc.provas) ...[
            _cardRes(
              '5. Tempo estimado de prova (base)',
              _fmtTempoMin(tempoMin),
            ),
            _cardRes(
              '10. Ritmo necessário p/ bater recorde (-1 min)',
              _fmtPace((tempoMin - 1).clamp(1, 999) / (dist > 0 ? dist : 1)),
            ),
            _cardRes(
              '11. Previsão para 5 km (Riegel)',
              '${_fmtTempoMin(prev5k)} (${_fmtPace(prev5k / 5)})',
            ),
            _cardRes(
              '12. Previsão para 10 km (Riegel)',
              '${_fmtTempoMin(prev10k)} (${_fmtPace(prev10k / 10)})',
            ),
            _cardRes(
              '13. Previsão para Meia Maratona (21,1 km)',
              '${_fmtTempoMin(prev21k)} (${_fmtPace(prev21k / 21.0975)})',
            ),
            _cardRes(
              '14. Previsão para Maratona (42,2 km)',
              '${_fmtTempoMin(prev42k)} (${_fmtPace(prev42k / 42.195)})',
            ),
            _cardRes(
              '23. Estratégia de prova (saída controlada)',
              '1ª metade: ${_fmtPace(pace1Metade)} · Final: ${_fmtPace(pace2Metade)}',
            ),
            _cardRes(
              '24. Pace negativo (-2% na 2ª metade)',
              '1ª metade: ${_fmtTempoMin(tempoMin * 0.51)} · 2ª metade: ${_fmtTempoMin(tempoMin * 0.49)}',
            ),
          ] else ...[
            _cardRes(
              '15. Zonas de Frequência Cardíaca (FC Máx: ${fcMax.round()})',
              'Z1: ${(fcMax * 0.50).round()}-${(fcMax * 0.60).round()} bpm\n'
                  'Z2: ${(fcMax * 0.60).round()}-${(fcMax * 0.70).round()} bpm\n'
                  'Z3: ${(fcMax * 0.70).round()}-${(fcMax * 0.80).round()} bpm\n'
                  'Z4: ${(fcMax * 0.80).round()}-${(fcMax * 0.90).round()} bpm\n'
                  'Z5: ${(fcMax * 0.90).round()}-${fcMax.round()} bpm',
            ),
            _cardRes(
              '16. Zonas de Ritmo (base: ${_fmtPace(paceCalc)})',
              'Leve/Z2: ${_fmtPace(paceCalc * 1.18)}\n'
                  'Ritmo/Z3: ${_fmtPace(paceCalc * 1.06)}\n'
                  'Limiar/Z4: ${_fmtPace(paceCalc * 0.98)}\n'
                  'Tiros/Z5: ${_fmtPace(paceCalc * 0.90)}',
            ),
            _cardRes('17. VDOT estimado', vdot.toStringAsFixed(1)),
            _cardRes(
              '18. VO₂ máximo estimado',
              '${vdot.toStringAsFixed(1)} ml/kg/min',
            ),
            _cardRes(
              '19. Ganho de elevação médio',
              '${ganhoPorKm.toStringAsFixed(1)} m/km',
            ),
            _cardRes(
              '20. Volume semanal planejado',
              '${volumeSemanal.toStringAsFixed(1)} km / semana',
            ),
            _cardRes(
              '25. Recuperação estimada entre intervalos',
              _fmtTempoMin(recuperacaoIntervaloMin),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chipCat(String label, _CategoriaCalc cat) {
    final ativo = _categoria == cat;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: ativo,
      onSelected: (_) => setState(() => _categoria = cat),
      selectedColor: _corLima,
      backgroundColor: _corCard,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: ativo ? _corFundo : Colors.white,
      ),
    );
  }

  Widget _campo(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _corTextoSuave, fontSize: 12),
        filled: true,
        fillColor: _corFundo,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _corBorda),
        ),
      ),
    );
  }

  Widget _cardRes(String titulo, String valor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _corTextoSuave,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _corLima,
            ),
          ),
        ],
      ),
    );
  }
}
