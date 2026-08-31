import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/mes_selecionado_provider.dart';
import '../../../providers/gastos_fixos_provider.dart';
import '../../../providers/resumo_provider.dart';
import '../../../providers/usuario_provider.dart';
import '../../widgets/progresso_mes_card.dart';
import '../../widgets/grafico_categorias.dart';
import '../../widgets/gasto_fixo_tile.dart';
import '../../widgets/form_gasto_fixo_sheet.dart';
import '../configuracoes/configuracoes_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesSelecionadoProvider);
    final resumoAsync = ref.watch(resumoMesProvider);
    final statusAsync = ref.watch(statusFixosDoMesProvider);
    final nomeAsync = ref.watch(nomeUsuarioProvider);

    return Scaffold(
      appBar: AppBar(
        title: nomeAsync.when(
          data: (nome) => Text(nome == null || nome.isEmpty ? 'Gastos Fixos' : 'Olá, $nome'),
          loading: () => const Text('Gastos Fixos'),
          error: (_, __) => const Text('Gastos Fixos'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ConfiguracoesScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => FormGastoFixoSheet.mostrar(context),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(resumoMesProvider);
          ref.invalidate(statusFixosDoMesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Center(
              child: Text(Formatters.mesAno(mes), style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(height: 8),

            resumoAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (erro, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Erro ao carregar dados: $erro')),
              ),
              data: (resumo) => Column(
                children: [
                  ProgressoMesCard(resumo: resumo),
                  if (resumo.valoresPorCategoria.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    GraficoCategorias(valoresPorCategoria: resumo.valoresPorCategoria),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text('Contas do mês', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),

            statusAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (erro, _) => Text('Erro ao carregar: $erro'),
              data: (statusFixos) {
                if (statusFixos.isEmpty) {
                  return const _EstadoVazio();
                }
                return Column(
                  children: statusFixos.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GastoFixoTile(
                        item: item,
                        onTogglePago: (pago) => ref.read(gastosFixosActionsProvider).marcarComoPago(item, pago),
                        onTap: () => FormGastoFixoSheet.mostrar(context, gastoFixo: item.fixo),
                        onExcluir: () async {
                          await ref.read(gastosFixosActionsProvider).excluirDefinitivamente(item.fixo.id!);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('"${item.fixo.nome}" excluído')),
                            );
                          }
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.repeat_rounded, size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text('Nenhum gasto fixo cadastrado', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text('Toque no + para adicionar', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
