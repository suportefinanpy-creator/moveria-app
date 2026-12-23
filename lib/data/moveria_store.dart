import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../features/corrida/corrida_registro_modelos.dart';
import '../features/recuperacao/recuperacao_modelos.dart';
import '../features/treinos/ficha_treino_modelos.dart';
import '../features/treinos/treinos_modelos.dart';

/// Armazenamento privado e local do Moveria. Nenhum dado é enviado à rede.
class MoveriaStore {
  MoveriaStore._();

  static final MoveriaStore instance = MoveriaStore._();
  static final ValueNotifier<int> revision = ValueNotifier(0);
  static Database? _database;

  Future<void> initialize() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    await _db;
  }

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final path = kIsWeb
        ? 'moveria.db'
        : '${await getDatabasesPath()}/moveria.db';
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE registros (
          id TEXT NOT NULL,
          tipo TEXT NOT NULL,
          data INTEGER NOT NULL,
          dados TEXT NOT NULL,
          PRIMARY KEY (tipo, id)
        )
      '''),
    );
    return _database!;
  }

  Future<void> _salvar(
    String tipo,
    String id,
    DateTime data,
    Map<String, Object?> dados,
  ) async {
    await (await _db).insert('registros', {
      'id': id,
      'tipo': tipo,
      'data': data.millisecondsSinceEpoch,
      'dados': jsonEncode(dados),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    revision.value++;
  }

  Future<List<Map<String, Object?>>> _listar(String tipo) async {
    final rows = await (await _db).query(
      'registros',
      where: 'tipo = ?',
      whereArgs: [tipo],
      orderBy: 'data DESC',
    );
    return rows
        .map(
          (row) => jsonDecode(row['dados']! as String) as Map<String, Object?>,
        )
        .toList();
  }

  Future<void> _excluir(String tipo, String id) async {
    await (await _db).delete(
      'registros',
      where: 'tipo = ? AND id = ?',
      whereArgs: [tipo, id],
    );
    revision.value++;
  }

  Future<void> salvarCorrida(SessaoCorrida corrida) =>
      _salvar('corrida', corrida.id, corrida.dataHora, {
        'id': corrida.id,
        'tipo': corrida.tipo.name,
        'dataHora': corrida.dataHora.toIso8601String(),
        'tempoSegundos': corrida.tempoTotal.inSeconds,
        'distanciaKm': corrida.distanciaTotalKm,
        'elevacaoM': corrida.elevacaoAcumuladaM,
        'calorias': corrida.caloriasEstimadas,
        'ocultarInicioEFim': corrida.ocultarInicioEFim,
        'fcMediaBpm': corrida.fcMediaBpm,
        'cadenciaMediaSpm': corrida.cadenciaMediaSpm,
        'passos': corrida.passos,
        'distanciaPlanejadaKm': corrida.distanciaPlanejadaKm,
        'pausaAutomaticaDetectada': corrida.pausaAutomaticaDetectada,
        'pontos': corrida.pontos
            .map(
              (p) => {
                'lat': p.coordenada.latitude,
                'lon': p.coordenada.longitude,
                'altitudeM': p.altitudeM,
                'velocidadeMs': p.velocidadeMs,
                'timestamp': p.timestamp.toIso8601String(),
                'fcBpm': p.fcBpm,
                'cadenciaSpm': p.cadenciaSpm,
              },
            )
            .toList(),
        'parciaisKm': corrida.parciaisKm.map(_parcialParaJson).toList(),
        'parciaisMilha': corrida.parciaisMilha.map(_parcialParaJson).toList(),
        'voltasManuais': corrida.voltasManuais.map(_parcialParaJson).toList(),
        'pontosInteresse': corrida.pontosInteresse
            .map(
              (p) => {
                'id': p.id,
                'tipo': p.tipo.name,
                'lat': p.coordenada.latitude,
                'lon': p.coordenada.longitude,
                'descricao': p.descricao,
                'criadoEm': p.criadoEm.toIso8601String(),
              },
            )
            .toList(),
      });

  Future<List<SessaoCorrida>> listarCorridas() async =>
      (await _listar('corrida')).map(_corridaDoJson).toList();
  Future<void> excluirCorrida(String id) => _excluir('corrida', id);

  Future<void> salvarTreino(RegistroTreino treino) =>
      _salvar('treino', treino.id, treino.dataHora, {
        'id': treino.id,
        'nome': treino.nome,
        'grupoMuscular': treino.grupoMuscular,
        'dataHora': treino.dataHora.toIso8601String(),
        'duracaoMinutos': treino.duracaoMinutos,
        'intensidade': treino.intensidade,
        'volumeKg': treino.volumeKg,
        'status': treino.status.name,
        'exercicios': treino.exercicios
            .map(
              (e) => {
                'nome': e.nome,
                'tecnica': e.tecnica.name,
                'series': e.series
                    .map(
                      (s) => {
                        'cargaKg': s.cargaKg,
                        'repeticoes': s.repeticoes,
                        'tipo': s.tipo?.name,
                      },
                    )
                    .toList(),
              },
            )
            .toList(),
      });

  Future<List<RegistroTreino>> listarTreinos() async =>
      (await _listar('treino')).map(_treinoDoJson).toList();
  Future<void> excluirTreino(String id) => _excluir('treino', id);

  Future<void> salvarFicha(FichaTreino ficha) =>
      _salvar('ficha', ficha.id, DateTime.now(), {
        'id': ficha.id,
        'nome': ficha.nome,
        'grupoPrincipal': ficha.grupoPrincipal,
        'diasSemana': ficha.diasSemana,
        'duracaoEstimadaMin': ficha.duracaoEstimadaMin,
        'intensidadeAlvo': ficha.intensidadeAlvo,
        'observacoes': ficha.observacoes,
        'exercicios': ficha.exercicios
            .map(
              (exercicio) => {
                'id': exercicio.id,
                'nome': exercicio.nome,
                'grupoMuscular': exercicio.grupoMuscular,
                'equipamento': exercicio.equipamento,
                'descansoSegundos': exercicio.descansoSegundos,
                'tecnica': exercicio.tecnica.name,
                'observacoes': exercicio.observacoes,
                'series': exercicio.series
                    .map(
                      (serie) => {
                        'cargaKg': serie.cargaKg,
                        'repeticoes': serie.repeticoes,
                        'tipo': serie.tipo.name,
                      },
                    )
                    .toList(),
              },
            )
            .toList(),
      });

  Future<List<FichaTreino>> listarFichas() async =>
      (await _listar('ficha')).map(_fichaDoJson).toList();

  Future<void> excluirFicha(String id) => _excluir('ficha', id);

  Future<void> salvarCheckIn(RegistroBemEstar item) =>
      _salvar('checkin', item.id, item.data, {
        'id': item.id,
        'data': item.data.toIso8601String(),
        'qualidadeSono': item.qualidadeSono,
        'horasDormidas': item.horasDormidas,
        'nivelFadiga': item.nivelFadiga,
        'nivelEstresse': item.nivelEstresse,
        'disposicaoFisica': item.disposicaoFisica,
        'recuperacaoMuscular': item.recuperacaoMuscular,
        'dorMuscular': item.dorMuscular,
        'fcRepousoBpm': item.fcRepousoBpm,
        'hrvMs': item.hrvMs,
        'observacao': item.observacao,
      });

  Future<List<RegistroBemEstar>> listarCheckIns() async =>
      (await _listar('checkin')).map(_checkInDoJson).toList();
  Future<void> excluirCheckIn(String id) => _excluir('checkin', id);

  Future<Map<String, Object?>?> carregarPerfil() async {
    final perfis = await _listar('perfil');
    return perfis.isEmpty ? null : perfis.first;
  }

  Future<void> salvarPerfil(Map<String, Object?> perfil) =>
      _salvar('perfil', 'principal', DateTime.now(), perfil);

  Future<void> salvarEstadoRecuperacao({
    required int diasConsecutivos,
    required int descansosNaSemana,
  }) => _salvar('recuperacao_estado', 'atual', DateTime.now(), {
    'diasConsecutivos': diasConsecutivos,
    'descansosNaSemana': descansosNaSemana,
  });

  Future<Map<String, int>?> carregarEstadoRecuperacao() async {
    final rows = await _listar('recuperacao_estado');
    if (rows.isEmpty) return null;
    return {
      'diasConsecutivos': rows.first['diasConsecutivos'] as int,
      'descansosNaSemana': rows.first['descansosNaSemana'] as int,
    };
  }

  static Map<String, Object?> _parcialParaJson(ParcialCorrida p) => {
    'indice': p.indice,
    'unidade': p.unidade,
    'tempoParcial': p.tempoParcial.inSeconds,
    'tempoTotal': p.tempoTotal.inSeconds,
    'distanciaKm': p.distanciaKm,
  };

  static ParcialCorrida _parcialDoJson(Map<String, dynamic> m) =>
      ParcialCorrida(
        indice: m['indice'] as int,
        unidade: m['unidade'] as String,
        tempoParcial: Duration(seconds: m['tempoParcial'] as int),
        tempoTotal: Duration(seconds: m['tempoTotal'] as int),
        distanciaKm: (m['distanciaKm'] as num).toDouble(),
      );

  static SessaoCorrida _corridaDoJson(Map<String, Object?> raw) {
    final m = Map<String, dynamic>.from(raw);
    return SessaoCorrida(
      id: m['id'] as String,
      tipo: TipoCorrida.values.byName(m['tipo'] as String),
      dataHora: DateTime.parse(m['dataHora'] as String),
      tempoTotal: Duration(seconds: m['tempoSegundos'] as int),
      distanciaTotalKm: (m['distanciaKm'] as num).toDouble(),
      elevacaoAcumuladaM: (m['elevacaoM'] as num).toDouble(),
      caloriasEstimadas: m['calorias'] as int,
      ocultarInicioEFim: m['ocultarInicioEFim'] as bool,
      fcMediaBpm: m['fcMediaBpm'] as int?,
      cadenciaMediaSpm: m['cadenciaMediaSpm'] as int?,
      passos: m['passos'] as int?,
      distanciaPlanejadaKm: (m['distanciaPlanejadaKm'] as num?)?.toDouble(),
      pausaAutomaticaDetectada: m['pausaAutomaticaDetectada'] as bool,
      pontos: (m['pontos'] as List<dynamic>).map((v) {
        final p = Map<String, dynamic>.from(v as Map);
        return PontoRota(
          coordenada: LatLng(
            (p['lat'] as num).toDouble(),
            (p['lon'] as num).toDouble(),
          ),
          altitudeM: (p['altitudeM'] as num).toDouble(),
          velocidadeMs: (p['velocidadeMs'] as num).toDouble(),
          timestamp: DateTime.parse(p['timestamp'] as String),
          fcBpm: p['fcBpm'] as int?,
          cadenciaSpm: p['cadenciaSpm'] as int?,
        );
      }).toList(),
      parciaisKm: (m['parciaisKm'] as List<dynamic>)
          .map((v) => _parcialDoJson(Map<String, dynamic>.from(v as Map)))
          .toList(),
      parciaisMilha: (m['parciaisMilha'] as List<dynamic>)
          .map((v) => _parcialDoJson(Map<String, dynamic>.from(v as Map)))
          .toList(),
      voltasManuais: (m['voltasManuais'] as List<dynamic>)
          .map((v) => _parcialDoJson(Map<String, dynamic>.from(v as Map)))
          .toList(),
      pontosInteresse: (m['pontosInteresse'] as List<dynamic>).map((v) {
        final p = Map<String, dynamic>.from(v as Map);
        return PontoInteresse(
          id: p['id'] as String,
          tipo: TipoPontoMapa.values.byName(p['tipo'] as String),
          coordenada: LatLng(
            (p['lat'] as num).toDouble(),
            (p['lon'] as num).toDouble(),
          ),
          descricao: p['descricao'] as String,
          criadoEm: DateTime.parse(p['criadoEm'] as String),
        );
      }).toList(),
    );
  }

  static RegistroTreino _treinoDoJson(Map<String, Object?> raw) {
    final m = Map<String, dynamic>.from(raw);
    return RegistroTreino(
      id: m['id'] as String,
      nome: m['nome'] as String,
      grupoMuscular: m['grupoMuscular'] as String,
      dataHora: DateTime.parse(m['dataHora'] as String),
      duracaoMinutos: m['duracaoMinutos'] as int,
      intensidade: (m['intensidade'] as num).toDouble(),
      volumeKg: (m['volumeKg'] as num).toDouble(),
      status: StatusTreino.values.byName(m['status'] as String),
      exercicios: (m['exercicios'] as List<dynamic>).map((v) {
        final e = Map<String, dynamic>.from(v as Map);
        return ExercicioRealizado(
          nome: e['nome'] as String,
          tecnica: e['tecnica'] is String
              ? TecnicaExercicio.values.byName(e['tecnica'] as String)
              : TecnicaExercicio.normal,
          series: (e['series'] as List<dynamic>).map((s) {
            final serie = Map<String, dynamic>.from(s as Map);
            return SerieRealizada(
              cargaKg: (serie['cargaKg'] as num).toDouble(),
              repeticoes: serie['repeticoes'] as int,
              tipo: serie['tipo'] is String
                  ? TipoSerie.values.byName(serie['tipo'] as String)
                  : null,
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  static RegistroBemEstar _checkInDoJson(Map<String, Object?> raw) {
    final m = Map<String, dynamic>.from(raw);
    return RegistroBemEstar(
      id: m['id'] as String,
      data: DateTime.parse(m['data'] as String),
      qualidadeSono: m['qualidadeSono'] as int,
      horasDormidas: (m['horasDormidas'] as num).toDouble(),
      nivelFadiga: m['nivelFadiga'] as int,
      nivelEstresse: m['nivelEstresse'] as int,
      disposicaoFisica: m['disposicaoFisica'] as int,
      recuperacaoMuscular: m['recuperacaoMuscular'] as int,
      dorMuscular: m['dorMuscular'] as int,
      fcRepousoBpm: m['fcRepousoBpm'] as int?,
      hrvMs: m['hrvMs'] as int?,
      observacao: m['observacao'] as String,
    );
  }

  static FichaTreino _fichaDoJson(Map<String, Object?> raw) {
    final m = Map<String, dynamic>.from(raw);
    return FichaTreino(
      id: m['id'] as String,
      nome: m['nome'] as String,
      grupoPrincipal: m['grupoPrincipal'] as String,
      diasSemana: (m['diasSemana'] as List<dynamic>).cast<int>(),
      duracaoEstimadaMin: m['duracaoEstimadaMin'] as int,
      intensidadeAlvo: (m['intensidadeAlvo'] as num).toDouble(),
      observacoes: m['observacoes'] as String,
      exercicios: (m['exercicios'] as List<dynamic>).map((value) {
        final e = Map<String, dynamic>.from(value as Map);
        return ExercicioFicha(
          id: e['id'] as String,
          nome: e['nome'] as String,
          grupoMuscular: e['grupoMuscular'] as String,
          equipamento: e['equipamento'] as String,
          descansoSegundos: e['descansoSegundos'] as int,
          tecnica: TecnicaExercicio.values.byName(e['tecnica'] as String),
          observacoes: e['observacoes'] as String,
          series: (e['series'] as List<dynamic>).map((value) {
            final s = Map<String, dynamic>.from(value as Map);
            return SerieFicha(
              cargaKg: (s['cargaKg'] as num).toDouble(),
              repeticoes: s['repeticoes'] as int,
              tipo: TipoSerie.values.byName(s['tipo'] as String),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
