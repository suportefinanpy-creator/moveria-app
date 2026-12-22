import 'package:flutter/foundation.dart';

/// Configurações persistidas do módulo de Corrida do Moveria.
class CorridaConfig {
  const CorridaConfig({
    this.unidadeDistancia = 'km',
    this.unidadeRitmo = 'min/km',
    this.unidadeVelocidade = 'km/h',
    this.unidadePeso = 'kg',
    this.formatoHora = '24h',
    this.distanciaParcial = 1.0,
    this.alertasSonoros = true,
    this.alertasVoz = false,
    this.parciaisAutomaticas = true,
    this.privacidadeInicioFim = true,
    this.gpsAltaPrecisao = true,
    this.notificacoes = true,
  });

  final String unidadeDistancia;
  final String unidadeRitmo;
  final String unidadeVelocidade;
  final String unidadePeso;
  final String formatoHora;
  final double distanciaParcial;
  final bool alertasSonoros;
  final bool alertasVoz;
  final bool parciaisAutomaticas;
  final bool privacidadeInicioFim;
  final bool gpsAltaPrecisao;
  final bool notificacoes;

  CorridaConfig copyWith({
    String? unidadeDistancia,
    String? unidadeRitmo,
    String? unidadeVelocidade,
    String? unidadePeso,
    String? formatoHora,
    double? distanciaParcial,
    bool? alertasSonoros,
    bool? alertasVoz,
    bool? parciaisAutomaticas,
    bool? privacidadeInicioFim,
    bool? gpsAltaPrecisao,
    bool? notificacoes,
  }) {
    return CorridaConfig(
      unidadeDistancia: unidadeDistancia ?? this.unidadeDistancia,
      unidadeRitmo: unidadeRitmo ?? this.unidadeRitmo,
      unidadeVelocidade: unidadeVelocidade ?? this.unidadeVelocidade,
      unidadePeso: unidadePeso ?? this.unidadePeso,
      formatoHora: formatoHora ?? this.formatoHora,
      distanciaParcial: distanciaParcial ?? this.distanciaParcial,
      alertasSonoros: alertasSonoros ?? this.alertasSonoros,
      alertasVoz: alertasVoz ?? this.alertasVoz,
      parciaisAutomaticas: parciaisAutomaticas ?? this.parciaisAutomaticas,
      privacidadeInicioFim: privacidadeInicioFim ?? this.privacidadeInicioFim,
      gpsAltaPrecisao: gpsAltaPrecisao ?? this.gpsAltaPrecisao,
      notificacoes: notificacoes ?? this.notificacoes,
    );
  }

  Map<String, Object?> toJson() => {
    'unidadeDistancia': unidadeDistancia,
    'unidadeRitmo': unidadeRitmo,
    'unidadeVelocidade': unidadeVelocidade,
    'unidadePeso': unidadePeso,
    'formatoHora': formatoHora,
    'distanciaParcial': distanciaParcial,
    'alertasSonoros': alertasSonoros,
    'alertasVoz': alertasVoz,
    'parciaisAutomaticas': parciaisAutomaticas,
    'privacidadeInicioFim': privacidadeInicioFim,
    'gpsAltaPrecisao': gpsAltaPrecisao,
    'notificacoes': notificacoes,
  };

  factory CorridaConfig.fromJson(Map<String, dynamic> json) {
    return CorridaConfig(
      unidadeDistancia: (json['unidadeDistancia'] as String?) ?? 'km',
      unidadeRitmo: (json['unidadeRitmo'] as String?) ?? 'min/km',
      unidadeVelocidade: (json['unidadeVelocidade'] as String?) ?? 'km/h',
      unidadePeso: (json['unidadePeso'] as String?) ?? 'kg',
      formatoHora: (json['formatoHora'] as String?) ?? '24h',
      distanciaParcial: (json['distanciaParcial'] as num?)?.toDouble() ?? 1.0,
      alertasSonoros: (json['alertasSonoros'] as bool?) ?? true,
      alertasVoz: (json['alertasVoz'] as bool?) ?? false,
      parciaisAutomaticas: (json['parciaisAutomaticas'] as bool?) ?? true,
      privacidadeInicioFim: (json['privacidadeInicioFim'] as bool?) ?? true,
      gpsAltaPrecisao: (json['gpsAltaPrecisao'] as bool?) ?? true,
      notificacoes: (json['notificacoes'] as bool?) ?? true,
    );
  }
}

/// Controlador global em memória das configurações de Corrida.
/// Notifica a UI e dispara a persistência no SQLite via [onPersistir].
class CorridaConfigController extends ChangeNotifier {
  CorridaConfigController._();

  static final CorridaConfigController instance = CorridaConfigController._();

  CorridaConfig _config = const CorridaConfig();
  CorridaConfig get config => _config;

  Future<void> Function(CorridaConfig novaConfig)? onPersistir;

  void carregar(CorridaConfig config) {
    _config = config;
    notifyListeners();
  }

  Future<void> atualizar(CorridaConfig novaConfig) async {
    _config = novaConfig;
    notifyListeners();
    if (onPersistir != null) {
      await onPersistir!(novaConfig);
    }
  }

  Future<void> resetar() async {
    await atualizar(const CorridaConfig());
  }
}