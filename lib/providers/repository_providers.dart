import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/gasto_fixo_repository.dart';
import '../repositories/usuario_repository.dart';
import '../core/notifications/notification_service.dart';

final gastoFixoRepositoryProvider = Provider<GastoFixoRepository>((ref) => GastoFixoRepository());

final usuarioRepositoryProvider = Provider<UsuarioRepository>((ref) => UsuarioRepository());

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService.instance);
