import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moveria/widget/moveria_logo.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'corrida_registro_modelos.dart';
import 'moveria_mapa_config.dart';

const Color _moveriaFundo = Color(0xFF0E1117);
const Color _moveriaCard = Color(0xFF161B22);
const Color _moveriaBorda = Color(0xFF2A313C);
const Color _moveriaTextoSuave = Color(0xFF9AA4B2);
const Color _moveriaLima = Color(0xFFB4F000);

class CorridaMapaResumoPage extends StatefulWidget {
  const CorridaMapaResumoPage({super.key, required this.sessao});

  final SessaoCorrida sessao;

  @override
  State<CorridaMapaResumoPage> createState() => _CorridaMapaResumoPageState();
}

class _CorridaMapaResumoPageState extends State<CorridaMapaResumoPage> {
  late bool _ocultarInicioFim;
  EstiloMapaMoveria _estiloMapa = EstiloMapaMoveria.escuro;

  final GlobalKey _cardCompartilharKey = GlobalKey();
  bool _compartilhando = false;

  @override
  void initState() {
    super.initState();
    _ocultarInicioFim = widget.sessao.ocultarInicioEFim;
  }

  Future<void> _compartilharCardMapa() async {
    if (_compartilhando) return;
    setState(() => _compartilhando = true);

    try {
      await WidgetsBinding.instance.endOfFrame;

      final boundary =
          _cardCompartilharKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Área do mapa ainda não foi renderizada.');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Falha ao converter o mapa em imagem.');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final dirTemp = await getTemporaryDirectory();
      final caminhoArquivo =
          '${dirTemp.path}/moveria_corrida_${widget.sessao.id}.png';
      final arquivo = File(caminhoArquivo);
      await arquivo.writeAsBytes(pngBytes);

      final s = widget.sessao;
      final texto =
          '${s.tipo.rotulo} no Moveria · '
          '${s.distanciaTotalKm.toStringAsFixed(2)} km · '
          'Ritmo médio ${_formatarRitmo(s.ritmoMedioSegPorKm)}';

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(arquivo.path)],
          text: 'Minha corrida no Moveria!',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível compartilhar o mapa: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _compartilhando = false);
      }
    }
  }

  void _alternarEstiloMapa() {
    setState(() {
      final estilos = EstiloMapaMoveria.values;
      _estiloMapa = estilos[(_estiloMapa.index + 1) % estilos.length];
    });
  }

  String _formatarRitmo(int segPorKm) {
    if (segPorKm <= 0) return '--:-- /km';
    final min = segPorKm ~/ 60;
    final seg = (segPorKm % 60).toString().padLeft(2, '0');
    return '$min:$seg /km';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sessao;
    final trajeto = _ocultarInicioFim
        ? s.trajetoVisivel
        : s.pontos.map((p) => p.coordenada).toList();
    final centro = trajeto.isNotEmpty
        ? trajeto[trajeto.length ~/ 2]
        : const LatLng(-23.3050, -45.9658);

    return Scaffold(
      backgroundColor: _moveriaFundo,
      appBar: AppBar(
        backgroundColor: _moveriaFundo,
        elevation: 0,
        titleSpacing: 16,
        title: const Row(
          children: [
            MoveriaLogo.appBar(altura: 24),
            SizedBox(width: 8),
            Text(
              '| Resumo',
              style: TextStyle(
                color: _moveriaTextoSuave,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Compartilhar percurso',
            icon: _compartilhando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _moveriaLima,
                    ),
                  )
                : const Icon(Icons.share_rounded, color: _moveriaLima),
            onPressed: _compartilhando ? null : _compartilharCardMapa,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RepaintBoundary(
            key: _cardCompartilharKey,
            child: Container(
              color: _moveriaFundo,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 240,
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: trajeto.length >= 2
                            ? MapOptions(
                                initialCameraFit: CameraFit.bounds(
                                  bounds: LatLngBounds.fromPoints(trajeto),
                                  padding: const EdgeInsets.all(28),
                                ),
                              )
                            : MapOptions(
                                initialCenter: centro,
                                initialZoom: 14.5,
                              ),
                        children: [
                          MoveriaMapaConfig.criarTileLayer(estilo: _estiloMapa),
                          if (trajeto.length >= 2)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: trajeto,
                                  strokeWidth: 4.5,
                                  color: _moveriaLima,
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (!_compartilhando)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: BotaoEstiloMapa(
                            estiloAtual: _estiloMapa,
                            onAlternar: _alternarEstiloMapa,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _ocultarInicioFim,
            activeThumbColor: _moveriaLima,
            title: const Text(
              'Ocultar endereço de início e término (privacidade)',
              style: TextStyle(fontSize: 13, color: Colors.white),
            ),
            onChanged: (v) => setState(() => _ocultarInicioFim = v),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _moveriaCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _moveriaBorda),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ItemResumo(
                      'Distância',
                      '${s.distanciaTotalKm.toStringAsFixed(2)} km',
                    ),
                    _ItemResumo(
                      'Ritmo médio',
                      _formatarRitmo(s.ritmoMedioSegPorKm),
                    ),
                    _ItemResumo(
                      'Velocidade',
                      '${s.velocidadeMediaKmh.toStringAsFixed(1)} km/h',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ItemResumo(
                      'Elevação +',
                      '+${s.elevacaoAcumuladaM.round()} m',
                    ),
                    _ItemResumo('Calorias', '${s.caloriasEstimadas} kcal'),
                    _ItemResumo('Pontos mapa', '${s.pontosInteresse.length}'),
                  ],
                ),
              ],
            ),
          ),
          if (s.parciaisKm.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'PARCIAIS POR QUILÔMETRO',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.0,
                fontWeight: FontWeight.w700,
                color: _moveriaTextoSuave,
              ),
            ),
            const SizedBox(height: 8),
            for (final p in s.parciaisKm)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _moveriaCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _moveriaBorda),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Km ${p.indice}',
                      style: const TextStyle(
                        color: _moveriaLima,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _formatarRitmo(p.ritmoSegPorKm),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pop(context, s),
            style: FilledButton.styleFrom(
              backgroundColor: _moveriaLima,
              foregroundColor: _moveriaFundo,
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
  }
}

class _ItemResumo extends StatelessWidget {
  const _ItemResumo(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          rotulo,
          style: const TextStyle(fontSize: 11, color: _moveriaTextoSuave),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
