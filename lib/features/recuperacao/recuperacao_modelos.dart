class RegistroBemEstar {
  const RegistroBemEstar({
    required this.id,
    required this.data,
    required this.qualidadeSono, // 1 a 5
    required this.horasDormidas,
    required this.nivelFadiga, // 1 (baixa) a 5 (alta)
    required this.nivelEstresse, // 1 (baixo) a 5 (alto)
    required this.disposicaoFisica, // 1 a 5
    required this.recuperacaoMuscular, // 1 a 5
    required this.dorMuscular, // 1 (nenhuma) a 5 (intensa)
    this.fcRepousoBpm, // opcional
    this.hrvMs, // opcional
    this.observacao = '',
  });

  final String id;
  final DateTime data;
  final int qualidadeSono;
  final double horasDormidas;
  final int nivelFadiga;
  final int nivelEstresse;
  final int disposicaoFisica;
  final int recuperacaoMuscular;
  final int dorMuscular;
  final int? fcRepousoBpm;
  final int? hrvMs;
  final String observacao;

  /// Score geral de recuperação (0 a 100%)
  int get scoreRecuperacao {
    final sonoPts = (qualidadeSono / 5) * 20;
    final horasPts = ((horasDormidas / 8.0).clamp(0.0, 1.0)) * 15;
    final disposicaoPts = (disposicaoFisica / 5) * 15;
    final muscularPts = (recuperacaoMuscular / 5) * 20;
    // Fadiga, estresse e dor são inversos (quanto maior, menor o score)
    final fadigaPts = ((6 - nivelFadiga) / 5) * 12;
    final estressePts = ((6 - nivelEstresse) / 5) * 8;
    final dorPts = ((6 - dorMuscular) / 5) * 10;

    return (sonoPts +
            horasPts +
            disposicaoPts +
            muscularPts +
            fadigaPts +
            estressePts +
            dorPts)
        .round()
        .clamp(0, 100);
  }

  String get classificacao => switch (scoreRecuperacao) {
        >= 75 => 'Pronto para treinar',
        >= 55 => 'Recuperação moderada',
        _ => 'Recuperação insuficiente',
      };
}

class ResumoRecuperacao {
  const ResumoRecuperacao({
    required this.diasConsecutivosTreino,
    required this.descansosNaSemana,
    required this.historico,
  });

  final int diasConsecutivosTreino;
  final int descansosNaSemana;
  final List<RegistroBemEstar> historico;

  RegistroBemEstar? get registroHoje =>
      historico.isNotEmpty ? historico.first : null;

  /// 15. Alertas automáticos de recuperação insuficiente
  List<String> get alertas {
    final lista = <String>[];
    final hoje = registroHoje;
    if (hoje != null) {
      if (hoje.scoreRecuperacao < 55) {
        lista.add(
          'Score de recuperação baixo (${hoje.scoreRecuperacao}%). Considere um treino regenerativo ou descanso hoje.',
        );
      }
      if (hoje.horasDormidas < 6.0) {
        lista.add(
          'Apenas ${hoje.horasDormidas.toStringAsFixed(1)}h de sono registradas. A falta de sono aumenta o risco de lesão.',
        );
      }
      if (hoje.dorMuscular >= 4) {
        lista.add(
          'Dor muscular elevada (${hoje.dorMuscular}/5). Evite sobrecarga no mesmo grupo muscular hoje.',
        );
      }
    }
    if (diasConsecutivosTreino >= 5) {
      lista.add(
        '$diasConsecutivosTreino dias consecutivos de treino. Programe um dia de descanso ativo.',
      );
    }
    return lista;
  }

  factory ResumoRecuperacao.vazio() => const ResumoRecuperacao(
        diasConsecutivosTreino: 0,
        descansosNaSemana: 0,
        historico: [],
      );
}