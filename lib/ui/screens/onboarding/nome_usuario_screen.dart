import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/usuario_provider.dart';
import '../../../providers/repository_providers.dart';
import '../dashboard/dashboard_screen.dart';

/// Tela exibida apenas na primeira abertura do app (ou enquanto o
/// nome não estiver salvo). Personaliza o app desde o início.
class NomeUsuarioScreen extends ConsumerStatefulWidget {
  const NomeUsuarioScreen({super.key});

  @override
  ConsumerState<NomeUsuarioScreen> createState() => _NomeUsuarioScreenState();
}

class _NomeUsuarioScreenState extends ConsumerState<NomeUsuarioScreen> {
  final _nomeController = TextEditingController();
  bool _salvando = false;

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    final nome = _nomeController.text.trim();
    if (nome.isEmpty) return;

    setState(() => _salvando = true);

    await ref.read(usuarioActionsProvider).salvarNome(nome);

    // Pede a permissão de notificação logo depois de saber o nome —
    // momento natural, já que o app acabou de se apresentar.
    await ref.read(notificationServiceProvider).solicitarPermissao();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.waving_hand_rounded, size: 32, color: colorScheme.primary),
              ),
              const SizedBox(height: 24),
              Text('Bem-vindo!', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Como podemos te chamar? Vamos usar seu nome nos avisos de vencimento.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nomeController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Seu nome'),
                onSubmitted: (_) => _continuar(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _continuar,
                  child: _salvando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Começar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
