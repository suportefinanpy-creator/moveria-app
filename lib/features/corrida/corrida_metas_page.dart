import 'package:material_ui/material_ui.dart';

import '../../theme/moveria_design.dart';

import 'package:forui/forui.dart';

const Color _corFundo = Color(0xFF0C1219);
const Color _corCard = Color(0xFF151E28);
const Color _corBorda = Color(0xFF2B3946);
const Color _corTextoSuave = Color(0xFFA0ADB9);
const Color _corLima = Color(0xFF70D8CB);

class MetaCorridaItem {
  MetaCorridaItem({
    required this.titulo,
    required this.unidade,
    this.alvo = 0,
    this.atual = 0,
  });

  final String titulo;
  final String unidade;
  double alvo;
  double atual;

  double get percentual => alvo <= 0 ? 0.0 : (atual / alvo).clamp(0.0, 1.0);
  bool get concluida => alvo > 0 && atual >= alvo;
}

class CorridaMetasPage extends StatefulWidget {
  const CorridaMetasPage({super.key});

  @override
  State<CorridaMetasPage> createState() => _CorridaMetasPageState();
}

class _CorridaMetasPageState extends State<CorridaMetasPage> {
  final List<MetaCorridaItem> _metas = [
    MetaCorridaItem(titulo: 'Distância diária', unidade: 'km'),
    MetaCorridaItem(titulo: 'Distância semanal', unidade: 'km'),
    MetaCorridaItem(titulo: 'Distância mensal', unidade: 'km'),
    MetaCorridaItem(titulo: 'Meta anual', unidade: 'km'),
    MetaCorridaItem(titulo: 'Número de corridas', unidade: 'corridas'),
    MetaCorridaItem(titulo: 'Frequência semanal', unidade: 'x/sem'),
    MetaCorridaItem(titulo: 'Ritmo alvo', unidade: 'min/km'),
    MetaCorridaItem(titulo: 'Velocidade alvo', unidade: 'km/h'),
    MetaCorridaItem(titulo: 'Tempo nos 5 km', unidade: 'min'),
    MetaCorridaItem(titulo: 'Tempo nos 10 km', unidade: 'min'),
    MetaCorridaItem(titulo: 'Meia maratona', unidade: 'min'),
    MetaCorridaItem(titulo: 'Maratona', unidade: 'min'),
    MetaCorridaItem(titulo: 'Consistência', unidade: 'semanas'),
    MetaCorridaItem(titulo: 'Participação em provas', unidade: 'provas'),
    MetaCorridaItem(titulo: 'Elevação acumulada', unidade: 'm'),
    MetaCorridaItem(titulo: 'Distância acumulada no ano', unidade: 'km'),
  ];

  Future<void> _editarMeta(MetaCorridaItem meta) async {
    final alvoCtrl = TextEditingController(
      text: meta.alvo == 0 ? '' : meta.alvo.toString(),
    );
    final atualCtrl = TextEditingController(
      text: meta.atual == 0 ? '' : meta.atual.toString(),
    );

    await showFDialog<void>(
      context: context,
      builder: (ctx, style, animation) => MoveriaDialog(
        title: Text(
          meta.titulo,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTextField(
              control: .managed(controller: alvoCtrl),
              label: Text('Meta (${meta.unidade})'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 10),
            FTextField(
              control: .managed(controller: atualCtrl),
              label: Text('Progresso atual (${meta.unidade})'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: .ghost,
            onPress: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FButton(
            variant: .primary,
            onPress: () {
              setState(() {
                meta.alvo =
                    double.tryParse(alvoCtrl.text.replaceAll(',', '.')) ?? 0;
                meta.atual =
                    double.tryParse(atualCtrl.text.replaceAll(',', '.')) ?? 0;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final concluidas = _metas.where((m) => m.concluida).toList();

    return FScaffold(
      childPad: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Medalhas e conquistas
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _corBorda),
            ),
            child: Row(
              children: [
                const Icon(
                  FLucideIcons.medal,
                  color: Colors.amberAccent,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Medalhas desbloqueadas: ${concluidas.length} / ${_metas.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lista de metas com percentual
          for (final m in _metas)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: m.concluida
                      ? _corLima.withValues(alpha: 0.6)
                      : _corBorda,
                ),
              ),
              child: FTappable(
                onPress: () => _editarMeta(m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          m.titulo,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${(m.percentual * 100).round()}%',
                          style: TextStyle(
                            color: m.concluida
                                ? _corLima
                                : Colors.lightBlueAccent,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.alvo <= 0
                          ? 'Toque para definir sua meta'
                          : '${m.atual} / ${m.alvo} ${m.unidade}',
                      style: const TextStyle(
                        color: _corTextoSuave,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: m.percentual,
                        minHeight: 6,
                        color: m.concluida ? _corLima : Colors.lightBlueAccent,
                        backgroundColor: const Color(0xFF262D38),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
