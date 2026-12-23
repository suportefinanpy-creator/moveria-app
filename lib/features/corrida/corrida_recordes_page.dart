import 'package:material_ui/material_ui.dart';

import '../../theme/moveria_design.dart';

import 'package:forui/forui.dart';

const Color _corFundo = Color(0xFF0C1219);
const Color _corCard = Color(0xFF151E28);
const Color _corBorda = Color(0xFF2B3946);
const Color _corTextoSuave = Color(0xFFA0ADB9);
const Color _corLima = Color(0xFF70D8CB);

enum OrigemRecorde {
  oficial('Oficial'),
  treino('Treino'),
  estimado('Estimado');

  const OrigemRecorde(this.rotulo);
  final String rotulo;
}

class RecordePessoal {
  const RecordePessoal({
    required this.categoria,
    required this.valor,
    required this.origem,
    required this.data,
  });

  final String categoria;
  final String valor;
  final OrigemRecorde origem;
  final DateTime data;
}

class CorridaRecordesPage extends StatefulWidget {
  const CorridaRecordesPage({super.key});

  @override
  State<CorridaRecordesPage> createState() => _CorridaRecordesPageState();
}

class _CorridaRecordesPageState extends State<CorridaRecordesPage> {
  static const List<String> _categorias = [
    '100 metros',
    '400 metros',
    '800 metros',
    '1 km',
    '1 milha',
    '3 km',
    '5 km',
    '10 km',
    '15 km',
    '20 km',
    'Meia maratona',
    'Maratona',
    'Maior distância percorrida',
    'Maior duração de corrida',
    'Maior elevação acumulada',
    'Melhor ritmo médio',
    'Maior volume mensal',
    'Maior volume anual',
    'Maior sequência de semanas treinando',
  ];

  final Map<String, RecordePessoal> _recordesAtuais = {};
  final List<RecordePessoal> _historicoQuebras = [];

  Future<void> _cadastrarManualmente(String categoria) async {
    final valorCtrl = TextEditingController();
    OrigemRecorde origem = OrigemRecorde.treino;

    await showFDialog<void>(
      context: context,
      builder: (ctx, style, animation) => StatefulBuilder(
        builder: (ctx, setModal) => MoveriaDialog(
          title: Text(
            'Registrar: $categoria',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTextField(
                control: .managed(controller: valorCtrl),
                label: const Text('Valor (ex.: 21:45)'),
              ),
              const SizedBox(height: 12),
              FSelect<OrigemRecorde>.rich(
                format: (value) => value.rotulo,
                control: .lifted(
                  value: origem,
                  onChange: (v) {
                    if (v != null) setModal(() => origem = v);
                  },
                ),
                label: Text('Origem do recorde'),
                children: OrigemRecorde.values
                    .map((o) => FSelectItem(value: o, title: Text(o.rotulo)))
                    .toList(),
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
                final texto = valorCtrl.text.trim();
                if (texto.isEmpty) return;
                final novo = RecordePessoal(
                  categoria: categoria,
                  valor: texto,
                  origem: origem,
                  data: DateTime.now(),
                );
                setState(() {
                  _recordesAtuais[categoria] = novo;
                  _historicoQuebras.insert(0, novo);
                });
                Navigator.pop(ctx);
              },
              child: const Text('Salvar recorde'),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final cat in _categorias)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: _corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _corBorda),
              ),
              child: MoveriaActionTile(
                title: Text(
                  cat,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  _recordesAtuais.containsKey(cat)
                      ? '${_recordesAtuais[cat]!.valor} · ${_recordesAtuais[cat]!.origem.rotulo} · ${_fmtData(_recordesAtuais[cat]!.data)}'
                      : 'Sem registro ainda — toque para cadastrar',
                  style: TextStyle(
                    color: _recordesAtuais.containsKey(cat)
                        ? _corLima
                        : _corTextoSuave,
                    fontSize: 12,
                  ),
                ),
                leading: const Icon(
                  FLucideIcons.trophy,
                  color: Colors.amberAccent,
                ),
                trailing: FButton.icon(
                  variant: .outline,
                  onPress: () => _cadastrarManualmente(cat),
                  child: const Icon(
                    FLucideIcons.pencil,
                    color: _corLima,
                    size: 18,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          const Text(
            '20. HISTÓRICO DE RECORDES QUEBRADOS',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: _corTextoSuave,
            ),
          ),
          const SizedBox(height: 8),
          if (_historicoQuebras.isEmpty)
            const Text(
              'Nenhum recorde quebrado registrado ainda.',
              style: TextStyle(color: _corTextoSuave, fontSize: 13),
            )
          else
            for (final h in _historicoQuebras)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _corCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _corBorda),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${h.categoria} (${h.origem.rotulo})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${h.valor} · ${_fmtData(h.data)}',
                      style: const TextStyle(
                        color: _corLima,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
