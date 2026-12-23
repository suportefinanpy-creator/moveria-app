import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../theme/moveria_design.dart';

import 'package:forui/forui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moveria/features/corrida/health_sync_service.dart';
import 'package:moveria/widget/moveria_logo.dart';

import '../../data/moveria_store.dart';
import 'corrida_config.dart';
import 'corrida_mapa_resumo_page.dart';
import 'corrida_registro_modelos.dart';
import 'moveria_mapa_config.dart';

const Color _moveriaFundo = Color(0xFF0C1219);
const Color _moveriaCard = Color(0xFF151E28);
const Color _moveriaBorda = Color(0xFF2B3946);
const Color _moveriaTextoSuave = Color(0xFFA0ADB9);
const Color _moveriaLima = Color(0xFF70D8CB);

class ExecucaoCorridaPage extends StatefulWidget {
  const ExecucaoCorridaPage({
    super.key,
    this.tipoInicial = TipoCorrida.continua,
    this.distanciaPlanejadaKm,
    this.ritmoAlvoSegPorKm,
  });

  final TipoCorrida tipoInicial;
  final double? distanciaPlanejadaKm;
  final int? ritmoAlvoSegPorKm;

  @override
  State<ExecucaoCorridaPage> createState() => _ExecucaoCorridaPageState();
}

class _ExecucaoCorridaPageState extends State<ExecucaoCorridaPage>
    with WidgetsBindingObserver {
  final Stopwatch _stopwatch = Stopwatch();
  final MapController _mapController = MapController();
  Timer? _timer;
  StreamSubscription<Position>? _gpsSub;
  StreamSubscription<dynamic>? _passosSub;
  DateTime? _ultimoTick;
  late DateTime _inicioCorrida;
  bool _mapaPronto = false;

  CorridaConfig get _cfg => CorridaConfigController.instance.config;

  late TipoCorrida _tipoSelecionado;
  EstiloMapaMoveria _estiloMapa = EstiloMapaMoveria.escuro;
  bool _autoPauseAtivo = true;
  bool _pausadoAutomaticamente = false;
  bool _ocultarInicioEFim = false;

  // --- CONTÍNUA: alerta de hidratação a cada 25 min ---
  int _ultimoAlertaHidratacaoMin = 0;

  // --- INTERVALADO: timer regressivo automático FORTE ↔ REC ---
  bool _emBlocoForte = true;
  int _contadorTiros = 0;
  int _duracaoTiroSeg = 60;
  int _duracaoRecSeg = 60;
  double _restanteBlocoSeg = 60.0;

  // --- RITMO ALVO / PROVA: parâmetros ajustáveis ao vivo ---
  late int _ritmoAlvoSegPorKm;
  late double _distanciaProvaKm;

  // --- ESTEIRA (INDOOR): avanço automático pela velocidade ---
  double _velocidadeEsteiraKmh = 9.0;

  // --- SUBIDA / TRILHA: desnível negativo e inclinação atual ---
  double _elevacaoNegativaM = 0.0;
  double _inclinacaoAtualPct = 0.0;

  final List<PontoRota> _pontos = [];
  final List<ParcialCorrida> _parciaisKm = [];
  final List<ParcialCorrida> _parciaisMilha = [];
  final List<ParcialCorrida> _voltasManuais = [];
  final List<PontoInteresse> _pontosInteresse = [];

  LatLng? _posicaoAtual;
  String _statusGps = 'Obtendo sinal de GPS...';
  bool _gpsAtivo = false;
  bool _precisaoLocalizacaoReduzida = false;
  bool _gpsFalhou = false;
  bool _passosSensorDisponivel = false;
  int _passosDuranteCorrida = 0;

  double _distanciaTotalKm = 0.0;
  double _elevacaoAcumuladaM = 0.0;
  double _altitudeAtualM = 0.0;
  double _velocidadeAtualMs = 0.0;

  // Controle de parciais automáticas
  double _proximoKm = 1.0;
  Duration _tempoUltimoKm = Duration.zero;
  int _proximaMilha = 1;
  Duration _tempoUltimaMilha = Duration.zero;

  // Controle de voltas manuais
  Duration _tempoUltimaVolta = Duration.zero;
  double _distanciaUltimaVoltaKm = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tipoSelecionado = widget.tipoInicial;
    _inicioCorrida = DateTime.now();
    _ritmoAlvoSegPorKm = widget.ritmoAlvoSegPorKm ?? 330; // padrão 5:30 /km
    _distanciaProvaKm = widget.distanciaPlanejadaKm ?? 5.0;
    _autoPauseAtivo = _tipoSelecionado.pausaAutomaticaPadrao;
    _ocultarInicioEFim = _cfg.privacidadeInicioFim;
    _proximoKm = _cfg.distanciaParcial;
    _restanteBlocoSeg = _duracaoTiroSeg.toDouble();

    unawaited(_iniciarContadorPassos());
    if (_tipoSelecionado.usaGps) {
      _iniciarGps();
    } else {
      _gpsAtivo = false;
      _statusGps = 'Modo indoor (GPS desligado)';
      _velocidadeAtualMs = _velocidadeEsteiraKmh / 3.6;
    }
    _iniciarCronometro();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _gpsSub?.cancel();
    _passosSub?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _tipoSelecionado.usaGps) {
      unawaited(_revalidarGpsAoRetomar());
    }
  }

  Future<void> _revalidarGpsAoRetomar() async {
    try {
      final precisa =
          await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.precise;
      if (!mounted) return;
      setState(() {
        _precisaoLocalizacaoReduzida = !precisa;
        if (!precisa) {
          _gpsAtivo = false;
          _statusGps = 'Ative a localização precisa; toque aqui.';
        }
      });
      if (precisa && _gpsFalhou) await _iniciarGps();
    } catch (_) {
      // O stream principal informa falhas de permissão no próprio status do GPS.
    }
  }

  Future<void> _iniciarContadorPassos() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final permissao = await Permission.activityRecognition.request();
    if (!permissao.isGranted || !mounted) return;

    _passosSub = const EventChannel('com.br.moveria.app/step_events')
        .receiveBroadcastStream()
        .listen(
          (evento) {
            if (evento is! Map) return;
            final sensorDisponivel = evento['available'];
            final novosPassos = evento['steps'];
            if (!mounted) return;
            setState(() {
              if (sensorDisponivel is bool) {
                _passosSensorDisponivel = sensorDisponivel;
              }
              if (novosPassos is num && _stopwatch.isRunning) {
                _passosDuranteCorrida += novosPassos.toInt();
              }
            });
          },
          onError: (_) {
            if (mounted) setState(() => _passosSensorDisponivel = false);
          },
        );
  }

  void _alternarEstiloMapa() {
    setState(() {
      final estilos = EstiloMapaMoveria.values;
      _estiloMapa = estilos[(_estiloMapa.index + 1) % estilos.length];
    });
  }

  void _iniciarCronometro() {
    _stopwatch.start();
    _ultimoTick = DateTime.now();
    _timer ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      final agora = DateTime.now();
      final dtSeg = _ultimoTick == null
          ? 0.0
          : agora.difference(_ultimoTick!).inMilliseconds / 1000.0;
      _ultimoTick = agora;

      if (_stopwatch.isRunning && dtSeg > 0 && mounted) {
        // 1) ESTEIRA: calcula distância automaticamente pela velocidade
        if (_tipoSelecionado == TipoCorrida.esteira) {
          final kmAvanco = (_velocidadeEsteiraKmh / 3600.0) * dtSeg;
          _distanciaTotalKm += kmAvanco;
          _velocidadeAtualMs = _velocidadeEsteiraKmh / 3.6;
          _verificarParciaisEAlertas();
        }

        // 2) INTERVALADO: timer regressivo automático FORTE ↔ REC
        if (_tipoSelecionado == TipoCorrida.intervalado) {
          _restanteBlocoSeg -= dtSeg;
          if (_restanteBlocoSeg <= 0) {
            HapticFeedback.heavyImpact();
            _marcarVoltaManual(automatica: true);
            _restanteBlocoSeg =
                (_emBlocoForte ? _duracaoTiroSeg : _duracaoRecSeg).toDouble();
          }
        }

        // 3) CONTÍNUA: alerta de hidratação a cada 25 minutos
        if (_tipoSelecionado == TipoCorrida.continua) {
          final minAtual = _stopwatch.elapsed.inMinutes;
          if (minAtual >= 25 && minAtual >= _ultimoAlertaHidratacaoMin + 25) {
            _ultimoAlertaHidratacaoMin = minAtual;
            HapticFeedback.mediumImpact();
            showFToast(
              context: context,
              title: Text('$minAtual min de corrida — hora de se hidratar!'),
            );
          }
        }
      }

      if (mounted) setState(() {});
    });
  }

  void _pararGps() {
    _gpsSub?.cancel();
    _gpsSub = null;
    _gpsFalhou = false;
    _gpsAtivo = false;
    _statusGps = 'Modo indoor (GPS desligado)';
  }

  Future<void> _iniciarGps() async {
    if (!_tipoSelecionado.usaGps) {
      _pararGps();
      return;
    }

    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      if (mounted) {
        setState(() {
          _gpsAtivo = false;
          _statusGps = 'Ative o GPS do aparelho.';
        });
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
        setState(() {
          _gpsAtivo = false;
          _statusGps = 'Permissão de localização negada.';
        });
      }
      return;
    }

    try {
      _precisaoLocalizacaoReduzida =
          await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
    } catch (_) {
      _precisaoLocalizacaoReduzida = false;
    }

    if (mounted) {
      setState(() {
        _gpsAtivo = false;
        _statusGps = 'Buscando sinal de GPS...';
      });
    }

    try {
      final inicial = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (mounted && _tipoSelecionado.usaGps) {
        final coord = LatLng(inicial.latitude, inicial.longitude);
        setState(() {
          _posicaoAtual = coord;
          _altitudeAtualM = inicial.altitude;
          _gpsAtivo = _posicaoServeParaRota(inicial);
          _statusGps = _statusDaPosicao(inicial);
        });
        if (_mapaPronto) {
          _mapController.move(coord, 16.5);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _gpsAtivo = false;
          _statusGps = 'Sem posição inicial; aguardando sinal GPS...';
        });
      }
    }

    final LocationAccuracy precisao = _cfg.gpsAltaPrecisao
        ? LocationAccuracy.bestForNavigation
        : LocationAccuracy.medium;
    const int filtroDistancia = 0;
    const Duration intervalo = Duration(seconds: 1);

    final LocationSettings configuracoes =
        defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: precisao,
            distanceFilter: filtroDistancia,
            intervalDuration: intervalo,
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'Moveria — Corrida em andamento',
              notificationText: 'Rastreando sua rota e ritmo por GPS.',
              notificationChannelName: 'Corrida em andamento',
              enableWakeLock: true,
              setOngoing: true,
            ),
          )
        : LocationSettings(accuracy: precisao, distanceFilter: filtroDistancia);

    _gpsSub?.cancel();
    _gpsFalhou = false;
    _gpsSub = Geolocator.getPositionStream(locationSettings: configuracoes)
        .listen(
          (pos) {
            if (!_tipoSelecionado.usaGps) return;

            final novoPonto = LatLng(pos.latitude, pos.longitude);
            final timestamp = pos.timestamp;

            if (mounted) {
              setState(() {
                _posicaoAtual = novoPonto;
                _altitudeAtualM = pos.altitude;
                _gpsAtivo = _posicaoServeParaRota(pos);
                _statusGps = _statusDaPosicao(pos);
              });
              if (_mapaPronto) {
                _mapController.move(novoPonto, 16.5);
              }
            }

            if (!_posicaoServeParaRota(pos)) return;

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

              final seg =
                  timestamp.difference(ultimo.timestamp).inMilliseconds /
                  1000.0;
              if (velCalcMs <= 0 && seg > 0) {
                velCalcMs = metros / seg;
              }

              if (seg <= 0) return;
              if (seg > 30) {
                if (_stopwatch.isRunning) {
                  _pontos.add(
                    PontoRota(
                      coordenada: novoPonto,
                      altitudeM: pos.altitude,
                      velocidadeMs: 0,
                      timestamp: timestamp,
                    ),
                  );
                }
                return;
              }
              if (metros > (seg * 10).clamp(12.0, 80.0)) return;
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
                    timestamp: timestamp,
                  ),
                );
              } else if (metros >= 1) {
                final ultimo = _pontos.last;
                _distanciaTotalKm += metros / 1000.0;

                final diffAlt = pos.altitude - ultimo.altitudeM;
                if (diffAlt > 0.5 && diffAlt < 20) {
                  _elevacaoAcumuladaM += diffAlt;
                } else if (diffAlt < -0.5 && diffAlt > -20) {
                  _elevacaoNegativaM += diffAlt.abs();
                }
                if (metros > 1) {
                  _inclinacaoAtualPct = ((diffAlt / metros) * 100).clamp(
                    -35.0,
                    35.0,
                  );
                }

                _pontos.add(
                  PontoRota(
                    coordenada: novoPonto,
                    altitudeM: pos.altitude,
                    velocidadeMs: velCalcMs,
                    timestamp: timestamp,
                  ),
                );
                if (mounted) {
                  _verificarParciaisEAlertas();
                  _statusGps =
                      'Rota gravada · ${_distanciaTotalKm.toStringAsFixed(2)} km';
                }
              }
            }

            if (!mounted) return;
            setState(() {
              _velocidadeAtualMs = velCalcMs;
            });
          },
          onError: (Object erro) {
            if (!mounted) return;
            setState(() {
              _gpsSub = null;
              _gpsFalhou = true;
              _gpsAtivo = false;
              _statusGps = 'Falha no GPS. Toque para tentar novamente.';
            });
          },
          onDone: () {
            if (!mounted || !_tipoSelecionado.usaGps) return;
            setState(() {
              _gpsSub = null;
              _gpsFalhou = true;
              _gpsAtivo = false;
              _statusGps = 'Rastreamento interrompido. Toque para retomar.';
            });
          },
          cancelOnError: true,
        );
  }

  bool _posicaoServeParaRota(Position pos) =>
      !_precisaoLocalizacaoReduzida &&
      pos.accuracy.isFinite &&
      pos.accuracy >= 0 &&
      pos.accuracy <= 35;

  String _statusDaPosicao(Position pos) {
    if (_precisaoLocalizacaoReduzida) {
      return 'Ative a localização precisa; toque aqui.';
    }
    if (pos.accuracy > 35) {
      return 'Sinal fraco (±${pos.accuracy.round()} m)';
    }
    return _pontos.length >= 2
        ? 'GPS ativo · ${_distanciaTotalKm.toStringAsFixed(2)} km gravados'
        : 'GPS ativo · aguardando deslocamento';
  }

  Future<void> _aoTocarStatusGps() async {
    if (_precisaoLocalizacaoReduzida) {
      await Geolocator.openAppSettings();
    } else if (_gpsFalhou) {
      await _iniciarGps();
    }
  }

  void _aoMapaPronto() {
    _mapaPronto = true;
    final posicao = _posicaoAtual;
    if (posicao != null) {
      _mapController.move(posicao, 16.5);
    }
  }

  void _verificarParciaisEAlertas() {
    if (!_cfg.parciaisAutomaticas) return;
    final total = _stopwatch.elapsed;

    final passoKm = _cfg.distanciaParcial;
    if (_distanciaTotalKm >= _proximoKm) {
      final parcial = total - _tempoUltimoKm;
      final indice = _parciaisKm.length + 1;
      _parciaisKm.add(
        ParcialCorrida(
          indice: indice,
          unidade: 'km',
          tempoParcial: parcial,
          tempoTotal: total,
          distanciaKm: passoKm,
        ),
      );
      _tempoUltimoKm = total;
      final distLabel = passoKm == 1.0
          ? 'Km $indice'
          : '${_proximoKm.toStringAsFixed(1)} km';
      _proximoKm += passoKm;

      showFToast(
        context: context,
        title: Text(
          '$distLabel concluído! Ritmo: ${_formatarRitmo(parcial.inSeconds)}',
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
        _ultimoTick = DateTime.now();
        _stopwatch.start();
      }
    });
  }

  void _marcarVoltaManual({bool automatica = false}) {
    final total = _stopwatch.elapsed;
    final parcial = total - _tempoUltimaVolta;
    if (!automatica && parcial.inMilliseconds < 500) return;

    final distVolta = (_distanciaTotalKm - _distanciaUltimaVoltaKm).clamp(
      0.0,
      999.0,
    );

    setState(() {
      String unidade = 'volta';
      if (_tipoSelecionado == TipoCorrida.intervalado) {
        if (_emBlocoForte) {
          _contadorTiros++;
          unidade = 'tiro';
        } else {
          unidade = 'rec';
        }
        _emBlocoForte = !_emBlocoForte;
        if (!automatica) {
          _restanteBlocoSeg = (_emBlocoForte ? _duracaoTiroSeg : _duracaoRecSeg)
              .toDouble();
        }
      }

      _voltasManuais.insert(
        0,
        ParcialCorrida(
          indice:
              _tipoSelecionado == TipoCorrida.intervalado && unidade == 'tiro'
              ? _contadorTiros
              : _voltasManuais.length + 1,
          unidade: unidade,
          tempoParcial: parcial,
          tempoTotal: total,
          distanciaKm: distVolta,
        ),
      );
      _tempoUltimaVolta = total;
      _distanciaUltimaVoltaKm = _distanciaTotalKm;
    });
  }

  void _adicionarDistanciaEsteira(double km) {
    if (!_stopwatch.isRunning) return;
    setState(() {
      _distanciaTotalKm += km;
      _verificarParciaisEAlertas();
    });
  }

  void _marcarPontoNoMapa(TipoPontoMapa tipo) {
    final coord =
        _posicaoAtual ?? (_pontos.isNotEmpty ? _pontos.last.coordenada : null);
    if (coord == null) {
      showFToast(
        context: context,
        title: Text('Aguardando sinal de GPS para marcar ponto.'),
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
    showFToast(
      context: context,
      title: Text('${tipo.rotulo} marcado no mapa!'),
    );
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

  int get _cadenciaAtualSpm {
    final minutosAtivos = _stopwatch.elapsed.inMilliseconds / 60000.0;
    if (_passosDuranteCorrida == 0 || minutosAtivos <= 0) return 0;
    return (_passosDuranteCorrida / minutosAtivos).round();
  }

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

  int get _caloriasEstimadas =>
      (_distanciaTotalKm * _tipoSelecionado.fatorCalorias).round();

  /// Calcula vantagem ou atraso em metros em relação ao Coelho Virtual (Ghost Pacer)
  double get _coelhoVirtualMetros {
    if (_ritmoAlvoSegPorKm <= 0) return 0;
    final distEsperadaKm = _stopwatch.elapsed.inSeconds / _ritmoAlvoSegPorKm;
    return (_distanciaTotalKm - distEsperadaKm) * 1000.0;
  }

  String _textoStatusRitmoAlvo() {
    final atual = _ritmoInstantaneoSegPorKm > 0
        ? _ritmoInstantaneoSegPorKm
        : _ritmoMedioSegPorKm;
    if (atual <= 0) return 'Aguardando movimento para comparar ritmo...';
    final diff = atual - _ritmoAlvoSegPorKm;
    if (diff.abs() <= 5)
      return 'No ritmo alvo (${_formatarRitmo(_ritmoAlvoSegPorKm)})';
    if (diff > 5)
      return 'Acelere ${diff}s/km (alvo ${_formatarRitmo(_ritmoAlvoSegPorKm)})';
    return 'Segure ${diff.abs()}s/km (alvo ${_formatarRitmo(_ritmoAlvoSegPorKm)})';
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
      caloriasEstimadas: _caloriasEstimadas,
      pontos: List<PontoRota>.from(_pontos),
      parciaisKm: List<ParcialCorrida>.from(_parciaisKm),
      parciaisMilha: List<ParcialCorrida>.from(_parciaisMilha),
      voltasManuais: _voltasManuais.reversed.toList(),
      pontosInteresse: List<PontoInteresse>.from(_pontosInteresse),
      ocultarInicioEFim: _ocultarInicioEFim,
      distanciaPlanejadaKm: _tipoSelecionado == TipoCorrida.competitiva
          ? _distanciaProvaKm
          : widget.distanciaPlanejadaKm,
      pausaAutomaticaDetectada: _pausadoAutomaticamente,
    );

    final salvar = await showFDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx, style, animation) => MoveriaDialog(
        title: const Text(
          'Finalizar corrida',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${sessao.tipo.rotulo} · ${_formatarTempo(sessao.tempoTotal)}',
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
              'Parciais: ${sessao.parciaisKm.length} km · ${sessao.voltasManuais.length} voltas/tiros',
              style: const TextStyle(color: _moveriaTextoSuave, fontSize: 13),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: .destructive,
            onPress: () => Navigator.pop(ctx, false),
            prefix: const Icon(
              FLucideIcons.circleHelp,
              color: Colors.redAccent,
            ),
            child: const Text(
              'Descartar',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FButton(
            variant: .primary,
            onPress: () => Navigator.pop(ctx, true),
            prefix: const Icon(FLucideIcons.save),
            child: const Text('Salvar e ver mapa'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (salvar == true) {
      final healthService = HealthSyncService();
      int? passos = _passosDuranteCorrida > 0 ? _passosDuranteCorrida : null;
      if (passos == null) {
        try {
          passos = await healthService.lerPassosNoPeriodo(
            _inicioCorrida,
            sessao.dataHora,
          );
        } catch (_) {
          passos = null;
        }
      }
      final minutosAtivos = sessao.tempoTotal.inSeconds / 60;
      final sessaoComPassos = sessao.copyWith(
        passos: passos,
        cadenciaMediaSpm: passos != null && minutosAtivos > 0
            ? (passos / minutosAtivos).round()
            : null,
      );
      await MoveriaStore.instance.salvarCorrida(sessaoComPassos);
      final enviado = await healthService.salvarCorridaNoHealthConnect(
        sessaoComPassos,
      );
      if (mounted && !enviado) {
        showFToast(
          context: context,
          title: Text(
            'Corrida salva localmente, mas não foi enviada ao Health Connect.',
          ),
        );
      }
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CorridaMapaResumoPage(sessao: sessaoComPassos),
        ),
      );
    } else {
      Navigator.pop(context, null);
    }
  }

  Widget _construirPainelModo() {
    switch (_tipoSelecionado) {
      case TipoCorrida.continua:
        final faltamMin = 25 - (_stopwatch.elapsed.inMinutes % 25);
        return _CardModo(
          corBorda: _moveriaBorda,
          icone: FLucideIcons.droplet,
          titulo: 'Alerta de hidratação ativo',
          subtitulo:
              'Próximo aviso em ~$faltamMin min · Auto-pause inteligente.',
        );

      case TipoCorrida.intervalado:
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _moveriaCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _emBlocoForte
                  ? _moveriaLima.withValues(alpha: 0.7)
                  : Colors.lightBlueAccent.withValues(alpha: 0.7),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _emBlocoForte
                          ? _moveriaLima
                          : Colors.lightBlueAccent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _emBlocoForte
                          ? 'FORTE #${_contadorTiros + 1}'
                          : 'RECUPERAÇÃO',
                      style: const TextStyle(
                        color: _moveriaFundo,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '${_restanteBlocoSeg.ceil()}s',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tiro: ${_duracaoTiroSeg}s',
                    style: const TextStyle(
                      color: _moveriaTextoSuave,
                      fontSize: 12,
                    ),
                  ),
                  Row(
                    children: [
                      _BotaoAjusteMini(
                        '-15s',
                        () => setState(() {
                          _duracaoTiroSeg = (_duracaoTiroSeg - 15).clamp(
                            15,
                            600,
                          );
                          if (_emBlocoForte)
                            _restanteBlocoSeg = _duracaoTiroSeg.toDouble();
                        }),
                      ),
                      const SizedBox(width: 6),
                      _BotaoAjusteMini(
                        '+15s',
                        () => setState(() {
                          _duracaoTiroSeg = (_duracaoTiroSeg + 15).clamp(
                            15,
                            600,
                          );
                          if (_emBlocoForte)
                            _restanteBlocoSeg = _duracaoTiroSeg.toDouble();
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );

      case TipoCorrida.ritmoAlvo:
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _moveriaCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _moveriaLima.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Alvo: ${_formatarRitmo(_ritmoAlvoSegPorKm)}',
                    style: const TextStyle(
                      color: _moveriaLima,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    children: [
                      _BotaoAjusteMini(
                        '-5s',
                        () => setState(() {
                          _ritmoAlvoSegPorKm = (_ritmoAlvoSegPorKm - 5).clamp(
                            180,
                            720,
                          );
                        }),
                      ),
                      const SizedBox(width: 6),
                      _BotaoAjusteMini(
                        '+5s',
                        () => setState(() {
                          _ritmoAlvoSegPorKm = (_ritmoAlvoSegPorKm + 5).clamp(
                            180,
                            720,
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _textoStatusRitmoAlvo(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case TipoCorrida.subida:
        return _CardModo(
          corBorda: Colors.greenAccent.withValues(alpha: 0.5),
          icone: FLucideIcons.mountain,
          titulo:
              'Inclinação ${_inclinacaoAtualPct.toStringAsFixed(1)}% · +${_elevacaoAcumuladaM.round()}m / -${_elevacaoNegativaM.round()}m',
          subtitulo:
              'Altitude atual: ${_altitudeAtualM.round()} m (cálculo em tempo real).',
        );

      case TipoCorrida.esteira:
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _moveriaCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _moveriaBorda),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Velocidade da esteira',
                    style: TextStyle(color: _moveriaTextoSuave, fontSize: 11),
                  ),
                  Text(
                    '${_velocidadeEsteiraKmh.toStringAsFixed(1)} km/h',
                    style: const TextStyle(
                      color: _moveriaLima,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _BotaoAjusteMini(
                    '-0,5',
                    () => setState(() {
                      _velocidadeEsteiraKmh = (_velocidadeEsteiraKmh - 0.5)
                          .clamp(2.0, 22.0);
                      _velocidadeAtualMs = _velocidadeEsteiraKmh / 3.6;
                    }),
                  ),
                  const SizedBox(width: 6),
                  _BotaoAjusteMini(
                    '+0,5',
                    () => setState(() {
                      _velocidadeEsteiraKmh = (_velocidadeEsteiraKmh + 0.5)
                          .clamp(2.0, 22.0);
                      _velocidadeAtualMs = _velocidadeEsteiraKmh / 3.6;
                    }),
                  ),
                ],
              ),
            ],
          ),
        );

      case TipoCorrida.competitiva:
        final diffM = _coelhoVirtualMetros;
        final aFrente = diffM >= 0;
        final prog = (_distanciaTotalKm / _distanciaProvaKm).clamp(0.0, 1.0);
        final projecao = _ritmoMedioSegPorKm > 0
            ? Duration(
                seconds: (_distanciaProvaKm * _ritmoMedioSegPorKm).round(),
              )
            : null;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _moveriaCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: aFrente
                  ? _moveriaLima.withValues(alpha: 0.6)
                  : Colors.amberAccent.withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Coelho: ${aFrente ? '+' : ''}${diffM.round()} m ${aFrente ? 'à frente' : 'atrás'}',
                    style: TextStyle(
                      color: aFrente ? _moveriaLima : Colors.amberAccent,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  FSelect<double>.rich(
                    format: (value) => value.toString(),
                    control: .lifted(
                      value: _distanciaProvaKm,
                      onChange: (v) {
                        if (v != null) setState(() => _distanciaProvaKm = v);
                      },
                    ),
                    children: const [
                      FSelectItem(value: 5.0, title: Text('5 km')),
                      FSelectItem(value: 10.0, title: Text('10 km')),
                      FSelectItem(value: 21.1, title: Text('21,1 km')),
                      FSelectItem(value: 42.2, title: Text('42,2 km')),
                    ],
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: prog,
                  minHeight: 6,
                  color: _moveriaLima,
                  backgroundColor: _moveriaBorda,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_distanciaTotalKm.toStringAsFixed(2)} / ${_distanciaProvaKm.toStringAsFixed(1)} km'
                '${projecao != null ? ' · Projeção: ${_formatarTempo(projecao)}' : ''}',
                style: const TextStyle(color: _moveriaTextoSuave, fontSize: 11),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rodando = _stopwatch.isRunning;
    final isIndoor = _tipoSelecionado == TipoCorrida.esteira;
    final centroInicial = _posicaoAtual ?? const LatLng(-23.3050, -45.9658);
    final coords = _pontos.map((p) => p.coordenada).toList();

    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Row(
          children: [
            const MoveriaLogo.appBar(altura: 24),
            const SizedBox(width: 12),
            Expanded(
              child: FSelect<TipoCorrida>.rich(
                format: (value) => value.rotulo,
                control: .lifted(
                  value: _tipoSelecionado,
                  onChange: (v) {
                    if (v != null) {
                      setState(() {
                        _tipoSelecionado = v;
                        _autoPauseAtivo = v.pausaAutomaticaPadrao;
                        _emBlocoForte = true;
                        _restanteBlocoSeg = _duracaoTiroSeg.toDouble();
                        if (!v.usaGps) {
                          _pausadoAutomaticamente = false;
                          _pararGps();
                          _velocidadeAtualMs = _velocidadeEsteiraKmh / 3.6;
                          if (!_stopwatch.isRunning) _stopwatch.start();
                        } else if (_gpsSub == null) {
                          _iniciarGps();
                        }
                      });
                    }
                  },
                ),
                children: TipoCorrida.values
                    .map((t) => FSelectItem(value: t, title: Text(t.rotulo)))
                    .toList(),
              ),
            ),
          ],
        ),
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.check),
            semanticsTooltip: 'Finalizar corrida',
            onPress: _finalizarOuDescartar,
          ),
        ],
      ),
      child: Column(
        children: [
          if (!isIndoor)
            SizedBox(
              height: 220,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: centroInicial,
                      initialZoom: 16,
                      onMapReady: _aoMapaPronto,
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
                                    ? FLucideIcons.droplet
                                    : FLucideIcons.mapPin,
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
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 310),
                      child: FTappable(
                        onPress: _precisaoLocalizacaoReduzida || _gpsFalhou
                            ? _aoTocarStatusGps
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                FLucideIcons.crosshair,
                                size: 14,
                                color: _gpsAtivo
                                    ? _moveriaLima
                                    : Colors.amberAccent,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _pausadoAutomaticamente
                                      ? 'Pausa automática'
                                      : _statusGps,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_precisaoLocalizacaoReduzida || _gpsFalhou)
                                const Padding(
                                  padding: EdgeInsets.only(left: 5),
                                  child: Icon(
                                    FLucideIcons.externalLink,
                                    size: 12,
                                    color: _moveriaLima,
                                  ),
                                ),
                            ],
                          ),
                        ),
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
                          foregroundColor: Colors.amberAccent,
                          onPressed: () =>
                              _marcarPontoNoMapa(TipoPontoMapa.interesse),
                          child: const Icon(FLucideIcons.mapPinPlus, size: 18),
                        ),
                        const SizedBox(width: 6),
                        FloatingActionButton.small(
                          heroTag: 'agua',
                          foregroundColor: Colors.lightBlueAccent,
                          onPressed: () =>
                              _marcarPontoNoMapa(TipoPontoMapa.hidratacao),
                          child: const Icon(FLucideIcons.droplet, size: 18),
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
                _construirPainelModo(),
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
                          _MiniMetrica('CALORIAS', '$_caloriasEstimadas kcal'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'PASSOS  $_passosDuranteCorrida  ·  CADÊNCIA  '
                        '${_cadenciaAtualSpm == 0 ? '--' : _cadenciaAtualSpm} spm'
                        '${_passosSensorDisponivel ? '' : '  ·  sensor indisponível'}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _moveriaTextoSuave,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FButton(
                        variant: .outline,
                        onPress: _alternarPausa,
                        prefix: Icon(
                          rodando ? FLucideIcons.pause : FLucideIcons.play,
                        ),
                        child: Text(rodando ? 'Pausar' : 'Retomar'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FButton(
                        variant: .primary,
                        onPress: isIndoor
                            ? () => _adicionarDistanciaEsteira(1.0)
                            : () => _marcarVoltaManual(),
                        prefix: Icon(
                          isIndoor ? FLucideIcons.plus : FLucideIcons.flag,
                        ),
                        child: Text(_tipoSelecionado.rotuloVolta),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (!isIndoor)
                  Row(
                    children: [
                      Expanded(
                        child: FCheckbox(
                          label: const Text(
                            'Pausa automática',
                            style: TextStyle(fontSize: 12, color: Colors.white),
                          ),
                          value: _autoPauseAtivo,
                          onChange: (v) => setState(() => _autoPauseAtivo = v),
                        ),
                      ),
                      Expanded(
                        child: FCheckbox(
                          label: const Text(
                            'Ocultar início/fim',
                            style: TextStyle(fontSize: 12, color: Colors.white),
                          ),
                          value: _ocultarInicioEFim,
                          onChange: (v) =>
                              setState(() => _ocultarInicioEFim = v),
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

class _CardModo extends StatelessWidget {
  const _CardModo({
    required this.corBorda,
    required this.icone,
    required this.titulo,
    required this.subtitulo,
  });

  final Color corBorda;
  final IconData icone;
  final String titulo;
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _moveriaCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: corBorda),
      ),
      child: Row(
        children: [
          Icon(icone, color: _moveriaLima, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    color: _moveriaTextoSuave,
                    fontSize: 11,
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

class _BotaoAjusteMini extends StatelessWidget {
  const _BotaoAjusteMini(this.texto, this.onTap);
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FTappable(
      onPress: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _moveriaFundo,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _moveriaBorda),
        ),
        child: Text(
          texto,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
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
