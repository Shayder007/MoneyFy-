import 'package:flutter/material.dart';
import '../../core/utils/formatters.dart';
import '../../providers/resumo_provider.dart';

/// Card principal do Dashboard: mostra quanto já foi pago, quanto falta,
/// e uma barra de progresso visual. É a "essência" do app.
class ProgressoMesCard extends StatelessWidget {
  final ResumoMes resumo;

  const ProgressoMesCard({super.key, required this.resumo});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progresso = resumo.quantidadeTotal == 0 ? 0.0 : resumo.quantidadePagos / resumo.quantidadeTotal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total comprometido no mês',
            style: TextStyle(color: colorScheme.onPrimary.withValues(alpha: 0.85), fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.moeda(resumo.totalGeral),
            style: TextStyle(color: colorScheme.onPrimary, fontSize: 34, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 10,
              backgroundColor: colorScheme.onPrimary.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation(colorScheme.onPrimary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${resumo.quantidadePagos} de ${resumo.quantidadeTotal} pagos',
                style: TextStyle(color: colorScheme.onPrimary.withValues(alpha: 0.9), fontSize: 13),
              ),
              Text(
                '${Formatters.moeda(resumo.totalPendente)} pendente',
                style: TextStyle(color: colorScheme.onPrimary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
