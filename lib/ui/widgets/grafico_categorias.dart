import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/categoria.dart';
import '../../core/utils/formatters.dart';

class GraficoCategorias extends StatelessWidget {
  final Map<int, double> valoresPorCategoria;

  const GraficoCategorias({super.key, required this.valoresPorCategoria});

  @override
  Widget build(BuildContext context) {
    final entradas = valoresPorCategoria.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = valoresPorCategoria.values.fold<double>(0, (a, b) => a + b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Por categoria', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  height: 130,
                  width: 130,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 32,
                      sections: entradas.map((entry) {
                        final categoria = CategoriasPadrao.porId(entry.key);
                        return PieChartSectionData(
                          value: entry.value,
                          color: categoria.cor,
                          radius: 24,
                          showTitle: false,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: entradas.map((entry) {
                      final categoria = CategoriasPadrao.porId(entry.key);
                      final percentual = total == 0 ? 0 : (entry.value / total * 100);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(color: categoria.cor, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                categoria.nome,
                                style: Theme.of(context).textTheme.bodyMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text('${percentual.toStringAsFixed(0)}%', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
