import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/formatters.dart';
import '../models/gasto_fixo.dart';
import '../repositories/gasto_fixo_repository.dart';
import 'repository_providers.dart';
import 'mes_selecionado_provider.dart';
import 'usuario_provider.dart';

/// Usamos AsyncNotifier (em vez de FutureProvider simples) para poder
/// atualizar a lista na hora (otimisticamente) quando o usuário marca
/// como pago ou exclui um item — sem precisar recarregar tudo do banco
/// de novo. Isso evita a tela "piscar" (passar por um estado de loading
/// vazio) a cada ação rápida do usuário.
class StatusFixosDoMesNotifier extends AsyncNotifier<List<GastoFixoComStatus>> {
  @override
  Future<List<GastoFixoComStatus>> build() async {
    final repository = ref.watch(gastoFixoRepositoryProvider);
    final mesSelecionado = ref.watch(mesSelecionadoProvider);
    final mes = Formatters.mesReferencia(mesSelecionado);
    final lista = await repository.buscarStatusDoMes(mes);

    // Garante que as notificações estejam agendadas para os itens
    // ainda pendentes (cobre primeira abertura do mês, reinstalação, etc.)
    final nomeUsuario = await ref.watch(nomeUsuarioProvider.future) ?? '';
    final notificationService = ref.watch(notificationServiceProvider);
    for (final item in lista) {
      if (!item.pago) {
        await notificationService.agendarParaGastoFixo(
          fixo: item.fixo,
          mesReferencia: mes,
          nomeUsuario: nomeUsuario,
        );
      }
    }

    return lista;
  }

  /// Remove o item da lista IMEDIATAMENTE (antes mesmo de terminar de
  /// mexer no banco/notificações), para a tela responder na hora e sem
  /// piscar. Se algo der errado no banco, o próximo recarregamento
  /// completo (puxar pra atualizar) corrige sozinho.
  Future<void> excluir(int gastoFixoId) async {
    final atual = state.valueOrNull ?? [];
    state = AsyncData(atual.where((item) => item.fixo.id != gastoFixoId).toList());

    final mes = Formatters.mesReferencia(ref.read(mesSelecionadoProvider));
    await ref.read(notificationServiceProvider).cancelarParaGastoFixo(gastoFixoId, mes);
    await ref.read(gastoFixoRepositoryProvider).excluirDefinitivamente(gastoFixoId);

    ref.invalidate(todosGastosFixosProvider);
  }

  /// Atualiza o status pago/pendente IMEDIATAMENTE na lista em memória,
  /// e só depois sincroniza com o banco e as notificações em segundo plano.
  Future<void> marcarComoPago(GastoFixoComStatus item, bool pago) async {
    final atual = state.valueOrNull ?? [];
    state = AsyncData([
      for (final e in atual)
        if (e.fixo.id == item.fixo.id)
          GastoFixoComStatus(fixo: e.fixo, status: e.status.copyWith(pago: pago))
        else
          e,
    ]);

    final repository = ref.read(gastoFixoRepositoryProvider);
    final mes = Formatters.mesReferencia(ref.read(mesSelecionadoProvider));
    final notificationService = ref.read(notificationServiceProvider);

    await repository.marcarComoPago(item.status.id!, pago);

    if (pago) {
      await notificationService.cancelarParaGastoFixo(item.fixo.id!, mes);
    } else {
      final nomeUsuario = await ref.read(nomeUsuarioProvider.future) ?? '';
      await notificationService.agendarParaGastoFixo(
        fixo: item.fixo,
        mesReferencia: mes,
        nomeUsuario: nomeUsuario,
      );
    }
  }
}

final statusFixosDoMesProvider =
    AsyncNotifierProvider<StatusFixosDoMesNotifier, List<GastoFixoComStatus>>(
  StatusFixosDoMesNotifier.new,
);

final todosGastosFixosProvider = FutureProvider<List<GastoFixo>>((ref) async {
  final repository = ref.watch(gastoFixoRepositoryProvider);
  return repository.listarTodos();
});

/// Ações que não acontecem com tanta frequência (criar, editar,
/// desativar, reativar) continuam simples: fazem a mudança e recarregam
/// a lista do banco. Como não estão ligadas a um gesto de swipe, o
/// pequeno recarregamento não causa o mesmo problema visual.
class GastosFixosActions {
  final Ref ref;
  GastosFixosActions(this.ref);

  Future<void> adicionar(GastoFixo gastoFixo) async {
    final repository = ref.read(gastoFixoRepositoryProvider);
    await repository.inserir(gastoFixo);
    _recarregar();
  }

  Future<void> editar(GastoFixo gastoFixo) async {
    final repository = ref.read(gastoFixoRepositoryProvider);
    await repository.atualizar(gastoFixo);
    _recarregar();
  }

  Future<void> desativar(int id) async {
    final repository = ref.read(gastoFixoRepositoryProvider);
    final mes = Formatters.mesReferencia(ref.read(mesSelecionadoProvider));
    await ref.read(notificationServiceProvider).cancelarParaGastoFixo(id, mes);
    await repository.desativar(id);
    _recarregar();
  }

  Future<void> reativar(int id) async {
    final repository = ref.read(gastoFixoRepositoryProvider);
    await repository.reativar(id);
    _recarregar();
  }

  /// Exclusão: delega para o notifier, que atualiza a lista na hora
  /// (sem piscar) e só então mexe no banco em segundo plano.
  Future<void> excluirDefinitivamente(int id) async {
    await ref.read(statusFixosDoMesProvider.notifier).excluir(id);
    ref.invalidate(todosGastosFixosProvider);
  }

  /// Marcar como pago: delega para o notifier, pelo mesmo motivo acima.
  Future<void> marcarComoPago(GastoFixoComStatus item, bool pago) async {
    await ref.read(statusFixosDoMesProvider.notifier).marcarComoPago(item, pago);
  }

  void _recarregar() {
    ref.invalidate(statusFixosDoMesProvider);
    ref.invalidate(todosGastosFixosProvider);
  }
}

final gastosFixosActionsProvider = Provider((ref) => GastosFixosActions(ref));
