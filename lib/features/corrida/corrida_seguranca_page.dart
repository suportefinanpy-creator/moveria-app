import 'package:material_ui/material_ui.dart';

import '../../theme/moveria_design.dart';

import 'package:forui/forui.dart';

const Color _corCard = Color(0xFF151E28);
const Color _corBorda = Color(0xFF2B3946);
const Color _corTextoSuave = Color(0xFFA0ADB9);
const Color _corLima = Color(0xFF70D8CB);

class CorridaSegurancaPage extends StatefulWidget {
  const CorridaSegurancaPage({super.key});

  @override
  State<CorridaSegurancaPage> createState() => _CorridaSegurancaPageState();
}

class _CorridaSegurancaPageState extends State<CorridaSegurancaPage> {
  final _contatoCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();

  bool _compartilharLocalizacao = false;
  bool _compartilharAoVivo = false;
  bool _registrarInterrupcao = true;
  bool _alertasClimaticos = true;
  bool _avisoBateriaBaixa = true;
  String _visibilidadeRota = 'Somente eu';

  @override
  void dispose() {
    _contatoCtrl.dispose();
    _telefoneCtrl.dispose();
    super.dispose();
  }

  void _acionarEmergencia() {
    showFDialog<void>(
      context: context,
      builder: (ctx, style, animation) => MoveriaDialog(
        title: const Text(
          'Botão de emergência (SOS)',
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          _contatoCtrl.text.trim().isEmpty
              ? 'Cadastre um contato de emergência primeiro para enviar sua localização.'
              : 'Preparando alerta com sua localização atual para ${_contatoCtrl.text.trim()} (${_telefoneCtrl.text.trim()}).',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          FButton(
            variant: .ghost,
            onPress: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Contato de emergência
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
                  '1. CONTATO DE EMERGÊNCIA',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: _corTextoSuave,
                  ),
                ),
                const SizedBox(height: 10),
                FTextField(
                  control: .managed(controller: _contatoCtrl),
                  label: const Text('Nome do contato'),
                ),
                const SizedBox(height: 8),
                FTextField(
                  control: .managed(controller: _telefoneCtrl),
                  keyboardType: TextInputType.phone,
                  label: const Text('Telefone / WhatsApp'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FButton(
                    variant: .destructive,
                    onPress: _acionarEmergencia,
                    prefix: const Icon(FLucideIcons.siren),
                    child: const Text('4. Testar botão de emergência'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          FSwitch(
            label: const Text(
              '2. Compartilhar localização durante atividade',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            value: _compartilharLocalizacao,
            onChange: (v) => setState(() => _compartilharLocalizacao = v),
          ),
          FSwitch(
            label: const Text(
              '3. Compartilhamento em tempo real (Live Track)',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            value: _compartilharAoVivo,
            onChange: (v) => setState(() => _compartilharAoVivo = v),
          ),
          FSwitch(
            label: const Text(
              '5. Registrar interrupções de corrida',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            value: _registrarInterrupcao,
            onChange: (v) => setState(() => _registrarInterrupcao = v),
          ),
          MoveriaActionTile(
            title: const Text(
              '6. Visibilidade das rotas',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            trailing: FSelect<String>.rich(
              format: (value) => value.toString(),
              control: .lifted(
                value: _visibilidadeRota,
                onChange: (v) {
                  if (v != null) setState(() => _visibilidadeRota = v);
                },
              ),
              children: [
                'Somente eu',
                'Amigos',
                'Público',
              ].map((v) => FSelectItem(value: v, title: Text(v))).toList(),
            ),
          ),
          FSwitch(
            label: const Text(
              'Alertas de condições climáticas adversas',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            value: _alertasClimaticos,
            onChange: (v) => setState(() => _alertasClimaticos = v),
          ),
          FSwitch(
            label: const Text(
              'Aviso de bateria baixa durante atividade',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            value: _avisoBateriaBaixa,
            onChange: (v) => setState(() => _avisoBateriaBaixa = v),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _corBorda),
            ),
            child: const Text(
              'Política de retenção e exclusão: seus trajetos GPS ficam salvos apenas no seu aparelho até você decidir exportá-los ou excluí-los permanentemente.',
              style: TextStyle(color: _corTextoSuave, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
