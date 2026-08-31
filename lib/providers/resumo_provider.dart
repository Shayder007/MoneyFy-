import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'gastos_fixos_provider.dart';

/// Resumo simples do mês: quanto já foi pago, quanto falta, e a
/// distribuição por categoria — a essência da "visão do mês".
class ResumoMes {
  final double totalPago;
  final double totalPendente;
  final int quantidadePagos;
  final int quantidadeTotal;
  final Map<int, double> valoresPorCategoria; // categoriaId -> total (pago+pendente)

  const ResumoMes({
    required this.totalPago,
    required this.totalPendente,
    required this.quantidadePagos,
    required this.quantidadeTotal,
    required this.valoresPorCategoria,
  });

  double get totalGeral => totalPago + totalPendente;

  static const vazio = ResumoMes(
    totalPago: 0,
    totalPendente: 0,
    quantidadePagos: 0,
    quantidadeTotal: 0,
    valoresPorCategoria: {},
  );
}

final resumoMesProvider = FutureProvider<ResumoMes>((ref) async {
  final statusFixos = await ref.watch(statusFixosDoMesProvider.future);

  double totalPago = 0;
  double totalPendente = 0;
  final Map<int, double> valoresPorCategoria = {};

  for (final item in statusFixos) {
    if (item.pago) {
      totalPago += item.valor;
    } else {
      totalPendente += item.valor;
    }
    valoresPorCategoria[item.fixo.categoriaId] =
        (valoresPorCategoria[item.fixo.categoriaId] ?? 0) + item.valor;
  }

  return ResumoMes(
    totalPago: totalPago,
    totalPendente: totalPendente,
    quantidadePagos: statusFixos.where((s) => s.pago).length,
    quantidadeTotal: statusFixos.length,
    valoresPorCategoria: valoresPorCategoria,
  );
});
