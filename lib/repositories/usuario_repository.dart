import 'package:shared_preferences/shared_preferences.dart';

/// Guarda o nome do usuário localmente (SharedPreferences), usado para
/// personalizar a saudação na tela principal e o texto das notificações.
class UsuarioRepository {
  static const _chaveNome = 'usuario_nome';

  Future<String?> obterNome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_chaveNome);
  }

  Future<void> salvarNome(String nome) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveNome, nome.trim());
  }
}
