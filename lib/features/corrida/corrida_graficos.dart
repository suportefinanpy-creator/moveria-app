import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'corrida_modelos.dart';

const Color _corCard = Color(0xFF161B22);
const Color _corBorda = Color(0xFF2A313C);
const Color _corTextoSuave = Color(0xFF9AA4B2);
const Color _corLima = Color(0xFFB4F000);

class CardGrafico extends StatelessWidget {
  const CardGrafico({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitulo,
            style: const TextStyle(fontSize: 12, color: _corTextoSuave),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class GraficoBarras extends StatelessWidget {
  const GraficoBarras({
    super.key,
    required this.dados,
    this.cor = _corLima,
    this.unidade = '',
    this.comparativo = false,
  });

  final List<PontoSerie> dados;
  final Color cor;
  final String unidade;
  final bool comparativo;

  @override
  Widget build(BuildContext context) {
    double maxVal = 1;
    for (final p in dados) {
      maxVal = math.max(maxVal, p.valor);
      if (comparativo && p.valorComparativo != null) {
        maxVal = math.max(maxVal, p.valorComparativo!);
      }
    }

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: dados.map((p) {
          final altura = ((p.valor / maxVal) * 105).clamp(4.0, 105.0);
          final alturaComp = p.valorComparativo == null
              ? 0.0
              : ((p.valorComparativo! / maxVal) * 105).clamp(4.0, 105.0);

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  p.valor == 0
                      ? '-'
                      : '${p.valor.toStringAsFixed(p.valor % 1 == 0 ? 0 : 1)}$unidade',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _corTextoSuave,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (comparativo && p.valorComparativo != null) ...[
                      Container(
                        width: 10,
                        height: alturaComp,
                        decoration: BoxDecoration(
                          color: _corTextoSuave.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Container(
                      width: comparativo ? 12 : 18,
                      height: altura,
                      decoration: BoxDecoration(
                        color: p.valor == 0
                            ? _corBorda
                            : cor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  p.rotulo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _corTextoSuave,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class GraficoLinha extends StatelessWidget {
  const GraficoLinha({
    super.key,
    required this.dados,
    this.cor = _corLima,
    this.unidade = '',
  });

  final List<PontoSerie> dados;
  final Color cor;
  final String unidade;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 130,
          width: double.infinity,
          child: CustomPaint(
            painter: _LinhaPainter(dados: dados, cor: cor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: dados
              .map(
                (p) => Text(
                  p.rotulo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _corTextoSuave,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
              .toList(),
        ),
        if (dados.isNotEmpty) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Atual: ${dados.last.valor.toStringAsFixed(dados.last.valor % 1 == 0 ? 0 : 2)} $unidade',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: cor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LinhaPainter extends CustomPainter {
  _LinhaPainter({required this.dados, required this.cor});

  final List<PontoSerie> dados;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    if (dados.length < 2) return;

    double minV = dados.first.valor;
    double maxV = dados.first.valor;
    for (final p in dados) {
      minV = math.min(minV, p.valor);
      maxV = math.max(maxV, p.valor);
    }
    final range = (maxV - minV).abs() < 0.001 ? 1.0 : (maxV - minV);

    final linhaPaint = Paint()
      ..color = cor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final gradePaint = Paint()
      ..color = _corBorda
      ..strokeWidth = 1;

    for (var i = 0; i <= 3; i++) {
      final y = (size.height / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gradePaint);
    }

    final path = Path();
    final pontos = <Offset>[];

    for (var i = 0; i < dados.length; i++) {
      final x = (size.width / (dados.length - 1)) * i;
      final norm = (dados[i].valor - minV) / range;
      final y = size.height - 10 - (norm * (size.height - 20));
      pontos.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, linhaPaint);

    final pontoPaint = Paint()..color = cor;
    final bordaPontoPaint = Paint()..color = _corCard;
    for (final pt in pontos) {
      canvas.drawCircle(pt, 5, bordaPontoPaint);
      canvas.drawCircle(pt, 3.5, pontoPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LinhaPainter oldDelegate) =>
      oldDelegate.dados != dados || oldDelegate.cor != cor;
}

class GraficoDistribuicao extends StatelessWidget {
  const GraficoDistribuicao({super.key, required this.itens});

  final List<DistribuicaoItem> itens;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: itens.map((item) {
        final cor = Color(item.corHex);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.rotulo,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${item.percentual.round()}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: cor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (item.percentual / 100).clamp(0.0, 1.0),
                  minHeight: 8,
                  color: cor,
                  backgroundColor: const Color(0xFF262D38),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
