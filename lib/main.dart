import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'app/app.dart';
import 'core/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // sqflite nativo só funciona em Android/iOS. Em desktop (Windows,
  // Linux, macOS), usamos a versão "ffi" do banco.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await initializeDateFormatting('pt_BR', null);

  // Inicializa o serviço de notificações antes de qualquer tela ser
  // exibida, para que já esteja pronto quando o Dashboard carregar.
  await NotificationService.instance.init();

  runApp(
    const ProviderScope(
      child: GastosFixosApp(),
    ),
  );
}
