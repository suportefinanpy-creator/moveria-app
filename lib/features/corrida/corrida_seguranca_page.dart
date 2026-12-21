import 'package:material_ui/material_ui.dart';

const Color _corFundo = Color(0xFF0E1117);
const Color _corCard = Color(0xFF161B22);
const Color _corBorda = Color(0xFF2A313C);
const Color _corTextoSuave = Color(0xFF9AA4B2);
const Color _corLima = Color(0xFFB4F000);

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
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _corCard,
        title: const Text(
          'Botão de emergência (SOS)',
          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800),
        ),
        content: Text(
          _contatoCtrl.text.trim().isEmpty
              ? 'Cadastre um contato de emergência primeiro para enviar sua localização.'
              : 'Preparando alerta com sua localização atual para ${_contatoCtrl.text.trim()} (${_telefoneCtrl.text.trim()}).',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        backgroundColor: _corFundo,
        title: const Text(
          'Segurança e Controle',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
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
                  style: TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w700, color: _corTextoSuave),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _contatoCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nome do contato',
                    labelStyle: TextStyle(color: _corTextoSuave, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _telefoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Telefone / WhatsApp',
                    labelStyle: TextStyle(color: _corTextoSuave, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _acionarEmergencia,
                    icon: const Icon(Icons.sos_rounded),
                    label: const Text('4. Testar botão de emergência'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text('2. Compartilhar localização durante atividade', style: TextStyle(color: Colors.white, fontSize: 13)),
            value: _compartilharLocalizacao,
            onChanged: (v) => setState(() => _compartilharLocalizacao = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text('3. Compartilhamento em tempo real (Live Track)', style: TextStyle(color: Colors.white, fontSize: 13)),
            value: _compartilharAoVivo,
            onChanged: (v) => setState(() => _compartilharAoVivo = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text('5. Registrar interrupções de corrida', style: TextStyle(color: Colors.white, fontSize: 13)),
            value: _registrarInterrupcao,
            onChanged: (v) => setState(() => _registrarInterrupcao = v),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('6. Visibilidade das rotas', style: TextStyle(color: Colors.white, fontSize: 13)),
            trailing: DropdownButton<String>(
              value: _visibilidadeRota,
              dropdownColor: _corCard,
              underline: const SizedBox(),
              style: const TextStyle(color: _corLima, fontWeight: FontWeight.w700),
              items: ['Somente eu', 'Amigos', 'Público']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _visibilidadeRota = v);
              },
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text('Alertas de condições climáticas adversas', style: TextStyle(color: Colors.white, fontSize: 13)),
            value: _alertasClimaticos,
            onChanged: (v) => setState(() => _alertasClimaticos = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text('Aviso de bateria baixa durante atividade', style: TextStyle(color: Colors.white, fontSize: 13)),
            value: _avisoBateriaBaixa,
            onChanged: (v) => setState(() => _avisoBateriaBaixa = v),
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
