import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import '../providers/usuario_provider.dart';
import '../ui/screens/onboarding/nome_usuario_screen.dart';
import '../ui/screens/dashboard/dashboard_screen.dart';

class GastosFixosApp extends StatelessWidget {
  const GastosFixosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gastos Fixos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: const Locale('pt', 'BR'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt', 'BR')],
      home: const _TelaInicial(),
    );
  }
}

/// Decide se mostra o onboarding (pedir nome) ou vai direto pro
/// Dashboard, dependendo se já existe um nome salvo.
class _TelaInicial extends ConsumerWidget {
  const _TelaInicial();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nomeAsync = ref.watch(nomeUsuarioProvider);

    return nomeAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const NomeUsuarioScreen(),
      data: (nome) {
        final temNome = nome != null && nome.trim().isNotEmpty;
        return temNome ? const DashboardScreen() : const NomeUsuarioScreen();
      },
    );
  }
}
