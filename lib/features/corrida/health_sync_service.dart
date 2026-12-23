import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

import 'corrida_registro_modelos.dart';

class ResumoSaudeSync {
  const ResumoSaudeSync({
    required this.corridasEncontradas,
    required this.distanciaTotalKm,
    required this.caloriasTotais,
    required this.fcMediaBpm,
    required this.passosTotais,
  });

  final int corridasEncontradas;
  final double distanciaTotalKm;
  final double caloriasTotais;
  final int fcMediaBpm;
  final int passosTotais;
}

class HealthSyncService {
  final Health _health = Health();

  static const List<HealthDataType> _tipos = [
    HealthDataType.WORKOUT,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.HEART_RATE,
    HealthDataType.STEPS,
  ];

  // Corridas, distância, calorias e FC podem ser lidas e escritas.
  // Passos são lidos do contador do aparelho; o Moveria não inventa nem grava passos.
  static const List<HealthDataAccess> _permissoesLeituraEEscrita = [
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ,
  ];

  Future<bool> _garantirPermissoes({bool somentePassos = false}) async {
    await _health.configure();

    final disponivel = await _health.isHealthConnectAvailable();
    if (!disponivel) {
      await _health.installHealthConnect();
      return false;
    }

    await Permission.activityRecognition.request();

    final tipos = somentePassos ? const [HealthDataType.STEPS] : _tipos;
    final permissoes = somentePassos
        ? const [HealthDataAccess.READ]
        : _permissoesLeituraEEscrita;
    bool? temPermissao = await _health.hasPermissions(
      tipos,
      permissions: permissoes,
    );

    if (temPermissao != true) {
      temPermissao = await _health.requestAuthorization(
        tipos,
        permissions: permissoes,
      );
    }

    return temPermissao == true;
  }

  /// Lê os dados dos últimos [dias] do Google Health Connect.
  Future<ResumoSaudeSync?> sincronizarUltimosDias({required int dias}) async {
    final autorizado = await _garantirPermissoes();
    if (!autorizado) return null;

    final agora = DateTime.now();
    final inicio = agora.subtract(Duration(days: dias));

    final dadosBrutos = await _health.getHealthDataFromTypes(
      startTime: inicio,
      endTime: agora,
      types: _tipos,
    );
    final dados = _health.removeDuplicates(dadosBrutos);

    var corridas = 0;
    var distanciaMetros = 0.0;
    var calorias = 0.0;
    var somaFc = 0.0;
    var qtdFc = 0;

    for (final ponto in dados) {
      switch (ponto.type) {
        case HealthDataType.WORKOUT:
          final valor = ponto.value;
          if (valor is WorkoutHealthValue &&
              valor.workoutActivityType == HealthWorkoutActivityType.RUNNING) {
            corridas++;
          }
          break;

        case HealthDataType.DISTANCE_DELTA:
          final valor = ponto.value;
          if (valor is NumericHealthValue) {
            distanciaMetros += valor.numericValue.toDouble();
          }
          break;

        case HealthDataType.TOTAL_CALORIES_BURNED:
          final valor = ponto.value;
          if (valor is NumericHealthValue) {
            calorias += valor.numericValue.toDouble();
          }
          break;

        case HealthDataType.HEART_RATE:
          final valor = ponto.value;
          if (valor is NumericHealthValue) {
            somaFc += valor.numericValue.toDouble();
            qtdFc++;
          }
          break;

        default:
          break;
      }
    }

    return ResumoSaudeSync(
      corridasEncontradas: corridas,
      distanciaTotalKm: distanciaMetros / 1000.0,
      caloriasTotais: calorias,
      fcMediaBpm: qtdFc > 0 ? (somaFc / qtdFc).round() : 0,
      passosTotais: await _health.getTotalStepsInInterval(inicio, agora),
    );
  }

  /// Lê os passos que o Android agregou durante a janela da corrida.
  /// Retorna null quando o Health Connect não está disponível ou autorizado.
  Future<int?> lerPassosNoPeriodo(DateTime inicio, DateTime fim) async {
    if (!await _garantirPermissoes(somentePassos: true)) return null;
    return _health.getTotalStepsInInterval(inicio, fim);
  }

  /// Grava uma corrida do Moveria no Google Health Connect.
  /// Retorna true se o treino foi salvo com sucesso.
  Future<bool> salvarCorridaNoHealthConnect(SessaoCorrida sessao) async {
    final autorizado = await _garantirPermissoes();
    if (!autorizado) return false;

    // Garante uma janela de tempo válida (endTime > startTime)
    final endTime = sessao.dataHora;
    final duracaoSegura = sessao.tempoTotal > Duration.zero
        ? sessao.tempoTotal
        : const Duration(minutes: 1);
    final startTime = endTime.subtract(duracaoSegura);

    final distanciaMetros = (sessao.distanciaTotalKm * 1000).round();
    final caloriasKcal = sessao.caloriasEstimadas.round();

    // 1. Grava a sessão de treino (RUNNING) com distância e calorias vinculadas
    final salvouWorkout = await _health.writeWorkoutData(
      activityType: HealthWorkoutActivityType.RUNNING,
      start: startTime,
      end: endTime,
      totalEnergyBurned: caloriasKcal > 0 ? caloriasKcal : null,
      totalDistance: distanciaMetros > 0 ? distanciaMetros : null,
      title: 'Corrida Moveria',
    );

    if (!salvouWorkout) return false;

    // 2. Grava distância e calorias como métricas individuais (útil para agregações)
    if (distanciaMetros > 0) {
      await _health.writeHealthData(
        value: distanciaMetros.toDouble(),
        type: HealthDataType.DISTANCE_DELTA,
        startTime: startTime,
        endTime: endTime,
      );
    }

    if (caloriasKcal > 0) {
      await _health.writeHealthData(
        value: caloriasKcal.toDouble(),
        type: HealthDataType.TOTAL_CALORIES_BURNED,
        startTime: startTime,
        endTime: endTime,
      );
    }

    return true;
  }

  Future<void> revogarPermissoes() async {
    await _health.configure();
    await _health.revokePermissions();
  }
}
