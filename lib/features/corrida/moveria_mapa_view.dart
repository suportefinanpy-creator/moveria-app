import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'moveria_mapa_config.dart';

class MoveriaMapaView extends StatefulWidget {
  const MoveriaMapaView({
    super.key,
    required this.pontosRota,
    this.posicaoAtual,
    this.centroInicial,
    this.zoomInicial = 15.5,
    this.mapController,
    this.permitirInteracao = true,
    this.mostrarBotaoEstilo = true,
    this.estiloInicial = EstiloMapaMoveria.escuro,
  });

  final List<LatLng> pontosRota;
  final LatLng? posicaoAtual;
  final LatLng? centroInicial;
  final double zoomInicial;
  final MapController? mapController;
  final bool permitirInteracao;
  final bool mostrarBotaoEstilo;
  final EstiloMapaMoveria estiloInicial;

  @override
  State<MoveriaMapaView> createState() => _MoveriaMapaViewState();
}

class _MoveriaMapaViewState extends State<MoveriaMapaView> {
  late EstiloMapaMoveria _estiloAtual;

  // Fallback padrão caso ainda não haja GPS (Jacareí - SP)
  static const LatLng _fallbackCentro = LatLng(-23.3055, -45.9658);

  @override
  void initState() {
    super.initState();
    _estiloAtual = widget.estiloInicial;
  }

  void _alternarEstilo() {
    setState(() {
      final estilos = EstiloMapaMoveria.values;
      _estiloAtual = estilos[(_estiloAtual.index + 1) % estilos.length];
    });
  }

  LatLng _calcularCentroInicial() {
    if (widget.centroInicial != null) return widget.centroInicial!;
    if (widget.posicaoAtual != null) return widget.posicaoAtual!;
    if (widget.pontosRota.isNotEmpty) return widget.pontosRota.last;
    return _fallbackCentro;
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    // Marcador de início
    if (widget.pontosRota.isNotEmpty) {
      markers.add(
        Marker(
          point: widget.pontosRota.first,
          width: 18,
          height: 18,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0C1219), width: 3),
            ),
          ),
        ),
      );
    }

    // Marcador de posição atual (durante corrida ao vivo)
    if (widget.posicaoAtual != null) {
      markers.add(
        Marker(
          point: widget.posicaoAtual!,
          width: 24,
          height: 24,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF70D8CB).withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFF70D8CB),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF0C1219), width: 2),
              ),
            ),
          ),
        ),
      );
    } else if (widget.pontosRota.length >= 2) {
      // Marcador de fim (quando exibindo corrida já finalizada no histórico/detalhe)
      markers.add(
        Marker(
          point: widget.pontosRota.last,
          width: 20,
          height: 20,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF70D8CB),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0C1219), width: 3),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: _calcularCentroInicial(),
            initialZoom: widget.zoomInicial,
            interactionOptions: InteractionOptions(
              flags: widget.permitirInteracao
                  ? InteractiveFlag.all
                  : InteractiveFlag.none,
            ),
          ),
          children: [
            // Camada de tiles do MapTiler (substitui o OpenStreetMap)
            MoveriaMapaConfig.criarTileLayer(estilo: _estiloAtual),

            // Traçado da rota em verde lima
            if (widget.pontosRota.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.pontosRota,
                    strokeWidth: 4.5,
                    color: const Color(0xFF70D8CB),
                  ),
                ],
              ),

            // Marcadores de início, fim e posição atual
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
          ],
        ),
        if (widget.mostrarBotaoEstilo)
          Positioned(
            top: 12,
            right: 12,
            child: BotaoEstiloMapa(
              estiloAtual: _estiloAtual,
              onAlternar: _alternarEstilo,
            ),
          ),
      ],
    );
  }
}
