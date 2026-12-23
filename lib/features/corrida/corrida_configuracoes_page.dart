import 'package:material_ui/material_ui.dart';

import '../../theme/moveria_design.dart';

import 'package:forui/forui.dart';

const Color _corCard = Color(0xFF151E28);
const Color _corBorda = Color(0xFF2B3946);
const Color _corTextoSuave = Color(0xFFA0ADB9);
const Color _corLima = Color(0xFF70D8CB);

class CorridaConfiguracoesPage extends StatefulWidget {
  const CorridaConfiguracoesPage({super.key});

  @override
  State<CorridaConfiguracoesPage> createState() =>
      _CorridaConfiguracoesPageState();
}

class _CorridaConfiguracoesPageState extends State<CorridaConfiguracoesPage> {
  String _unidadeDist = 'km';
  String _unidadeRitmo = 'min/km';
  String _unidadeVel = 'km/h';
  String _unidadePeso = 'kg';
  String _formatoHora = '24h';
  double _distParcial = 1.0;

  bool _alertasSonoros = true;
  bool _alertasVoz = false;
  bool _parciaisAuto = true;
  bool _privacidadeInicioFim = true;
  bool _gpsAltaPrecisao = true;
  bool _notificacoes = true;

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _secao('Unidades e formato', [
            _drop('1. Unidade de distância', _unidadeDist, [
              'km',
              'milhas',
            ], (v) => setState(() => _unidadeDist = v)),
            _drop('2. Unidade de ritmo', _unidadeRitmo, [
              'min/km',
              'min/milha',
            ], (v) => setState(() => _unidadeRitmo = v)),
            _drop('3. Unidade de velocidade', _unidadeVel, [
              'km/h',
              'mph',
            ], (v) => setState(() => _unidadeVel = v)),
            _drop('4. Unidade de peso', _unidadePeso, [
              'kg',
              'lb',
            ], (v) => setState(() => _unidadePeso = v)),
            _drop('5. Formato de horário', _formatoHora, [
              '24h',
              '12h (AM/PM)',
            ], (v) => setState(() => _formatoHora = v)),
          ]),
          const SizedBox(height: 12),
          _secao('Treino, alertas e GPS', [
            _sw(
              '8. Alertas sonoros',
              _alertasSonoros,
              (v) => setState(() => _alertasSonoros = v),
            ),
            _sw(
              '9. Alertas por voz',
              _alertasVoz,
              (v) => setState(() => _alertasVoz = v),
            ),
            _sw(
              '10. Parciais automáticas',
              _parciaisAuto,
              (v) => setState(() => _parciaisAuto = v),
            ),
            MoveriaActionTile(
              title: const Text(
                '11. Distância das parciais',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              trailing: Text(
                '${_distParcial.toStringAsFixed(1)} $_unidadeDist',
                style: const TextStyle(
                  color: _corLima,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onPress: () => setState(
                () => _distParcial = _distParcial == 1.0 ? 0.5 : 1.0,
              ),
            ),
            _sw(
              '12. Ocultar início/fim (privacidade)',
              _privacidadeInicioFim,
              (v) => setState(() => _privacidadeInicioFim = v),
            ),
            _sw(
              '13. GPS de alta precisão',
              _gpsAltaPrecisao,
              (v) => setState(() => _gpsAltaPrecisao = v),
            ),
            _sw(
              '15. Notificações do módulo',
              _notificacoes,
              (v) => setState(() => _notificacoes = v),
            ),
          ]),
          const SizedBox(height: 12),
          _secao('Dados e privacidade', [
            _acao(FLucideIcons.heart, '6. Zonas cardíacas & 7. Zonas de ritmo'),
            _acao(FLucideIcons.watch, '14. Integração com relógios'),
            _acao(
              FLucideIcons.flag,
              '16. Metas padrão & 17. Preferências do dashboard',
            ),
            _acao(
              FLucideIcons.circleHelp,
              '18. Gerenciamento de dados pessoais',
            ),
            _acao(FLucideIcons.download, '19. Exportar meus dados (JSON/CSV)'),
            _acao(
              FLucideIcons.trash2,
              '20. Excluir registros (LGPD)',
              cor: Colors.redAccent,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _secao(String titulo, List<Widget> filhos) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: _corTextoSuave,
            ),
          ),
          const SizedBox(height: 8),
          ...filhos,
        ],
      ),
    );
  }

  Widget _drop(
    String titulo,
    String valor,
    List<String> opcoes,
    ValueChanged<String> onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 13)),
        Expanded(
          child: FSelect<String>.rich(
            format: (opcao) => opcao,
            control: .lifted(
              value: valor,
              onChange: (opcao) {
                if (opcao != null) onChanged(opcao);
              },
            ),
            children: [
              for (final opcao in opcoes)
                FSelectItem(title: Text(opcao), value: opcao),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sw(String titulo, bool valor, ValueChanged<bool> onChanged) {
    return FCard(
      child: FSwitch(label: Text(titulo), value: valor, onChange: onChanged),
    );
  }

  Widget _acao(IconData icone, String titulo, {Color cor = Colors.white}) {
    return FCard(
      child: FButton(
        variant: .ghost,
        onPress: () {
          showFToast(context: context, title: Text('$titulo aberto.'));
        },
        child: Row(
          children: [
            Icon(icone, color: cor == Colors.white ? _corLima : cor, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(titulo, style: TextStyle(color: cor, fontSize: 13)),
            ),
            const Icon(
              FLucideIcons.chevronRight,
              color: _corTextoSuave,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
