import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/categoria.dart';
import '../../../providers/usuario_provider.dart';
import '../../../providers/gastos_fixos_provider.dart';
import '../../../providers/repository_providers.dart';

class ConfiguracoesScreen extends ConsumerWidget {
  const ConfiguracoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nomeAsync = ref.watch(nomeUsuarioProvider);
    final todosAsync = ref.watch(todosGastosFixosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Seu nome', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          nomeAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const Text('Erro ao carregar nome'),
            data: (nome) => _CampoNome(nomeAtual: nome ?? ''),
          ),
          const SizedBox(height: 28),
          Text('Testar notificações', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Use os botões abaixo para confirmar que as notificações aparecem no seu celular.',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          nomeAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (nome) => Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Notificação agora (instantânea)'),
                    onPressed: () async {
                      await ref.read(notificationServiceProvider).solicitarPermissao();
                      await ref.read(notificationServiceProvider).testarNotificacaoImediata(nomeUsuario: nome ?? '');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Notificação enviada! Puxe a barra de notificações pra ver.')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule_outlined),
                    label: const Text('Notificação agendada (em 10 segundos)'),
                    onPressed: () async {
                      await ref.read(notificationServiceProvider).solicitarPermissao();
                      await ref.read(notificationServiceProvider).testarNotificacaoAgendada(nomeUsuario: nome ?? '');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Agendada! Aguarde 10 segundos, mesmo com o app em segundo plano.')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Limpar todas as notificações (se algo travar)'),
                    onPressed: () async {
                      await ref.read(notificationServiceProvider).cancelarTodas();
                      ref.invalidate(statusFixosDoMesProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Notificações limpas. Elas serão reagendadas automaticamente.')),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Todos os gastos fixos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Gastos desativados param de gerar cobranças novas, mas o histórico é mantido.',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          todosAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (erro, _) => Text('Erro: $erro'),
            data: (lista) {
              if (lista.isEmpty) {
                return const Text('Nenhum gasto fixo cadastrado ainda.');
              }
              return Column(
                children: lista.map((fixo) {
                  final categoria = CategoriasPadrao.porId(fixo.categoriaId);
                  return Card(
                    child: ListTile(
                      leading: Icon(categoria.icone, color: categoria.cor),
                      title: Text(fixo.nome),
                      subtitle: Text(
                        '${Formatters.moeda(fixo.valor)} · dia ${fixo.diaVencimento}${fixo.ativo ? '' : ' · inativo'}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!fixo.ativo)
                            TextButton(
                              onPressed: () => ref.read(gastosFixosActionsProvider).reativar(fixo.id!),
                              child: const Text('Reativar'),
                            ),
                          PopupMenuButton<String>(
                            onSelected: (valor) {
                              if (valor == 'desativar') {
                                ref.read(gastosFixosActionsProvider).desativar(fixo.id!);
                              }
                              if (valor == 'excluir') {
                                _confirmarExclusao(context, ref, fixo.id!, fixo.nome);
                              }
                            },
                            itemBuilder: (_) => [
                              if (fixo.ativo)
                                const PopupMenuItem(value: 'desativar', child: Text('Desativar')),
                              const PopupMenuItem(value: 'excluir', child: Text('Excluir definitivamente')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context, WidgetRef ref, int id, String nome) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir gasto fixo?'),
        content: Text('Isso vai remover "$nome" e todo o histórico. Essa ação não pode ser desfeita.'),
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

    if (confirmar == true) {
      await ref.read(gastosFixosActionsProvider).excluirDefinitivamente(id);
    }
  }
}

class _CampoNome extends ConsumerStatefulWidget {
  final String nomeAtual;
  const _CampoNome({required this.nomeAtual});

  @override
  ConsumerState<_CampoNome> createState() => _CampoNomeState();
}

class _CampoNomeState extends ConsumerState<_CampoNome> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.nomeAtual);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Seu nome'),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.check),
          onPressed: () async {
            await ref.read(usuarioActionsProvider).salvarNome(_controller.text);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nome atualizado')));
            }
          },
        ),
      ],
    );
  }
}
