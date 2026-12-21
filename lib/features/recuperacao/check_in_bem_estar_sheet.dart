import 'package:material_ui/material_ui.dart';
import 'recuperacao_modelos.dart';

const Color _moveriaFundo = Color(0xFF0E1117);
const Color _moveriaCard = Color(0xFF161B22);
const Color _moveriaBorda = Color(0xFF2A313C);
const Color _moveriaTextoSuave = Color(0xFF9AA4B2);
const Color _moveriaLima = Color(0xFFB4F000);

Future<RegistroBemEstar?> abrirCheckInBemEstar(BuildContext context) {
  return showModalBottomSheet<RegistroBemEstar>(
    context: context,
    backgroundColor: _moveriaCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _CheckInBemEstarSheet(),
  );
}

class _CheckInBemEstarSheet extends StatefulWidget {
  const _CheckInBemEstarSheet();

  @override
  State<_CheckInBemEstarSheet> createState() => _CheckInBemEstarSheetState();
}

class _CheckInBemEstarSheetState extends State<_CheckInBemEstarSheet> {
  double _horasDormidas = 7.0;
  int _qualidadeSono = 4;
  int _fadiga = 2;
  int _estresse = 2;
  int _disposicao = 4;
  int _recuperacaoMuscular = 4;
  int _dorMuscular = 2;

  final _fcCtrl = TextEditingController();
  final _hrvCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  @override
  void dispose() {
    _fcCtrl.dispose();
    _hrvCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  void _salvar() {
    final registro = RegistroBemEstar(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      data: DateTime.now(),
      qualidadeSono: _qualidadeSono,
      horasDormidas: _horasDormidas,
      nivelFadiga: _fadiga,
      nivelEstresse: _estresse,
      disposicaoFisica: _disposicao,
      recuperacaoMuscular: _recuperacaoMuscular,
      dorMuscular: _dorMuscular,
      fcRepousoBpm: int.tryParse(_fcCtrl.text.trim()),
      hrvMs: int.tryParse(_hrvCtrl.text.trim()),
      observacao: _obsCtrl.text.trim(),
    );
    Navigator.pop(context, registro);
  }

  Widget _sliderItem({
    required String titulo,
    required int valor,
    required ValueChanged<int> onChanged,
    Color corAtiva = _moveriaLima,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              '$valor / 5',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: corAtiva,
              ),
            ),
          ],
        ),
        Slider(
          value: valor.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          activeColor: corAtiva,
          inactiveColor: _moveriaBorda,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _moveriaBorda,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Check-in diário de bem-estar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Responda rápido para ajustar a intensidade ideal de hoje.',
              style: TextStyle(fontSize: 12, color: _moveriaTextoSuave),
            ),
            const SizedBox(height: 16),

            // Horas dormidas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Horas dormidas',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_horasDormidas.toStringAsFixed(1)} h',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.lightBlueAccent,
                  ),
                ),
              ],
            ),
            Slider(
              value: _horasDormidas,
              min: 2,
              max: 12,
              divisions: 20,
              activeColor: Colors.lightBlueAccent,
              inactiveColor: _moveriaBorda,
              onChanged: (v) => setState(() => _horasDormidas = v),
            ),

            _sliderItem(
              titulo: 'Qualidade do sono',
              valor: _qualidadeSono,
              onChanged: (v) => setState(() => _qualidadeSono = v),
              corAtiva: Colors.lightBlueAccent,
            ),
            _sliderItem(
              titulo: 'Disposição física',
              valor: _disposicao,
              onChanged: (v) => setState(() => _disposicao = v),
            ),
            _sliderItem(
              titulo: 'Percepção de recuperação muscular',
              valor: _recuperacaoMuscular,
              onChanged: (v) => setState(() => _recuperacaoMuscular = v),
            ),
            _sliderItem(
              titulo: 'Nível de fadiga',
              valor: _fadiga,
              onChanged: (v) => setState(() => _fadiga = v),
              corAtiva: Colors.orangeAccent,
            ),
            _sliderItem(
              titulo: 'Nível de estresse',
              valor: _estresse,
              onChanged: (v) => setState(() => _estresse = v),
              corAtiva: Colors.orangeAccent,
            ),
            _sliderItem(
              titulo: 'Dor muscular relatada',
              valor: _dorMuscular,
              onChanged: (v) => setState(() => _dorMuscular = v),
              corAtiva: Colors.redAccent,
            ),
            const SizedBox(height: 8),

            // FC de repouso e HRV (opcionais)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fcCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'FC repouso (bpm)',
                      labelStyle: const TextStyle(
                        color: _moveriaTextoSuave,
                        fontSize: 12,
                      ),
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
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _hrvCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'HRV (ms)',
                      labelStyle: const TextStyle(
                        color: _moveriaTextoSuave,
                        fontSize: 12,
                      ),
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
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _obsCtrl,
              maxLines: 2,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Observações (opcional)',
                labelStyle: const TextStyle(
                  color: _moveriaTextoSuave,
                  fontSize: 12,
                ),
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
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _salvar,
                style: FilledButton.styleFrom(
                  backgroundColor: _moveriaLima,
                  foregroundColor: _moveriaFundo,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
                child: const Text('Salvar check-in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
