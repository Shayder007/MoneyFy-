import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/categoria.dart';
import '../../models/gasto_fixo.dart';
import '../../providers/gastos_fixos_provider.dart';

class FormGastoFixoSheet extends ConsumerStatefulWidget {
  final GastoFixo? gastoFixo;

  const FormGastoFixoSheet({super.key, this.gastoFixo});

  static Future<void> mostrar(BuildContext context, {GastoFixo? gastoFixo}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FormGastoFixoSheet(gastoFixo: gastoFixo),
    );
  }

  @override
  ConsumerState<FormGastoFixoSheet> createState() => _FormGastoFixoSheetState();
}

class _FormGastoFixoSheetState extends ConsumerState<FormGastoFixoSheet> {
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  int _categoriaId = CategoriasPadrao.lista.first.id;
  bool _notificarAtivo = true;
  int _diasAntecedencia = 1;
  late DateTime _dataVencimento;

  bool get _editando => widget.gastoFixo != null;

  @override
  void initState() {
    super.initState();
    final fixo = widget.gastoFixo;
    final agora = DateTime.now();

    if (fixo != null) {
      _nomeController.text = fixo.nome;
      _valorController.text = fixo.valor.toStringAsFixed(2);
      _categoriaId = fixo.categoriaId;
      _notificarAtivo = fixo.notificarAtivo;
      _diasAntecedencia = fixo.diasAntecedencia;
      // Reconstrói uma data válida no mês atual usando o dia salvo,
      // só para exibir no seletor de calendário.
      final ultimoDia = DateTime(agora.year, agora.month + 1, 0).day;
      final dia = fixo.diaVencimento > ultimoDia ? ultimoDia : fixo.diaVencimento;
      _dataVencimento = DateTime(agora.year, agora.month, dia);
    } else {
      _dataVencimento = agora;
    }
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final novaData = await showDatePicker(
      context: context,
      initialDate: _dataVencimento,
      firstDate: DateTime(hoje.year - 1),
      lastDate: DateTime(hoje.year + 5),
      helpText: 'Escolha o dia de vencimento',
    );
    if (novaData != null) setState(() => _dataVencimento = novaData);
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final valor = double.tryParse(_valorController.text.replaceAll(',', '.'));

    if (_nomeController.text.trim().isEmpty || valor == null || valor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha nome e valor corretamente')),
      );
      return;
    }

    final gastoFixo = GastoFixo(
      id: widget.gastoFixo?.id,
      nome: _nomeController.text.trim(),
      valor: valor,
      diaVencimento: _dataVencimento.day,
      categoriaId: _categoriaId,
      ativo: widget.gastoFixo?.ativo ?? true,
      notificarAtivo: _notificarAtivo,
      diasAntecedencia: _diasAntecedencia,
    );

    final actions = ref.read(gastosFixosActionsProvider);
    if (_editando) {
      await actions.editar(gastoFixo);
    } else {
      await actions.adicionar(gastoFixo);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Text(_editando ? 'Editar gasto fixo' : 'Novo gasto fixo', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _nomeController,
                decoration: const InputDecoration(hintText: 'Nome (ex: Netflix)'),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _valorController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0,00'),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _escolherData,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 18, color: colorScheme.onSurfaceVariant),
                      const SizedBox(width: 10),
                      Text(
                        'Vence dia ${_dataVencimento.day.toString().padLeft(2, '0')}/${_dataVencimento.month.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: CategoriasPadrao.lista.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final categoria = CategoriasPadrao.lista[index];
                    return ChoiceChip(
                      label: Text(categoria.nome),
                      avatar: Icon(categoria.icone, size: 16),
                      selected: categoria.id == _categoriaId,
                      onSelected: (_) => setState(() => _categoriaId = categoria.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Notificar vencimento'),
                      value: _notificarAtivo,
                      onChanged: (v) => setState(() => _notificarAtivo = v),
                    ),
                    if (_notificarAtivo) ...[
                      const SizedBox(height: 4),
                      Text('Avisar com quantos dias de antecedência?', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [0, 1, 2, 3, 5, 7].map((dias) {
                          return ChoiceChip(
                            label: Text(dias == 0 ? 'Só no dia' : '$dias dia${dias > 1 ? 's' : ''}'),
                            selected: _diasAntecedencia == dias,
                            onSelected: (_) => setState(() => _diasAntecedencia = dias),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvar,
                  child: Text(_editando ? 'Salvar alterações' : 'Adicionar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
