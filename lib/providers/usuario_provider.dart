import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'repository_providers.dart';

/// Nome do usuário, carregado uma vez do armazenamento local.
/// null enquanto carrega, string vazia se nunca foi definido.
final nomeUsuarioProvider = FutureProvider<String?>((ref) async {
  final repository = ref.watch(usuarioRepositoryProvider);
  return repository.obterNome();
});

class UsuarioActions {
  final Ref ref;
  UsuarioActions(this.ref);

  Future<void> salvarNome(String nome) async {
    final repository = ref.read(usuarioRepositoryProvider);
    await repository.salvarNome(nome);
    ref.invalidate(nomeUsuarioProvider);
  }
}

final usuarioActionsProvider = Provider((ref) => UsuarioActions(ref));
