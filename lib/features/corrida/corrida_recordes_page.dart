import 'package:material_ui/material_ui.dart';

const Color _corFundo = Color(0xFF0B1016);
const Color _corCard = Color(0xFF151C25);
const Color _corBorda = Color(0xFF293440);
const Color _corTextoSuave = Color(0xFFA5B0BC);
const Color _corLima = Color(0xFFC5E878);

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

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: _corCard,
          title: Text(
            'Registrar: $categoria',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: valorCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Valor (ex.: 21:45, 18,5 km, 4:32 /km)',
                  labelStyle: TextStyle(color: _corTextoSuave, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<OrigemRecorde>(
                initialValue: origem,
                dropdownColor: _corCard,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Origem do recorde',
                  labelStyle: TextStyle(color: _corTextoSuave, fontSize: 12),
                ),
                items: OrigemRecorde.values
                    .map(
                      (o) => DropdownMenuItem(value: o, child: Text(o.rotulo)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => origem = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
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
              style: FilledButton.styleFrom(
                backgroundColor: _corLima,
                foregroundColor: _corFundo,
              ),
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
    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        backgroundColor: _corFundo,
        title: const Text(
          'Recordes e Conquistas',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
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
              child: ListTile(
                leading: const Icon(Icons.emoji_events_rounded, color: Colors.amberAccent),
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
                    color: _recordesAtuais.containsKey(cat) ? _corLima : _corTextoSuave,
                    fontSize: 12,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_rounded, color: _corLima, size: 18),
                  onPressed: () => _cadastrarManualmente(cat),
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
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${h.valor} · ${_fmtData(h.data)}',
                      style: const TextStyle(color: _corLima, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
