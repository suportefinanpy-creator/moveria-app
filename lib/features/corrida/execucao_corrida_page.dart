import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moveria/features/corrida/health_sync_service.dart';
import 'package:moveria/widget/moveria_logo.dart';

import '../../data/moveria_store.dart';
import '../../widget/moveria_logo.dart';
import 'corrida_mapa_resumo_page.dart';
import 'corrida_registro_modelos.dart';
import 'moveria_mapa_config.dart';

const Color _moveriaFundo = Color(0xFF0E1117);
const Color _moveriaCard = Color(0xFF161B22);
const Color _moveriaBorda = Color(0xFF2A313C);
const Color _moveriaTextoSuave = Color(0xFF9AA4B2);
const Color _moveriaLima = Color(0xFFB4F000);

class ExecucaoCorridaPage extends StatefulWidget {
  const ExecucaoCorridaPage({
    super.key,
    this.tipoInicial = TipoCorrida.leve,
    this.distanciaPlanejadaKm,
    this.ritmoAlvoSegPorKm,
  });

  final TipoCorrida tipoInicial;
  final double? distanciaPlanejadaKm;
  final int? ritmoAlvoSegPorKm;

  @override
  State<ExecucaoCorridaPage> createState() => _ExecucaoCorridaPageState();
}

class _ExecucaoCorridaPageState extends State<ExecucaoCorridaPage> {
  final Stopwatch _stopwatch = Stopwatch();
  final MapController _mapController = MapController();
  Timer? _timer;
  StreamSubscription<Position>? _gpsSub;

  late TipoCorrida _tipoSelecionado;
  EstiloMapaMoveria _estiloMapa = EstiloMapaMoveria.escuro;
  bool _autoPauseAtivo = true;
  bool _pausadoAutomaticamente = false;
  bool _ocultarInicioEFim = false;

  final List<PontoRota> _pontos = [];
  final List<ParcialCorrida> _parciaisKm = [];
  final List<ParcialCorrida> _parciaisMilha = [];
  final List<ParcialCorrida> _voltasManuais = [];
  final List<PontoInteresse> _pontosInteresse = [];

  LatLng? _posicaoAtual;
  String _statusGps = 'Obtendo sinal de GPS...';
  bool _gpsAtivo = false;

  double _distanciaTotalKm = 0.0;
  double _elevacaoAcumuladaM = 0.0;
  double _altitudeAtualM = 0.0;
  double _velocidadeAtualMs = 0.0;

  // Controle de parciais automáticas
  int _proximoKm = 1;
  Duration _tempoUltimoKm = Duration.zero;
  int _proximaMilha = 1;
  Duration _tempoUltimaMilha = Duration.zero;

  // Controle de voltas manuais
  Duration _tempoUltimaVolta = Duration.zero;
  double _distanciaUltimaVoltaKm = 0.0;

  @override
  void initState() {
    super.initState();
    _tipoSelecionado = widget.tipoInicial;
    _iniciarGps();
    _iniciarCronometro();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsSub?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _alternarEstiloMapa() {
    setState(() {
      final estilos = EstiloMapaMoveria.values;
      _estiloMapa = estilos[(_estiloMapa.index + 1) % estilos.length];
    });
  }

  void _iniciarCronometro() {
    _stopwatch.start();
    _timer ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _iniciarGps() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      if (mounted) {
        setState(() => _statusGps = 'Ative o GPS do aparelho.');
      }
      return;
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() => _statusGps = 'Permissão de localização negada.');
      }
      return;
    }

    if (mounted) {
      setState(() {
        _gpsAtivo = true;
        _statusGps = 'GPS em segundo plano ativo';
      });
    }

    final LocationSettings configuracoes =
        defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                accuracy: LocationAccuracy.bestForNavigation,
                distanceFilter: 3,
                intervalDuration: const Duration(seconds: 2),
                foregroundNotificationConfig: const ForegroundNotificationConfig(
                  notificationTitle: 'Moveria — Corrida em andamento',
                  notificationText: 'Rastreando sua rota e ritmo por GPS.',
                  enableWakeLock: true,
                  setOngoing: true,
                ),
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.bestForNavigation,
                distanceFilter: 3,
              );

    _gpsSub = Geolocator.getPositionStream(locationSettings: configuracoes)
        .listen((pos) {
      if (pos.accuracy > 35) return;

      final novoPonto = LatLng(pos.latitude, pos.longitude);
      final agora = DateTime.now();

      double metros = 0;
      double velCalcMs = pos.speed > 0 ? pos.speed : 0;

      if (_pontos.isNotEmpty) {
        final ultimo = _pontos.last;
        metros = Geolocator.distanceBetween(
          ultimo.coordenada.latitude,
          ultimo.coordenada.longitude,
          novoPonto.latitude,
          novoPonto.longitude,
        );

        final seg = agora.difference(ultimo.timestamp).inMilliseconds / 1000.0;
        if (velCalcMs <= 0 && seg > 0) {
          velCalcMs = metros / seg;
        }
      }

      if (_stopwatch.isRunning || _pausadoAutomaticamente) {
        if (_autoPauseAtivo && _pontos.length > 5) {
          if (velCalcMs < 0.3 && _stopwatch.isRunning) {
            _stopwatch.stop();
            _pausadoAutomaticamente = true;
          } else if (velCalcMs >= 0.7 && _pausadoAutomaticamente) {
            _stopwatch.start();
            _pausadoAutomaticamente = false;
          }
        }
      }

      if (_stopwatch.isRunning) {
        if (_pontos.isEmpty) {
          _pontos.add(
            PontoRota(
              coordenada: novoPonto,
              altitudeM: pos.altitude,
              velocidadeMs: velCalcMs,
              timestamp: agora,
            ),
          );
        } else if (metros >= 2 && metros <= 150) {
          final ultimo = _pontos.last;
          _distanciaTotalKm += metros / 1000.0;
          final diffAlt = pos.altitude - ultimo.altitudeM;
          if (diffAlt > 0.5 && diffAlt < 20) {
            _elevacaoAcumuladaM += diffAlt;
          }
          _pontos.add(
            PontoRota(
              coordenada: novoPonto,
              altitudeM: pos.altitude,
              velocidadeMs: velCalcMs,
              timestamp: agora,
            ),
          );
          if (mounted) {
            _verificarParciaisEAlertas();
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _posicaoAtual = novoPonto;
        _altitudeAtualM = pos.altitude;
        _velocidadeAtualMs = velCalcMs;
      });
      _mapController.move(novoPonto, 16.5);
    });
  }

  void _verificarParciaisEAlertas() {
    final total = _stopwatch.elapsed;

    if (_distanciaTotalKm >= _proximoKm) {
      final parcial = total - _tempoUltimoKm;
      _parciaisKm.add(
        ParcialCorrida(
          indice: _proximoKm,
          unidade: 'km',
          tempoParcial: parcial,
          tempoTotal: total,
          distanciaKm: 1.0,
        ),
      );
      _tempoUltimoKm = total;
      final kmConcluido = _proximoKm;
      _proximoKm++;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Km $kmConcluido concluído! Ritmo: ${_formatarRitmo(parcial.inSeconds)}',
          ),
        ),
      );
    }

    const double kmPorMilha = 1.60934;
    if (_distanciaTotalKm >= _proximaMilha * kmPorMilha) {
      final parcial = total - _tempoUltimaMilha;
      _parciaisMilha.add(
        ParcialCorrida(
          indice: _proximaMilha,
          unidade: 'mi',
          tempoParcial: parcial,
          tempoTotal: total,
          distanciaKm: kmPorMilha,
        ),
      );
      _tempoUltimaMilha = total;
      _proximaMilha++;
    }
  }

  void _alternarPausa() {
    setState(() {
      _pausadoAutomaticamente = false;
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
      } else {
        _stopwatch.start();
      }
    });
  }

  void _marcarVoltaManual() {
    final total = _stopwatch.elapsed;
    final parcial = total - _tempoUltimaVolta;
    if (parcial.inMilliseconds < 500) return;

    final distVolta = (_distanciaTotalKm - _distanciaUltimaVoltaKm).clamp(
      0.0,
      999.0,
    );

    setState(() {
      _voltasManuais.insert(
        0,
        ParcialCorrida(
          indice: _voltasManuais.length + 1,
          unidade: 'volta',
          tempoParcial: parcial,
          tempoTotal: total,
          distanciaKm: distVolta,
        ),
      );
      _tempoUltimaVolta = total;
      _distanciaUltimaVoltaKm = _distanciaTotalKm;
    });
  }

  void _marcarPontoNoMapa(TipoPontoMapa tipo) {
    final coord =
        _posicaoAtual ?? (_pontos.isNotEmpty ? _pontos.last.coordenada : null);
    if (coord == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aguardando sinal de GPS para marcar ponto.'),
        ),
      );
      return;
    }

    setState(() {
      _pontosInteresse.add(
        PontoInteresse(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          tipo: tipo,
          coordenada: coord,
          descricao: tipo.rotulo,
          criadoEm: DateTime.now(),
        ),
      );
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${tipo.rotulo} marcado no mapa!')));
  }

  int get _ritmoMedioSegPorKm {
    if (_distanciaTotalKm < 0.05 || _stopwatch.elapsed.inSeconds <= 0) return 0;
    return (_stopwatch.elapsed.inSeconds / _distanciaTotalKm).round();
  }

  int get _ritmoInstantaneoSegPorKm {
    if (_velocidadeAtualMs < 0.5) return 0;
    return (1000.0 / _velocidadeAtualMs).round();
  }

  double get _velocidadeAtualKmh => _velocidadeAtualMs * 3.6;

  String _formatarTempo(Duration d) {
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _formatarRitmo(int segPorKm) {
    if (segPorKm <= 0) return '--:-- /km';
    final min = segPorKm ~/ 60;
    final seg = (segPorKm % 60).toString().padLeft(2, '0');
    return '$min:$seg /km';
  }

  Future<void> _finalizarOuDescartar() async {
    _stopwatch.stop();
    _timer?.cancel();
    _gpsSub?.cancel();

    final sessao = SessaoCorrida(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tipo: _tipoSelecionado,
      dataHora: DateTime.now(),
      tempoTotal: _stopwatch.elapsed,
      distanciaTotalKm: _distanciaTotalKm,
      elevacaoAcumuladaM: _elevacaoAcumuladaM,
      caloriasEstimadas: (_distanciaTotalKm * 62).round(),
      pontos: List<PontoRota>.from(_pontos),
      parciaisKm: List<ParcialCorrida>.from(_parciaisKm),
      parciaisMilha: List<ParcialCorrida>.from(_parciaisMilha),
      voltasManuais: _voltasManuais.reversed.toList(),
      pontosInteresse: List<PontoInteresse>.from(_pontosInteresse),
      ocultarInicioEFim: _ocultarInicioEFim,
      distanciaPlanejadaKm: widget.distanciaPlanejadaKm,
      pausaAutomaticaDetectada: _pausadoAutomaticamente,
    );

    final salvar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: _moveriaCard,
        title: const Text(
          'Finalizar corrida',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${sessao.tipo.rotulo} ·${_formatarTempo(sessao.tempoTotal)}',
              style: const TextStyle(
                color: _moveriaLima,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Distância: ${sessao.distanciaTotalKm.toStringAsFixed(2)} km\n'
              'Ritmo médio: ${_formatarRitmo(sessao.ritmoMedioSegPorKm)}\n'
              'Elevação +${sessao.elevacaoAcumuladaM.round()} m\n'
              'Parciais: ${sessao.parciaisKm.length} km · ${sessao.parciaisMilha.length} mi · ${sessao.voltasManuais.length} voltas',
              style: const TextStyle(color: _moveriaTextoSuave, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(ctx, false),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
            label: const Text(
              'Descartar',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.save_rounded),
            label: const Text('Salvar e ver mapa'),
            style: FilledButton.styleFrom(
              backgroundColor: _moveriaLima,
              foregroundColor: _moveriaFundo,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (salvar == true) {
      await MoveriaStore.instance.salvarCorrida(sessao);
      final healthService = HealthSyncService();
      final enviado = await healthService.salvarCorridaNoHealthConnect(sessao);
      if (mounted && !enviado) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Corrida salva localmente, mas não foi enviada ao Health Connect.',
            ),
          ),
        );
      }
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CorridaMapaResumoPage(sessao: sessao),
        ),
      );
    } else {
      Navigator.pop(context, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rodando = _stopwatch.isRunning;
    final centroInicial = _posicaoAtual ?? const LatLng(-23.3050, -45.9658);
    final coords = _pontos.map((p) => p.coordenada).toList();

    return Scaffold(
      backgroundColor: _moveriaFundo,
      appBar: AppBar(
        backgroundColor: _moveriaFundo,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            const MoveriaLogo.appBar(altura: 24),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<TipoCorrida>(
                  value: _tipoSelecionado,
                  dropdownColor: _moveriaCard,
                  style: const TextStyle(
                    color: Color(0xFFB4F000),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  items: TipoCorrida.values
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t.rotulo)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _tipoSelecionado = v);
                  },
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _finalizarOuDescartar,
              child: const Text(
                'Finalizar',
                style: TextStyle(
                  color: _moveriaLima,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: centroInicial,
                    initialZoom: 16,
                  ),
                  children: [
                    MoveriaMapaConfig.criarTileLayer(estilo: _estiloMapa),
                    if (coords.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: coords,
                            strokeWidth: 4.5,
                            color: _moveriaLima,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        if (_posicaoAtual != null)
                          Marker(
                            point: _posicaoAtual!,
                            width: 22,
                            height: 22,
                            child: Container(
                              decoration: BoxDecoration(
                                color: _moveriaLima,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                        ..._pontosInteresse.map(
                          (pi) => Marker(
                            point: pi.coordenada,
                            width: 28,
                            height: 28,
                            child: Icon(
                              pi.tipo == TipoPontoMapa.hidratacao
                                  ? Icons.water_drop_rounded
                                  : Icons.place_rounded,
                              color: pi.tipo == TipoPontoMapa.hidratacao
                                  ? Colors.lightBlueAccent
                                  : Colors.amberAccent,
                              size: 26,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.gps_fixed_rounded,
                          size: 14,
                          color: _gpsAtivo ? _moveriaLima : Colors.amberAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _pausadoAutomaticamente
                              ? 'Pausa automática'
                              : _statusGps,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: BotaoEstiloMapa(
                    estiloAtual: _estiloMapa,
                    onAlternar: _alternarEstiloMapa,
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Row(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'poi',
                        backgroundColor: _moveriaCard,
                        foregroundColor: Colors.amberAccent,
                        onPressed: () =>
                            _marcarPontoNoMapa(TipoPontoMapa.interesse),
                        child: const Icon(
                          Icons.add_location_alt_rounded,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 6),
                      FloatingActionButton.small(
                        heroTag: 'agua',
                        backgroundColor: _moveriaCard,
                        foregroundColor: Colors.lightBlueAccent,
                        onPressed: () =>
                            _marcarPontoNoMapa(TipoPontoMapa.hidratacao),
                        child: const Icon(Icons.water_drop_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _moveriaCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: rodando
                          ? _moveriaLima.withValues(alpha: 0.45)
                          : _moveriaBorda,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _formatarTempo(_stopwatch.elapsed),
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniMetrica(
                            'DISTÂNCIA',
                            '${_distanciaTotalKm.toStringAsFixed(2)} km',
                          ),
                          _MiniMetrica(
                            'RITMO ATUAL',
                            _formatarRitmo(_ritmoInstantaneoSegPorKm),
                          ),
                          _MiniMetrica(
                            'RITMO MÉDIO',
                            _formatarRitmo(_ritmoMedioSegPorKm),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: _moveriaBorda),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniMetrica(
                            'VELOCIDADE',
                            '${_velocidadeAtualKmh.toStringAsFixed(1)} km/h',
                          ),
                          _MiniMetrica(
                            'ALTITUDE',
                            '${_altitudeAtualM.round()} m',
                          ),
                          _MiniMetrica(
                            'ELEVAÇÃO +',
                            '+${_elevacaoAcumuladaM.round()} m',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _alternarPausa,
                        icon: Icon(
                          rodando
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(rodando ? 'Pausar' : 'Retomar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: _moveriaBorda),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _marcarVoltaManual,
                        icon: const Icon(Icons.flag_rounded),
                        label: const Text('Volta manual'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _moveriaLima,
                          foregroundColor: _moveriaFundo,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _autoPauseAtivo,
                        activeColor: _moveriaLima,
                        checkColor: _moveriaFundo,
                        title: const Text(
                          'Pausa automática',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                        onChanged: (v) =>
                            setState(() => _autoPauseAtivo = v ?? true),
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _ocultarInicioEFim,
                        activeColor: _moveriaLima,
                        checkColor: _moveriaFundo,
                        title: const Text(
                          'Ocultar início/fim',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                        onChanged: (v) =>
                            setState(() => _ocultarInicioEFim = v ?? false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetrica extends StatelessWidget {
  const _MiniMetrica(this.rotulo, this.valor);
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
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
            color: _moveriaTextoSuave,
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