import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../data/moveria_store.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  static const _lime = Color(0xFF70D8CB);
  static const _card = Color(0xFF151E28);
  static const _border = Color(0xFF2B3946);
  static const _muted = Color(0xFFA0ADB9);

  final _nome = TextEditingController();
  final _peso = TextEditingController();
  final _altura = TextEditingController();
  String _atividade = 'Corrida e musculação';
  String _objetivo = 'Melhorar condicionamento';
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _nome.dispose();
    _peso.dispose();
    _altura.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final perfil = await MoveriaStore.instance.carregarPerfil();
      if (!mounted) return;
      if (perfil != null) {
        _nome.text = perfil['nome'] as String? ?? '';
        _peso.text = perfil['pesoKg']?.toString() ?? '';
        _altura.text = perfil['alturaCm']?.toString() ?? '';
        _atividade = perfil['atividade'] as String? ?? _atividade;
        _objetivo = perfil['objetivo'] as String? ?? _objetivo;
      }
    } catch (error) {
      if (mounted) _mensagem('Não foi possível carregar o perfil: $error');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mensagem(String texto) {
    showFToast(context: context, title: Text(texto));
  }

  double? get _imc {
    final kg = double.tryParse(_peso.text.replaceAll(',', '.'));
    final cm = double.tryParse(_altura.text.replaceAll(',', '.'));
    if (kg == null || cm == null || kg <= 0 || cm <= 0) return null;
    final metros = cm / 100;
    return kg / (metros * metros);
  }

  Future<void> _salvar() async {
    final kg = double.tryParse(_peso.text.replaceAll(',', '.'));
    final cm = double.tryParse(_altura.text.replaceAll(',', '.'));
    if ((kg != null && (kg <= 0 || kg > 500)) ||
        (cm != null && (cm < 50 || cm > 260))) {
      _mensagem('Confira os valores de peso e altura.');
      return;
    }
    setState(() => _salvando = true);
    try {
      await MoveriaStore.instance.salvarPerfil({
        'nome': _nome.text.trim(),
        'pesoKg': kg,
        'alturaCm': cm,
        'atividade': _atividade,
        'objetivo': _objetivo,
      });
      if (mounted) _mensagem('Perfil salvo neste aparelho.');
    } catch (error) {
      if (mounted) _mensagem('Não foi possível salvar o perfil: $error');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  InputDecoration _decoracao(String label, {String? sufixo}) => InputDecoration(
    labelText: label,
    suffixText: sufixo,
    filled: true,
    fillColor: const Color(0xFF0C1219),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _border),
    ),
  );

  Widget _cartao({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _card,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(22),
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    final imc = _imc;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      children: [
        Text('Seu perfil', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Suas informações ficam salvas localmente neste aparelho.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 22),
        _cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 29,
                    backgroundColor: _lime.withValues(alpha: 0.16),
                    child: const Icon(
                      FLucideIcons.userRound,
                      color: _lime,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _nome.text.trim().isEmpty ? 'Atleta' : _nome.text.trim(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              FTextField(
                control: .managed(
                  controller: _nome,
                  onChange: (editingValue) =>
                      ((_) => setState(() {}))(editingValue.text),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FTextField(
                      control: .managed(
                        controller: _peso,
                        onChange: (editingValue) =>
                            ((_) => setState(() {}))(editingValue.text),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FTextField(
                      control: .managed(
                        controller: _altura,
                        onChange: (editingValue) =>
                            ((_) => setState(() {}))(editingValue.text),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FSelect<String>.rich(
                format: (value) => value.toString(),
                control: .lifted(
                  value: _atividade,
                  onChange: (value) =>
                      setState(() => _atividade = value ?? _atividade),
                ),
                children:
                    const [
                          'Corrida e musculação',
                          'Corrida',
                          'Musculação',
                          'Outro esporte',
                        ]
                        .map(
                          (value) =>
                              FSelectItem(value: value, title: Text(value)),
                        )
                        .toList(),
              ),
              const SizedBox(height: 14),
              FSelect<String>.rich(
                format: (value) => value.toString(),
                control: .lifted(
                  value: _objetivo,
                  onChange: (value) =>
                      setState(() => _objetivo = value ?? _objetivo),
                ),
                children:
                    const [
                          'Melhorar condicionamento',
                          'Ganhar força',
                          'Aumentar distância na corrida',
                          'Criar consistência',
                        ]
                        .map(
                          (value) =>
                              FSelectItem(value: value, title: Text(value)),
                        )
                        .toList(),
              ),
              if (imc != null) ...[
                const SizedBox(height: 18),
                Text(
                  'IMC informativo: ${imc.toStringAsFixed(1)}',
                  style: const TextStyle(color: _muted),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FButton(
                  variant: .primary,
                  onPress: _salvando ? null : _salvar,
                  prefix: _salvando
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(FLucideIcons.save),
                  child: Text(_salvando ? 'Salvando...' : 'Salvar perfil'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
