import 'package:flutter/material.dart';

enum EstiloLogoMoveria {
  completo, // Logo completa
  appBar,   // Ícone e texto horizontal para cabeçalhos
  emblema,  // Apenas o símbolo de movimento
}

class MoveriaLogo extends StatelessWidget {
  const MoveriaLogo({
    super.key,
    this.estilo = EstiloLogoMoveria.completo,
    this.altura = 120,
    this.corTexto = Colors.white,
  });

  /// Versão compacta para barras superiores (AppBar)
  const MoveriaLogo.appBar({
    super.key,
    this.altura = 26,
    this.corTexto = Colors.white,
  }) : estilo = EstiloLogoMoveria.appBar;

  /// Apenas o ícone estilizado
  const MoveriaLogo.emblem({
    super.key,
    this.altura = 40,
    this.corTexto = Colors.white,
  }) : estilo = EstiloLogoMoveria.emblema;

  final EstiloLogoMoveria estilo;
  final double altura;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    const assetPath = 'assets/images/logo.png';

    switch (estilo) {
      case EstiloLogoMoveria.emblema:
        return SizedBox(
          height: altura,
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            alignment: Alignment.topCenter,
          ),
        );

      case EstiloLogoMoveria.appBar:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: altura,
              width: altura * 1.1,
              child: Image.asset(
                assetPath,
                alignment: Alignment.topCenter,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'MOVERIA',
              style: TextStyle(
                color: corTexto,
                fontWeight: FontWeight.w900,
                fontSize: altura * 0.75,
                letterSpacing: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Color(0xFFC5E878),
                shape: BoxShape.circle,
              ),
            ),
          ],
        );

      case EstiloLogoMoveria.completo:
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: altura,
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
              ),
            ),
          ],
        );
    }
  }
}