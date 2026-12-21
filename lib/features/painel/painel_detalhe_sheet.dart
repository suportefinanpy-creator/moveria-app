import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'painel_modelos.dart';

const Color _bgSheet = Color(0xFF161B22);
const Color _bgBarraFundo = Color(0xFF212834);
const Color _bordaSheet = Color(0xFF2A313C);
const Color _textoSuave = Color(0xFF9AA4B2);

Future<void> mostrarDetalheIndicador(
  BuildContext context, {
  required DetalheIndicador detalhe,
  required Color corDestaque,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: _bgSheet,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _PainelDetalheSheet(
      detalhe: detalhe,
      corDestaque: corDestaque,
    ),
  );
}

class _PainelDetalheSheet extends StatefulWidget {
  const _PainelDetalheSheet({
    required this.detalhe,
    required this.corDestaque,
  });

  final DetalheIndicador detalhe;
  final Color corDestaque;

  @override
  State<_PainelDetalheSheet> createState() => _PainelDetalheSheetState();
}

class _PainelDetalheSheetState extends State<_PainelDetalheSheet> {
  int? _indiceSelecionado;

  String _formatarNumero(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final detalhe = widget.detalhe;
    final cor = widget.corDestaque;
    final pontos = detalhe.pontos;

    final maxValor = pontos.isEmpty
        ? 1.0
        : math.max(
            detalhe.metaReferencia ?? 0,
            pontos.map((p) => p.valor).reduce(math.max),
          );
    final divisor = maxValor <= 0 ? 1.0 : maxValor;

    final soma = pontos.fold<double>(0, (acc, p) => acc + p.valor);
    final media = pontos.isEmpty ? 0.0 : soma / pontos.length;
    final maior = pontos.isEmpty
        ? 0.0
        : pontos.map((p) => p.valor).reduce(math.max);

    final pontoAtivo = _indiceSelecionado != null &&
            _indiceSelecionado! >= 0 &&
            _indiceSelecionado! < pontos.length
        ? pontos[_indiceSelecionado!]
        : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _bordaSheet,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              detalhe.titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detalhe.subtitulo,
              style: const TextStyle(fontSize: 13, color: _textoSuave),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  pontoAtivo != null
                      ? _formatarNumero(pontoAtivo.valor)
                      : detalhe.valorPrincipal,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: cor,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    pontoAtivo != null
                        ? '${detalhe.unidade} · ${pontoAtivo.rotulo}'
                        : detalhe.unidade,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _textoSuave,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Gráfico de barras clicável
            Container(
              height: 180,
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1117),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _bordaSheet),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < pontos.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            _indiceSelecionado =
                                _indiceSelecionado == i ? null : i;
                          });
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: (pontos[i].valor / divisor)
                                      .clamp(0.06, 1.0),
                                  widthFactor: 0.55,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      color: _indiceSelecionado == i
                                          ? cor
                                          : _indiceSelecionado == null
                                              ? cor.withValues(alpha: 0.85)
                                              : _bgBarraFundo,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pontos[i].rotulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: _indiceSelecionado == i
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: _indiceSelecionado == i
                                    ? Colors.white
                                    : _textoSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Resumo numérico
            Row(
              children: [
                _MiniResumo(
                  titulo: 'Média',
                  valor: '${_formatarNumero(media)} ${detalhe.unidade}',
                ),
                const SizedBox(width: 10),
                _MiniResumo(
                  titulo: 'Maior',
                  valor: '${_formatarNumero(maior)} ${detalhe.unidade}',
                ),
                const SizedBox(width: 10),
                _MiniResumo(
                  titulo: 'Total',
                  valor: '${_formatarNumero(soma)} ${detalhe.unidade}',
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Toque em uma barra para ver o valor detalhado.',
                style: TextStyle(fontSize: 11, color: _textoSuave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniResumo extends StatelessWidget {
  const _MiniResumo({
    required this.titulo,
    required this.valor,
  });

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1117),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _bordaSheet),
        ),
        child: Column(
          children: [
            Text(
              titulo,
              style: const TextStyle(fontSize: 11, color: _textoSuave),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valor,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
