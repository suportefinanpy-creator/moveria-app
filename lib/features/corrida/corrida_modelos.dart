class PontoSerie {
  const PontoSerie(this.rotulo, this.valor, {this.valorComparativo});

  final String rotulo;
  final double valor;
  final double? valorComparativo;
}

class DistribuicaoItem {
  const DistribuicaoItem(this.rotulo, this.percentual, this.corHex);

  final String rotulo;
  final double percentual;
  final int corHex;
}

class RecordeCorrida {
  const RecordeCorrida({
    required this.prova,
    required this.tempo,
    required this.ritmo,
    required this.data,
  });

  final String prova;
  final String tempo;
  final String ritmo;
  final DateTime data;
}

class AlertaCorrida {
  const AlertaCorrida({
    required this.titulo,
    required this.mensagem,
    this.critico = false,
  });

  final String titulo;
  final String mensagem;
  final bool critico;
}

class ResumoDashboardCorrida {
  const ResumoDashboardCorrida({
    // 1.1 Indicadores principais (1 a 20)
    required this.kmMes,
    required this.kmSemana,
    required this.kmAno,
    required this.totalCorridas,
    required this.tempoTotalMin,
    required this.ritmoMedioSegPorKm,
    required this.melhorRitmoSegPorKm,
    required this.maiorDistanciaKm,
    required this.maiorDuracaoMin,
    required this.mediaKmPorTreino,
    required this.mediaTreinosPorSemana,
    required this.caloriasTotaisMes,
    required this.fcMediaBpm,
    required this.fcMaxBpm,
    required this.velocidadeMediaKmh,
    required this.elevacaoPositivaM,
    required this.diasAtivosMes,
    required this.sequenciaMetas,
    required this.percentualPlanejamento,
    required this.recordesRecentes,

    // 1.2 Gráficos do dashboard (1 a 15)
    required this.kmPorDia,
    required this.kmPorSemana,
    required this.kmPorMes,
    required this.evolucaoRitmo,
    required this.evolucaoVelocidade,
    required this.evolucaoFc,
    required this.evolucaoVolume,
    required this.evolucaoDistanciaMax,
    required this.evolucaoTempo,
    required this.comparativoSemanas,
    required this.comparativoMeses,
    required this.comparativoAnos,
    required this.distribuicaoTiposTreino,
    required this.distribuicaoZonasFc,
    required this.evolucaoCarga,

    // 1.3 Informações rápidas (1 a 10)
    required this.proximoTreinoTitulo,
    required this.proximoTreinoSubtitulo,
    required this.ultimaCorridaTitulo,
    required this.ultimaCorridaSubtitulo,
    required this.metaSemanalKm,
    required this.metaMensalKm,
    required this.proximaProvaNome,
    required this.diasParaProximaProva,
    required this.progressoProximaProva,
    required this.proximoRecordeAlvo,
    required this.alertas,
    required this.sugestaoRecuperacao,
    required this.resumoSemanaTexto,
  });

  // 1.1 Indicadores
  final double kmMes;
  final double kmSemana;
  final double kmAno;
  final int totalCorridas;
  final int tempoTotalMin;
  final int ritmoMedioSegPorKm;
  final int melhorRitmoSegPorKm;
  final double maiorDistanciaKm;
  final int maiorDuracaoMin;
  final double mediaKmPorTreino;
  final double mediaTreinosPorSemana;
  final int caloriasTotaisMes;
  final int fcMediaBpm;
  final int fcMaxBpm;
  final double velocidadeMediaKmh;
  final int elevacaoPositivaM;
  final int diasAtivosMes;
  final int sequenciaMetas;
  final double percentualPlanejamento;
  final List<RecordeCorrida> recordesRecentes;

  // 1.2 Gráficos
  final List<PontoSerie> kmPorDia;
  final List<PontoSerie> kmPorSemana;
  final List<PontoSerie> kmPorMes;
  final List<PontoSerie> evolucaoRitmo;
  final List<PontoSerie> evolucaoVelocidade;
  final List<PontoSerie> evolucaoFc;
  final List<PontoSerie> evolucaoVolume;
  final List<PontoSerie> evolucaoDistanciaMax;
  final List<PontoSerie> evolucaoTempo;
  final List<PontoSerie> comparativoSemanas;
  final List<PontoSerie> comparativoMeses;
  final List<PontoSerie> comparativoAnos;
  final List<DistribuicaoItem> distribuicaoTiposTreino;
  final List<DistribuicaoItem> distribuicaoZonasFc;
  final List<PontoSerie> evolucaoCarga;

  // 1.3 Informações rápidas
  final String proximoTreinoTitulo;
  final String proximoTreinoSubtitulo;
  final String ultimaCorridaTitulo;
  final String ultimaCorridaSubtitulo;
  final double metaSemanalKm;
  final double metaMensalKm;
  final String proximaProvaNome;
  final int diasParaProximaProva;
  final double progressoProximaProva;
  final String proximoRecordeAlvo;
  final List<AlertaCorrida> alertas;
  final String sugestaoRecuperacao;
  final String resumoSemanaTexto;

  static String formatarRitmo(int segundosPorKm) {
    final min = segundosPorKm ~/ 60;
    final seg = (segundosPorKm % 60).toString().padLeft(2, '0');
    return '$min:$seg /km';
  }

  static String formatarTempoTotal(int minutos) {
    final h = minutos ~/ 60;
    final m = minutos % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  factory ResumoDashboardCorrida.vazio() {
    return const ResumoDashboardCorrida(
      kmMes: 0,
      kmSemana: 0,
      kmAno: 0,
      totalCorridas: 0,
      tempoTotalMin: 0,
      ritmoMedioSegPorKm: 0,
      melhorRitmoSegPorKm: 0,
      maiorDistanciaKm: 0,
      maiorDuracaoMin: 0,
      mediaKmPorTreino: 0,
      mediaTreinosPorSemana: 0,
      caloriasTotaisMes: 0,
      fcMediaBpm: 0,
      fcMaxBpm: 0,
      velocidadeMediaKmh: 0,
      elevacaoPositivaM: 0,
      diasAtivosMes: 0,
      sequenciaMetas: 0,
      percentualPlanejamento: 0,
      recordesRecentes: [],
      kmPorDia: [],
      kmPorSemana: [],
      kmPorMes: [],
      evolucaoRitmo: [],
      evolucaoVelocidade: [],
      evolucaoFc: [],
      evolucaoVolume: [],
      evolucaoDistanciaMax: [],
      evolucaoTempo: [],
      comparativoSemanas: [],
      comparativoMeses: [],
      comparativoAnos: [],
      distribuicaoTiposTreino: [],
      distribuicaoZonasFc: [],
      evolucaoCarga: [],
      proximoTreinoTitulo: 'Nenhum treino agendado',
      proximoTreinoSubtitulo: 'Toque em Iniciar para registrar sua corrida',
      ultimaCorridaTitulo: 'Nenhuma corrida registrada',
      ultimaCorridaSubtitulo: '—',
      metaSemanalKm: 0,
      metaMensalKm: 0,
      proximaProvaNome: 'Nenhuma prova cadastrada',
      diasParaProximaProva: 0,
      progressoProximaProva: 0,
      proximoRecordeAlvo: 'Registre sua primeira corrida',
      alertas: [],
      sugestaoRecuperacao: 'Sem alertas no momento.',
      resumoSemanaTexto:
          'Inicie sua primeira corrida para começar a acompanhar seus dados reais.',
    );
  }
}