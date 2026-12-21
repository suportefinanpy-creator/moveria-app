class PontoGrafico {
  const PontoGrafico({
    required this.rotulo,
    required this.valor,
    this.destaque = false,
  });

  final String rotulo;
  final double valor;
  final bool destaque;
}

class DetalheIndicador {
  const DetalheIndicador({
    required this.titulo,
    required this.subtitulo,
    required this.valorPrincipal,
    required this.unidade,
    required this.pontos,
    this.metaReferencia,
    this.exibirTotal = true,
  });

  final String titulo;
  final String subtitulo;
  final String valorPrincipal;
  final String unidade;
  final List<PontoGrafico> pontos;
  final double? metaReferencia;
  final bool exibirTotal;

  double get soma => pontos.fold<double>(0.0, (acc, p) => acc + p.valor);

  double get media => pontos.isEmpty ? 0.0 : soma / pontos.length;

  double get maior {
    if (pontos.isEmpty) return 0.0;
    var maxVal = pontos.first.valor;
    for (final p in pontos) {
      if (p.valor > maxVal) maxVal = p.valor;
    }
    return maxVal;
  }

  double get menor {
    if (pontos.isEmpty) return 0.0;
    var minVal = pontos.first.valor;
    for (final p in pontos) {
      if (p.valor < minVal) minVal = p.valor;
    }
    return minVal;
  }

  double get maxEscala {
    if (pontos.isEmpty) return metaReferencia ?? 1.0;
    final meta = metaReferencia ?? 0.0;
    final topo = meta > maior ? meta : maior;
    return topo <= 0.0 ? 1.0 : topo;
  }

  static String formatarNumero(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1).replaceAll('.', ',');
  }
}

class ResumoPainel {
  const ResumoPainel({
    required this.treinosNoMes,
    required this.horasAtividade,
    required this.caloriasGastas,
    required this.distanciaKm,
    required this.treinosConcluidosSemana,
    required this.treinosPendentes,
    required this.taxaFrequenciaPercent,
    required this.sequenciaDias,
    required this.cumprimentoMetasPercent,
    required this.evolucaoDesempenhoPercent,
    required this.recordesPessoais,
    required this.tempoMedioMinutos,
    required this.volumeTotalKg,
    required this.diasDescanso,
    required this.proximoObjetivo,
  });

  final int treinosNoMes;
  final double horasAtividade;
  final double? caloriasGastas;
  final double distanciaKm;
  final int treinosConcluidosSemana;
  final int treinosPendentes;
  final double taxaFrequenciaPercent;
  final int sequenciaDias;
  final double cumprimentoMetasPercent;
  final double evolucaoDesempenhoPercent;
  final int recordesPessoais;
  final int tempoMedioMinutos;
  final double volumeTotalKg;
  final int diasDescanso;
  final String proximoObjetivo;

  factory ResumoPainel.vazio() => const ResumoPainel(
        treinosNoMes: 0,
        horasAtividade: 0.0,
        caloriasGastas: 0.0,
        distanciaKm: 0.0,
        treinosConcluidosSemana: 0,
        treinosPendentes: 0,
        taxaFrequenciaPercent: 0.0,
        sequenciaDias: 0,
        cumprimentoMetasPercent: 0.0,
        evolucaoDesempenhoPercent: 0.0,
        recordesPessoais: 0,
        tempoMedioMinutos: 0,
        volumeTotalKg: 0.0,
        diasDescanso: 0,
        proximoObjetivo: 'Registre sua primeira atividade',
      );
}