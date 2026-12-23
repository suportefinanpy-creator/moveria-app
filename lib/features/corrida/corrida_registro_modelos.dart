import 'package:latlong2/latlong.dart';

/// Os 6 modos reais de corrida do Moveria, cada um com comportamento próprio.
enum TipoCorrida {
  continua('Corrida contínua'),
  intervalado('Intervalado / Tiros'),
  ritmoAlvo('Ritmo alvo (Pace)'),
  subida('Subida / Trilha'),
  esteira('Esteira (Indoor)'),
  competitiva('Prova / Simulado');

  const TipoCorrida(this.rotulo);
  final String rotulo;
}

extension TipoCorridaExt on TipoCorrida {
  bool get usaGps => this != TipoCorrida.esteira;

  bool get pausaAutomaticaPadrao =>
      this == TipoCorrida.continua || this == TipoCorrida.subida;

  bool get usaElevacao => this == TipoCorrida.subida;

  bool get usaRepeticoes => this == TipoCorrida.intervalado;

  bool get usaRitmoAlvo =>
      this == TipoCorrida.ritmoAlvo || this == TipoCorrida.competitiva;

  double get fatorCalorias {
    switch (this) {
      case TipoCorrida.subida:
        return 75.0;
      case TipoCorrida.intervalado:
        return 72.0;
      case TipoCorrida.competitiva:
        return 70.0;
      case TipoCorrida.ritmoAlvo:
        return 68.0;
      case TipoCorrida.esteira:
        return 62.0;
      case TipoCorrida.continua:
        return 65.0;
    }
  }

  String get rotuloVolta {
    switch (this) {
      case TipoCorrida.intervalado:
        return 'Marcar tiro';
      case TipoCorrida.subida:
        return 'Marcar subida';
      case TipoCorrida.esteira:
        return 'Adicionar 1 km';
      case TipoCorrida.competitiva:
        return 'Marcar split';
      case TipoCorrida.continua:
      case TipoCorrida.ritmoAlvo:
        return 'Marcar volta';
    }
  }

  String get orientacao {
    switch (this) {
      case TipoCorrida.continua:
        return 'Alerta automático de hidratação a cada 25 min e pausa automática ativada.';
      case TipoCorrida.intervalado:
        return 'Cronômetro regressivo FORTE ↔ RECUPERAÇÃO com troca automática de bloco.';
      case TipoCorrida.ritmoAlvo:
        return 'Comparativo em tempo real contra o seu pace alvo configurado.';
      case TipoCorrida.subida:
        return 'Mede inclinação atual (%), ganho (+), perda (-) e altitude.';
      case TipoCorrida.esteira:
        return 'GPS desligado. Ajuste a velocidade (km/h) para somar a distância sozinho.';
      case TipoCorrida.competitiva:
        return 'Coelho virtual (Ghost Pacer) mostrando vantagem/atraso e projeção final.';
    }
  }
}

enum TipoPontoMapa {
  interesse('Ponto de interesse'),
  hidratacao('Hidratação');

  const TipoPontoMapa(this.rotulo);
  final String rotulo;
}

class PontoRota {
  const PontoRota({
    required this.coordenada,
    required this.altitudeM,
    required this.velocidadeMs,
    required this.timestamp,
    this.fcBpm,
    this.cadenciaSpm,
  });

  final LatLng coordenada;
  final double altitudeM;
  final double velocidadeMs;
  final DateTime timestamp;
  final int? fcBpm;
  final int? cadenciaSpm;
}

class PontoInteresse {
  const PontoInteresse({
    required this.id,
    required this.tipo,
    required this.coordenada,
    required this.descricao,
    required this.criadoEm,
  });

  final String id;
  final TipoPontoMapa tipo;
  final LatLng coordenada;
  final String descricao;
  final DateTime criadoEm;
}

class ParcialCorrida {
  const ParcialCorrida({
    required this.indice,
    required this.unidade, // 'km', 'mi', 'volta', 'tiro' ou 'rec'
    required this.tempoParcial,
    required this.tempoTotal,
    required this.distanciaKm,
  });

  final int indice;
  final String unidade;
  final Duration tempoParcial;
  final Duration tempoTotal;
  final double distanciaKm;

  int get ritmoSegPorKm {
    if (distanciaKm <= 0) return 0;
    return (tempoParcial.inSeconds / distanciaKm).round();
  }
}

class SessaoCorrida {
  const SessaoCorrida({
    required this.id,
    required this.tipo,
    required this.dataHora,
    required this.tempoTotal,
    required this.distanciaTotalKm,
    required this.elevacaoAcumuladaM,
    required this.caloriasEstimadas,
    required this.pontos,
    required this.parciaisKm,
    required this.parciaisMilha,
    required this.voltasManuais,
    required this.pontosInteresse,
    required this.ocultarInicioEFim,
    this.fcMediaBpm,
    this.cadenciaMediaSpm,
    this.passos,
    this.distanciaPlanejadaKm,
    this.pausaAutomaticaDetectada = false,
  });

  final String id;
  final TipoCorrida tipo;
  final DateTime dataHora;
  final Duration tempoTotal;
  final double distanciaTotalKm;
  final double elevacaoAcumuladaM;
  final int caloriasEstimadas;
  final List<PontoRota> pontos;
  final List<ParcialCorrida> parciaisKm;
  final List<ParcialCorrida> parciaisMilha;
  final List<ParcialCorrida> voltasManuais;
  final List<PontoInteresse> pontosInteresse;
  final bool ocultarInicioEFim;
  final int? fcMediaBpm;
  final int? cadenciaMediaSpm;
  final int? passos;
  final double? distanciaPlanejadaKm;
  final bool pausaAutomaticaDetectada;

  SessaoCorrida copyWith({int? passos, int? cadenciaMediaSpm}) => SessaoCorrida(
    id: id,
    tipo: tipo,
    dataHora: dataHora,
    tempoTotal: tempoTotal,
    distanciaTotalKm: distanciaTotalKm,
    elevacaoAcumuladaM: elevacaoAcumuladaM,
    caloriasEstimadas: caloriasEstimadas,
    pontos: pontos,
    parciaisKm: parciaisKm,
    parciaisMilha: parciaisMilha,
    voltasManuais: voltasManuais,
    pontosInteresse: pontosInteresse,
    ocultarInicioEFim: ocultarInicioEFim,
    fcMediaBpm: fcMediaBpm,
    cadenciaMediaSpm: cadenciaMediaSpm ?? this.cadenciaMediaSpm,
    passos: passos ?? this.passos,
    distanciaPlanejadaKm: distanciaPlanejadaKm,
    pausaAutomaticaDetectada: pausaAutomaticaDetectada,
  );

  int get ritmoMedioSegPorKm {
    if (distanciaTotalKm <= 0) return 0;
    return (tempoTotal.inSeconds / distanciaTotalKm).round();
  }

  double get velocidadeMediaKmh {
    final horas = tempoTotal.inSeconds / 3600.0;
    if (horas <= 0) return 0;
    return distanciaTotalKm / horas;
  }

  /// Retorna o trajeto com ou sem os ~200m iniciais e finais por privacidade
  List<LatLng> get trajetoVisivel {
    final coords = pontos.map((p) => p.coordenada).toList();
    if (!ocultarInicioEFim || coords.length <= 10) return coords;
    final corte = (coords.length * 0.1).round().clamp(1, 15);
    if (coords.length <= corte * 2 + 2) return coords;
    return coords.sublist(corte, coords.length - corte);
  }
}
