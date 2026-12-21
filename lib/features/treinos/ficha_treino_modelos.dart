enum TipoSerie {
  aquecimento,
  trabalho,
  falha,
  dropSet,
}

enum TecnicaExercicio {
  normal,
  biset,
  dropSet,
  restPause,
  piramide,
}

class SerieFicha {
  SerieFicha({
    required this.cargaKg,
    required this.repeticoes,
    this.tipo = TipoSerie.trabalho,
  });

  double cargaKg;
  int repeticoes;
  TipoSerie tipo;

  String get rotuloTipo => switch (tipo) {
        TipoSerie.aquecimento => 'Aquec.',
        TipoSerie.trabalho => 'Trabalho',
        TipoSerie.falha => 'Falha',
        TipoSerie.dropSet => 'Drop-set',
      };
}

class ExercicioFicha {
  ExercicioFicha({
    required this.id,
    required this.nome,
    required this.grupoMuscular,
    required this.equipamento,
    required this.descansoSegundos,
    this.tecnica = TecnicaExercicio.normal,
    this.observacoes = '',
    required this.series,
  });

  final String id;
  String nome;
  String grupoMuscular;
  String equipamento;
  int descansoSegundos;
  TecnicaExercicio tecnica;
  String observacoes;
  List<SerieFicha> series;

  String get rotuloTecnica => switch (tecnica) {
        TecnicaExercicio.normal => 'Normal',
        TecnicaExercicio.biset => 'Bi-set',
        TecnicaExercicio.dropSet => 'Drop-set',
        TecnicaExercicio.restPause => 'Rest-pause',
        TecnicaExercicio.piramide => 'Pirâmide',
      };

  double get volumeEstimadoKg => series.fold<double>(
        0,
        (acc, s) => acc + (s.cargaKg * s.repeticoes),
      );
}

class FichaTreino {
  const FichaTreino({
    required this.id,
    required this.nome,
    required this.grupoPrincipal,
    required this.diasSemana,
    required this.duracaoEstimadaMin,
    required this.intensidadeAlvo,
    required this.observacoes,
    required this.exercicios,
  });

  final String id;
  final String nome;
  final String grupoPrincipal;
  final List<int> diasSemana; // 0 = Seg ... 6 = Dom
  final int duracaoEstimadaMin;
  final double intensidadeAlvo; // 1 a 10 (RPE)
  final String observacoes;
  final List<ExercicioFicha> exercicios;

  int get totalSeries =>
      exercicios.fold<int>(0, (acc, ex) => acc + ex.series.length);

  double get volumeEstimadoKg =>
      exercicios.fold<double>(0, (acc, ex) => acc + ex.volumeEstimadoKg);
}