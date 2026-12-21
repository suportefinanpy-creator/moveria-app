import 'package:latlong2/latlong.dart';

/// 2.3 — Os 18 tipos de corrida suportados pelo Moveria
enum TipoCorrida {
  leve('Corrida leve'),
  regenerativa('Corrida regenerativa'),
  continua('Corrida contínua'),
  longa('Corrida longa'),
  recuperacao('Corrida de recuperação'),
  intervalado('Treino intervalado'),
  tiro('Treino de tiro'),
  fartlek('Fartlek'),
  tempoRun('Tempo run'),
  progressivo('Treino progressivo'),
  ritmo('Treino de ritmo'),
  subida('Treino em subida'),
  trilha('Corrida em trilha'),
  esteira('Corrida na esteira'),
  velocidade('Corrida de velocidade'),
  simulado('Simulado de competição'),
  preparacao('Corrida de preparação'),
  competitiva('Corrida competitiva');

  const TipoCorrida(this.rotulo);
  final String rotulo;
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
    required this.unidade, // 'km', 'mi' ou 'volta'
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
  final double? distanciaPlanejadaKm;
  final bool pausaAutomaticaDetectada;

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