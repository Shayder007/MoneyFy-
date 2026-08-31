import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/categoria.dart';
import '../../repositories/gasto_fixo_repository.dart';

class GastoFixoTile extends StatelessWidget {
  final GastoFixoComStatus item;
  final ValueChanged<bool> onTogglePago;
  final VoidCallback onTap;
  final VoidCallback onExcluir;

  const GastoFixoTile({
    super.key,
    required this.item,
    required this.onTogglePago,
    required this.onTap,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final categoria = CategoriasPadrao.porId(item.fixo.categoriaId);
    final cor = item.pago ? AppTheme.corPago : AppTheme.corPendente;

    return Dismissible(
      key: ValueKey(item.fixo.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmarExclusao(context),
      onDismissed: (_) => onExcluir(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: categoria.cor.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(categoria.icone, color: categoria.cor, size: 20),
          ),
          title: Text(item.fixo.nome, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: Row(
            children: [
              Text('Dia ${item.fixo.diaVencimento}', style: Theme.of(context).textTheme.labelSmall),
              if (item.fixo.notificarAtivo) ...[
                const SizedBox(width: 6),
                Icon(Icons.notifications_active_outlined, size: 12, color: Theme.of(context).colorScheme.outline),
              ],
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Formatters.moeda(item.valor),
                style: TextStyle(color: cor, fontWeight: FontWeight.w600, fontSize: 15),
              ),
              const SizedBox(width: 8),
              Checkbox(
                value: item.pago,
                activeColor: AppTheme.corPago,
                onChanged: (v) => onTogglePago(v ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmarExclusao(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir gasto fixo?'),
        content: Text(
          'Isso vai remover "${item.fixo.nome}" e todo o histórico de meses pagos/pendentes. Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    return confirmar ?? false;
  }
}
