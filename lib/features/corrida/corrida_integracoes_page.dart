import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xml/xml.dart';

import '../../data/moveria_store.dart';
import 'corrida_registro_modelos.dart';
import 'health_sync_service.dart';

const Color _corFundo = Color(0xFF0E1117);
const Color _corCard = Color(0xFF161B22);
const Color _corBorda = Color(0xFF2A313C);
const Color _corTextoSuave = Color(0xFF9AA4B2);
const Color _corLima = Color(0xFFB4F000);

class PlataformaIntegracao {
  PlataformaIntegracao({
    required this.nome,
    required this.observacao,
    this.conectada = false,
  });

  final String nome;
  final String observacao;
  bool conectada;
}

class RegistroSync {
  const RegistroSync({
    required this.plataforma,
    required this.mensagem,
    required this.dataHora,
    required this.sucesso,
  });

  final String plataforma;
  final String mensagem;
  final DateTime dataHora;
  final bool sucesso;
}

class CorridaIntegracoesPage extends StatefulWidget {
  const CorridaIntegracoesPage({super.key, this.onDadosSincronizados});

  /// Callback opcional para enviar o resumo real lido do Health Connect ao Dashboard
  final ValueChanged<ResumoSaudeSync>? onDadosSincronizados;

  @override
  State<CorridaIntegracoesPage> createState() => _CorridaIntegracoesPageState();
}

class _CorridaIntegracoesPageState extends State<CorridaIntegracoesPage> {
  final HealthSyncService _healthService = HealthSyncService();

  bool _syncAutomatica = true;
  bool _ignorarDuplicatas = true;
  bool _sincronizando = false;
  int _diasBusca = 30;

  ResumoSaudeSync? _ultimoResumo;

  final List<PlataformaIntegracao> _plataformas = [
    PlataformaIntegracao(
      nome: 'Google Health Connect',
      observacao: 'Integração nativa gratuita no Android (leitura e gravação)',
    ),
    PlataformaIntegracao(
      nome: 'Apple Health',
      observacao: 'Integração nativa gratuita no iOS (leitura e gravação)',
    ),
  ];

  final Map<String, bool> _dadosSincronizados = {
    'Corridas': true,
    'Distâncias': true,
    'Ritmos': false,
    'Frequência cardíaca': true,
    'Cadência': false,
    'GPS': false,
    'Altimetria': false,
    'Calorias': true,
    'Sono': false,
    'Dados de recuperação': false,
    'Equipamentos utilizados': false,
  };

  final List<RegistroSync> _historico = [];

  Future<void> _alternarConexao(PlataformaIntegracao p) async {
    if (p.conectada) {
      try {
        await _healthService.revogarPermissoes();
        if (!mounted) return;
        setState(() {
          p.conectada = false;
          _ultimoResumo = null;
          _historico.insert(
            0,
            RegistroSync(
              plataforma: p.nome,
              mensagem: 'Plataforma desconectada.',
              dataHora: DateTime.now(),
              sucesso: true,
            ),
          );
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${p.nome} desconectado.')));
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _historico.insert(
            0,
            RegistroSync(
              plataforma: p.nome,
              mensagem: 'Erro ao desconectar: $e',
              dataHora: DateTime.now(),
              sucesso: false,
            ),
          );
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erro ao desconectar: $e')));
      }
      return;
    }

    await _sincronizarHealthConnect(plataformaOrigem: p);
  }

  Future<void> _sincronizarHealthConnect({
    PlataformaIntegracao? plataformaOrigem,
  }) async {
    if (_sincronizando) return;

    setState(() => _sincronizando = true);

    try {
      final resumo = await _healthService.sincronizarUltimosDias(
        dias: _diasBusca,
      );

      if (!mounted) return;

      if (resumo == null) {
        setState(() {
          _historico.insert(
            0,
            RegistroSync(
              plataforma: plataformaOrigem?.nome ?? 'Google Health Connect',
              mensagem: 'Falha ao autorizar leitura dos dados de saúde.',
              dataHora: DateTime.now(),
              sucesso: false,
            ),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível acessar o serviço de saúde. Verifique as permissões.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _ultimoResumo = resumo;
        if (plataformaOrigem != null) {
          plataformaOrigem.conectada = true;
        } else {
          for (final p in _plataformas) {
            p.conectada = true;
          }
        }
        _historico.insert(
          0,
          RegistroSync(
            plataforma: plataformaOrigem?.nome ?? 'Google Health Connect',
            mensagem:
                '${resumo.corridasEncontradas} corrida(s) · '
                '${resumo.distanciaTotalKm.toStringAsFixed(2)} km · '
                '${resumo.caloriasTotais.round()} kcal · '
                'FC média ${resumo.fcMediaBpm > 0 ? "${resumo.fcMediaBpm} bpm" : "--"}',
            dataHora: DateTime.now(),
            sucesso: true,
          ),
        );
      });

      widget.onDadosSincronizados?.call(resumo);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sincronizado! ${resumo.distanciaTotalKm.toStringAsFixed(2)} km '
            'em ${resumo.corridasEncontradas} corrida(s).',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _historico.insert(
          0,
          RegistroSync(
            plataforma: plataformaOrigem?.nome ?? 'Google Health Connect',
            mensagem: 'Erro na sincronização: $e',
            dataHora: DateTime.now(),
            sucesso: false,
          ),
        );
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao sincronizar: $e')));
    } finally {
      if (mounted) {
        setState(() => _sincronizando = false);
      }
    }
  }

  Future<void> _importarArquivo() async {
    try {
      final arquivo = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['gpx'],
      );
      if (arquivo == null || !mounted) return;
      final tamanhoArquivo = arquivo.lengthSync() ?? await arquivo.length();
      if (!mounted) return;
      if (tamanhoArquivo != null && tamanhoArquivo > 100 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('O arquivo excede o limite de 100 MB.')),
        );
        return;
      }

      final conteudo = utf8.decode(
        await arquivo.readAsBytes(),
        allowMalformed: true,
      );
      final documento = XmlDocument.parse(conteudo);
      final nos = documento.descendants
          .whereType<XmlElement>()
          .where((element) => element.name.local == 'trkpt')
          .toList();
      if (nos.length < 2) {
        throw const FormatException(
          'O GPX precisa conter pelo menos dois pontos de rota.',
        );
      }

      final importadoEm = DateTime.now();
      DateTime? primeiroTempo;
      DateTime? ultimoTempo;
      final pontos = <PontoRota>[];
      for (final no in nos) {
        final latitude = double.tryParse(no.getAttribute('lat') ?? '');
        final longitude = double.tryParse(no.getAttribute('lon') ?? '');
        if (latitude == null ||
            longitude == null ||
            latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180) {
          continue;
        }
        final elevacao =
            double.tryParse(
              no.childElements
                      .where((element) => element.name.local == 'ele')
                      .firstOrNull
                      ?.innerText ??
                  '',
            ) ??
            0;
        final tempoTexto = no.childElements
            .where((element) => element.name.local == 'time')
            .firstOrNull
            ?.innerText;
        final tempo =
            DateTime.tryParse(tempoTexto ?? '')?.toLocal() ?? importadoEm;
        primeiroTempo ??= DateTime.tryParse(tempoTexto ?? '')?.toLocal();
        if (tempoTexto != null) {
          ultimoTempo = DateTime.tryParse(tempoTexto)?.toLocal();
        }
        pontos.add(
          PontoRota(
            coordenada: LatLng(latitude, longitude),
            altitudeM: elevacao,
            velocidadeMs: 0,
            timestamp: tempo,
          ),
        );
      }
      if (pontos.length < 2) {
        throw const FormatException(
          'O GPX não contém coordenadas válidas suficientes.',
        );
      }

      final distancia = Distance();
      var distanciaMetros = 0.0;
      var elevacaoPositiva = 0.0;
      for (var i = 1; i < pontos.length; i++) {
        distanciaMetros += distancia.as(
          LengthUnit.Meter,
          pontos[i - 1].coordenada,
          pontos[i].coordenada,
        );
        final ganho = pontos[i].altitudeM - pontos[i - 1].altitudeM;
        if (ganho > 0) elevacaoPositiva += ganho;
      }
      final duracao =
          primeiroTempo != null &&
              ultimoTempo != null &&
              ultimoTempo.isAfter(primeiroTempo)
          ? ultimoTempo.difference(primeiroTempo)
          : Duration.zero;
      final sessao = SessaoCorrida(
        id: 'gpx-${DateTime.now().microsecondsSinceEpoch}',
        tipo: TipoCorrida.continua,
        dataHora: ultimoTempo ?? importadoEm,
        tempoTotal: duracao,
        distanciaTotalKm: distanciaMetros / 1000,
        elevacaoAcumuladaM: elevacaoPositiva,
        caloriasEstimadas: 0,
        pontos: pontos,
        parciaisKm: const [],
        parciaisMilha: const [],
        voltasManuais: const [],
        pontosInteresse: const [],
        ocultarInicioEFim: true,
      );
      await MoveriaStore.instance.salvarCorrida(sessao);
      if (!mounted) return;
      setState(() {
        _historico.insert(
          0,
          RegistroSync(
            plataforma: 'Arquivo GPX',
            mensagem:
                '${sessao.distanciaTotalKm.toStringAsFixed(2)} km importados.',
            dataHora: DateTime.now(),
            sucesso: true,
          ),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Corrida GPX importada: ${sessao.distanciaTotalKm.toStringAsFixed(2)} km.',
          ),
        ),
      );
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _historico.insert(
          0,
          RegistroSync(
            plataforma: 'Arquivo GPX',
            mensagem: 'Falha ao importar GPX: $erro',
            dataHora: DateTime.now(),
            sucesso: false,
          ),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível importar o GPX: $erro')),
      );
    }
  }

  String _formatarHora(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corFundo,
      appBar: AppBar(
        backgroundColor: _corFundo,
        title: const Text(
          'Integrações e Saúde',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: [
          if (_sincronizando)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _corLima,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Sincronizar agora',
              onPressed: () => _sincronizarHealthConnect(),
              icon: const Icon(Icons.sync_rounded, color: _corLima),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Ações rápidas
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _sincronizando
                      ? null
                      : () => _sincronizarHealthConnect(),
                  icon: const Icon(Icons.sync_rounded),
                  label: Text(
                    _sincronizando ? 'Sincronizando...' : 'Sincronizar Health',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _corLima,
                    foregroundColor: _corFundo,
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _importarArquivo,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text('Importar GPX'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _corBorda),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Seletor de período da sincronização
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Período de busca:',
                style: TextStyle(color: _corTextoSuave, fontSize: 12),
              ),
              Wrap(
                spacing: 6,
                children: [7, 30, 90].map((dias) {
                  final ativo = _diasBusca == dias;
                  return ChoiceChip(
                    label: Text(
                      '$dias dias',
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: ativo,
                    onSelected: (_) => setState(() => _diasBusca = dias),
                    selectedColor: _corLima,
                    backgroundColor: _corCard,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ativo ? _corFundo : Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Card com os dados reais lidos do Health Connect
          if (_ultimoResumo != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1C2318),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _corLima.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DADOS REAIS SINCRONIZADOS (ÚLTIMOS $_diasBusca DIAS)',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                      color: _corLima,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MiniMetricaSync(
                        'CORRIDAS',
                        '${_ultimoResumo!.corridasEncontradas}',
                      ),
                      _MiniMetricaSync(
                        'DISTÂNCIA',
                        '${_ultimoResumo!.distanciaTotalKm.toStringAsFixed(2)} km',
                      ),
                      _MiniMetricaSync(
                        'CALORIAS',
                        '${_ultimoResumo!.caloriasTotais.round()} kcal',
                      ),
                      _MiniMetricaSync(
                        'FC MÉDIA',
                        _ultimoResumo!.fcMediaBpm > 0
                            ? '${_ultimoResumo!.fcMediaBpm} bpm'
                            : '--',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text(
              'Sincronização automática',
              style: TextStyle(color: Colors.white),
            ),
            value: _syncAutomatica,
            onChanged: (v) => setState(() => _syncAutomatica = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: _corLima,
            title: const Text(
              'Identificar atividades duplicadas',
              style: TextStyle(color: Colors.white),
            ),
            value: _ignorarDuplicatas,
            onChanged: (v) => setState(() => _ignorarDuplicatas = v),
          ),
          const SizedBox(height: 14),

          const _Titulo('Plataformas conectáveis'),
          const SizedBox(height: 8),
          for (final p in _plataformas)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: _corCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: p.conectada
                      ? _corLima.withValues(alpha: 0.5)
                      : _corBorda,
                ),
              ),
              child: ListTile(
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.nome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _corLima.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'GRÁTIS',
                        style: TextStyle(
                          color: _corLima,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  p.observacao,
                  style: const TextStyle(color: _corTextoSuave, fontSize: 11),
                ),
                trailing: TextButton(
                  onPressed: () => _alternarConexao(p),
                  child: Text(
                    p.conectada ? 'Desconectar' : 'Conectar',
                    style: TextStyle(
                      color: p.conectada ? Colors.redAccent : _corLima,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),
          const _Titulo('Permissões de dados sincronizados'),
          const SizedBox(height: 6),
          ..._dadosSincronizados.keys.map(
            (chave) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: _corLima,
              checkColor: _corFundo,
              title: Text(
                chave,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              value: _dadosSincronizados[chave],
              onChanged: (v) =>
                  setState(() => _dadosSincronizados[chave] = v ?? false),
            ),
          ),

          if (_historico.isNotEmpty) ...[
            const SizedBox(height: 14),
            const _Titulo('Histórico de sincronizações'),
            const SizedBox(height: 6),
            for (final h in _historico.take(10))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '[${_formatarHora(h.dataHora)}] ${h.plataforma}: ${h.mensagem}',
                  style: TextStyle(
                    color: h.sucesso ? _corTextoSuave : Colors.redAccent,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniMetricaSync extends StatelessWidget {
  const _MiniMetricaSync(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: _corTextoSuave,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 1,
        fontWeight: FontWeight.w700,
        color: _corTextoSuave,
      ),
    );
  }
}
