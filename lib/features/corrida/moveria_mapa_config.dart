import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Estilos oficiais do MapTiler disponíveis no Moveria.
enum EstiloMapaMoveria {
  escuro('Escuro', 'streets-v2-dark', Icons.dark_mode_rounded),
  outdoor('Outdoor', 'outdoor-v2', Icons.terrain_rounded),
  satelite('Satélite', 'hybrid', Icons.satellite_alt_rounded);

  const EstiloMapaMoveria(this.rotulo, this.idMapTiler, this.icone);

  final String rotulo;
  final String idMapTiler;
  final IconData icone;
}

/// Configuração centralizada do MapTiler para todas as telas de mapa do Moveria.
class MoveriaMapaConfig {
  /// Cole sua chave real no defaultValue OU rode com:
  /// flutter run --dart-define=MAPTILER_KEY=sua_chave_aqui
  static const String apiKey = String.fromEnvironment(
    'MAPTILER_KEY',
    defaultValue: '0vOazCeOWxKuKUw9C9oU',
  );

  /// Deve ser igual ao seu applicationId do Android.
  static const String userAgentPackageName = 'com.exemplo.moveria';

  /// Retorna a URL dos tiles em alta resolução (@2x) para o estilo escolhido.
  static String urlTemplate(EstiloMapaMoveria estilo) {
    final extensao = estilo == EstiloMapaMoveria.satelite ? 'jpg' : 'png';
    return 'https://api.maptiler.com/maps/${estilo.idMapTiler}/{z}/{x}/{y}@2x.$extensao?key=$apiKey';
  }

  /// Cria o TileLayer do MapTiler pronto para substituir o OpenStreetMap.
  static TileLayer criarTileLayer({
    EstiloMapaMoveria estilo = EstiloMapaMoveria.escuro,
  }) {
    return TileLayer(
      key: ValueKey(estilo), // Recarrega os tiles de forma limpa ao trocar de estilo
      urlTemplate: urlTemplate(estilo),
      userAgentPackageName: userAgentPackageName,
      maxZoom: 20,
      minZoom: 2,
      retinaMode: true,
    );
  }
}

/// Botão flutuante para alternar entre Escuro, Outdoor e Satélite.
class BotaoEstiloMapa extends StatelessWidget {
  const BotaoEstiloMapa({
    super.key,
    required this.estiloAtual,
    required this.onAlternar,
  });

  final EstiloMapaMoveria estiloAtual;
  final VoidCallback onAlternar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF161B22).withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(12),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onAlternar,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFB4F000).withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                estiloAtual.icone,
                color: const Color(0xFFB4F000),
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                estiloAtual.rotulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}