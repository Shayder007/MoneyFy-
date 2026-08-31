import 'package:flutter_riverpod/flutter_riverpod.dart';

/// O app trabalha sempre com o mês atual — sem navegação entre meses,
/// para manter a experiência simples e direta.
final mesSelecionadoProvider = Provider<DateTime>((ref) {
  final agora = DateTime.now();
  return DateTime(agora.year, agora.month);
});
