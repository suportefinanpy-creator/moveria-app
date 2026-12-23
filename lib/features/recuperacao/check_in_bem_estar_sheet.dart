import 'package:forui/forui.dart';

import '../../theme/moveria_design.dart';

import 'package:material_ui/material_ui.dart';

import 'recuperacao_modelos.dart';

const Color _moveriaFundo = Color(0xFF0C1219);
const Color _moveriaCard = Color(0xFF151E28);
const Color _moveriaBorda = Color(0xFF2B3946);
const Color _moveriaTextoSuave = Color(0xFFA0ADB9);
const Color _moveriaLima = Color(0xFF70D8CB);

Future<RegistroBemEstar?> abrirCheckInBemEstar(BuildContext context) {
  return showFSheet<RegistroBemEstar>(
    context: context,
    side: .btt,
    mainAxisMaxRatio: null,
    useSafeArea: true,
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
        MoveriaSlider(
          value: valor.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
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
            MoveriaSlider(
              value: _horasDormidas,
              min: 2,
              max: 12,
              divisions: 20,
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
                  child: FTextField(
                    control: .managed(controller: _fcCtrl),
                    label: Text('FC repouso (bpm)'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FTextField(
                    control: .managed(controller: _hrvCtrl),
                    label: Text('HRV (ms)'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FTextField(
              control: .managed(controller: _obsCtrl),
              label: Text('Observações (opcional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FButton(
                variant: .primary,
                onPress: _salvar,
                child: const Text('Salvar check-in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
