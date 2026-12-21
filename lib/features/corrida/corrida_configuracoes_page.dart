import 'package:material_ui/material_ui.dart';

const Color _corFundo = Color(0xFF0E1117);
const Color _corCard = Color(0xFF161B22);
const Color _corBorda = Color(0xFF2A313C);
const Color _corTextoSuave = Color(0xFF9AA4B2);
const Color _corLima = Color(0xFFB4F000);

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
    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        backgroundColor: _corFundo,
        title: const Text(
          'Configurações de Corrida',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _secao('Unidades e formato', [
            _drop('1. Unidade de distância', _unidadeDist, ['km', 'milhas'], (v) => setState(() => _unidadeDist = v)),
            _drop('2. Unidade de ritmo', _unidadeRitmo, ['min/km', 'min/milha'], (v) => setState(() => _unidadeRitmo = v)),
            _drop('3. Unidade de velocidade', _unidadeVel, ['km/h', 'mph'], (v) => setState(() => _unidadeVel = v)),
            _drop('4. Unidade de peso', _unidadePeso, ['kg', 'lb'], (v) => setState(() => _unidadePeso = v)),
            _drop('5. Formato de horário', _formatoHora, ['24h', '12h (AM/PM)'], (v) => setState(() => _formatoHora = v)),
          ]),
          const SizedBox(height: 12),
          _secao('Treino, alertas e GPS', [
            _sw('8. Alertas sonoros', _alertasSonoros, (v) => setState(() => _alertasSonoros = v)),
            _sw('9. Alertas por voz', _alertasVoz, (v) => setState(() => _alertasVoz = v)),
            _sw('10. Parciais automáticas', _parciaisAuto, (v) => setState(() => _parciaisAuto = v)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('11. Distância das parciais', style: TextStyle(color: Colors.white, fontSize: 13)),
              trailing: Text('${_distParcial.toStringAsFixed(1)} $_unidadeDist', style: const TextStyle(color: _corLima, fontWeight: FontWeight.w800)),
              onTap: () => setState(() => _distParcial = _distParcial == 1.0 ? 0.5 : 1.0),
            ),
            _sw('12. Ocultar início/fim (privacidade)', _privacidadeInicioFim, (v) => setState(() => _privacidadeInicioFim = v)),
            _sw('13. GPS de alta precisão', _gpsAltaPrecisao, (v) => setState(() => _gpsAltaPrecisao = v)),
            _sw('15. Notificações do módulo', _notificacoes, (v) => setState(() => _notificacoes = v)),
          ]),
          const SizedBox(height: 12),
          _secao('Dados e privacidade', [
            _acao(Icons.favorite_rounded, '6. Zonas cardíacas & 7. Zonas de ritmo'),
            _acao(Icons.watch_rounded, '14. Integração com relógios'),
            _acao(Icons.flag_rounded, '16. Metas padrão & 17. Preferências do dashboard'),
            _acao(Icons.person_outline_rounded, '18. Gerenciamento de dados pessoais'),
            _acao(Icons.download_rounded, '19. Exportar meus dados (JSON/CSV)'),
            _acao(Icons.delete_forever_rounded, '20. Excluir registros (LGPD)', cor: Colors.redAccent),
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
            style: const TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w700, color: _corTextoSuave),
          ),
          const SizedBox(height: 8),
          ...filhos,
        ],
      ),
    );
  }

  Widget _drop(String titulo, String valor, List<String> opcoes, ValueChanged<String> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 13)),
        DropdownButton<String>(
          value: valor,
          dropdownColor: _corCard,
          underline: const SizedBox(),
          style: const TextStyle(color: _corLima, fontWeight: FontWeight.w700, fontSize: 13),
          items: opcoes.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }

  Widget _sw(String titulo, bool valor, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      activeThumbColor: _corLima,
      title: Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 13)),
      value: valor,
      onChanged: onChanged,
    );
  }

  Widget _acao(IconData icone, String titulo, {Color cor = Colors.white}) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icone, color: cor == Colors.white ? _corLima : cor, size: 18),
      title: Text(titulo, style: TextStyle(color: cor, fontSize: 13)),
      trailing: const Icon(Icons.chevron_right_rounded, color: _corTextoSuave),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$titulo aberto.')),
        );
      },
    );
  }
}
