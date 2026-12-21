import 'ficha_treino_modelos.dart';

enum StatusTreino {
  agendado,
  emAndamento,
  concluido,
  aguardandoConclusao,
  cancelado,
  naoRealizado,
}

class SerieRealizada {
  const SerieRealizada({
    required this.cargaKg,
    required this.repeticoes,
    this.tipo,
  });

  final double cargaKg;
  final int repeticoes;
  final TipoSerie? tipo;

  double get volumeKg => cargaKg * repeticoes;
}

class ExercicioRealizado {
  const ExercicioRealizado({
    required this.nome,
    required this.series,
    this.tecnica = TecnicaExercicio.normal,
  });

  final String nome;
  final List<SerieRealizada> series;
  final TecnicaExercicio tecnica;

  double get volumeTotalKg =>
      series.fold<double>(0, (soma, s) => soma + s.volumeKg);
}

class DistribuicaoMuscular {
  const DistribuicaoMuscular({
    required this.grupo,
    required this.percentual, // 0 a 100
    required this.treinosNaSemana,
    required this.idealPercentual,
  });

  final String grupo;
  final double percentual;
  final int treinosNaSemana;
  final double idealPercentual;

  bool get abaixoDoIdeal => percentual < (idealPercentual - 6);
}

class RecordePessoal {
  const RecordePessoal({
    required this.exercicio,
    required this.cargaKg,
    required this.repeticoes,
    required this.data,
  });

  final String exercicio;
  final double cargaKg;
  final int repeticoes;
  final DateTime data;
}

class RegistroTreino {
  const RegistroTreino({
    required this.id,
    required this.nome,
    required this.grupoMuscular,
    required this.dataHora,
    required this.duracaoMinutos,
    required this.intensidade, // 1 a 10 (RPE)
    required this.volumeKg,
    required this.status,
    this.exercicios = const [],
  });

  final String id;
  final String nome;
  final String grupoMuscular;
  final DateTime dataHora;
  final int duracaoMinutos;
  final double intensidade;
  final double volumeKg;
  final StatusTreino status;
  final List<ExercicioRealizado> exercicios;
}

class ResumoTreinamentos {
  const ResumoTreinamentos({
    required this.proximoTreino,
    required this.treinoEmAndamento,
    required this.ultimoTreinoRealizado,
    required this.historicoRecente,
    required this.cancelados,
    required this.naoRealizados,
    required this.aguardandoConclusao,
    required this.programadosSemana,
    required this.tempoMedioMinutos,
    required this.intensidadeMedia,
    required this.volumeSemanalKg,
    required this.frequenciaSemanal,
    required this.diasAtivosSemana,
    required this.seriesConcluidasSemana,
    required this.seriesMetaSemana,
    required this.diasSeguidosTreinando,
    required this.distribuicaoMuscular,
  });

  final RegistroTreino? proximoTreino;
  final RegistroTreino? treinoEmAndamento;
  final RegistroTreino? ultimoTreinoRealizado;
  final List<RegistroTreino> historicoRecente;
  final int cancelados;
  final int naoRealizados;
  final int aguardandoConclusao;
  final int programadosSemana;
  final int tempoMedioMinutos;
  final double intensidadeMedia;
  final double volumeSemanalKg;
  final int frequenciaSemanal;
  final List<bool> diasAtivosSemana;

  /// Carga média por série / séries concluídas na semana
  final int seriesConcluidasSemana;
  final int seriesMetaSemana;

  /// Dias consecutivos (para cruzamento com intensidade/RPE)
  final int diasSeguidosTreinando;

  /// Distribuição percentual por grupo muscular na semana
  final List<DistribuicaoMuscular> distribuicaoMuscular;

  /// Alerta inteligente de fadiga vs. consistência
  String? get alertaFadiga {
    if (diasSeguidosTreinando >= 5 && intensidadeMedia >= 8.5) {
      return 'Ritmo muito alto — considere um dia de descanso ou treino leve.';
    }
    if (intensidadeMedia >= 9.0 && frequenciaSemanal >= 4) {
      return 'Intensidade elevada nesta semana — priorize sono e recuperação.';
    }
    return null;
  }

  /// Aviso automático de equilíbrio muscular
  String? get avisoEquilibrioMuscular {
    for (final item in distribuicaoMuscular) {
      if (item.abaixoDoIdeal) {
        return '${item.grupo} abaixo do ideal esta semana (${item.percentual.round()}%).';
      }
    }
    if (distribuicaoMuscular.length >= 2) {
      final a = distribuicaoMuscular[0];
      final b = distribuicaoMuscular[1];
      if (a.treinosNaSemana != b.treinosNaSemana) {
        return 'Você treinou ${a.grupo} ${a.treinosNaSemana}x e ${b.grupo} ${b.treinosNaSemana}x.';
      }
    }
    return null;
  }

  /// Calcula os Recordes Pessoais (RPs) automaticamente a partir do histórico
  static List<RecordePessoal> calcularRecordesAutomaticos(
    List<RegistroTreino> historico,
  ) {
    final Map<String, RecordePessoal> melhores = {};

    for (final treino in historico) {
      if (treino.status != StatusTreino.concluido) continue;
      for (final ex in treino.exercicios) {
        for (final serie in ex.series) {
          if (serie.cargaKg <= 0) continue;
          final atual = melhores[ex.nome];
          final ehMelhor =
              atual == null ||
              serie.cargaKg > atual.cargaKg ||
              (serie.cargaKg == atual.cargaKg &&
                  serie.repeticoes > atual.repeticoes);

          if (ehMelhor) {
            melhores[ex.nome] = RecordePessoal(
              exercicio: ex.nome,
              cargaKg: serie.cargaKg,
              repeticoes: serie.repeticoes,
              data: treino.dataHora,
            );
          }
        }
      }
    }

    final lista = melhores.values.toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  factory ResumoTreinamentos.vazio() => const ResumoTreinamentos(
    proximoTreino: null,
    treinoEmAndamento: null,
    ultimoTreinoRealizado: null,
    historicoRecente: [],
    cancelados: 0,
    naoRealizados: 0,
    aguardandoConclusao: 0,
    programadosSemana: 0,
    tempoMedioMinutos: 0,
    intensidadeMedia: 0,
    volumeSemanalKg: 0,
    frequenciaSemanal: 0,
    diasAtivosSemana: [],
    seriesConcluidasSemana: 0,
    seriesMetaSemana: 0,
    diasSeguidosTreinando: 0,
    distribuicaoMuscular: [],
  );
}
