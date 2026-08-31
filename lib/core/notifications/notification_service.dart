import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';
import '../../models/gasto_fixo.dart';
import '../utils/formatters.dart';

/// Centraliza toda a lógica de notificações locais do app.
///
/// Cada gasto fixo pode gerar até 2 notificações por mês:
/// - uma "com antecedência" (X dias antes do vencimento, configurável)
/// - uma "no dia do vencimento"
///
/// Os IDs de notificação são determinísticos (calculados a partir do
/// id do gasto fixo + mês) para que possamos cancelar/reagendar uma
/// notificação específica sem duplicar ou perder o controle das outras.
///
/// IMPORTANTE: o pacote flutter_local_notifications tem um bug conhecido
/// ("Missing type parameter") que pode ocorrer ao cancelar/carregar
/// notificações agendadas, especialmente se houver dados antigos e
/// incompatíveis salvos de uma versão anterior do app. Por isso, TODA
/// operação de notificação aqui é protegida com try/catch: se a
/// notificação falhar por qualquer motivo, o app continua funcionando
/// normalmente (só a notificação em si que pode não disparar).
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  Future<void> init() async {
    if (_inicializado) return;

    try {
      tz_data.initializeTimeZones();
      // Simplificação proposital: o app é focado no público brasileiro,
      // então fixamos o fuso de São Paulo (válido também para Piauí,
      // ambos em UTC-3 sem horário de verão atualmente).
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

      await _plugin.initialize(settings);
      _inicializado = true;
    } catch (erro) {
      // Mesmo se a inicialização falhar, deixamos o app seguir — as
      // funcionalidades de gastos fixos continuam funcionando, só as
      // notificações que ficam indisponíveis.
      debugPrint('Falha ao inicializar notificações: $erro');
    }
  }

  /// Pede a permissão de notificação (obrigatória a partir do Android 13).
  Future<bool> solicitarPermissao() async {
    try {
      final status = await Permission.notification.request();
      return status.isGranted;
    } catch (erro) {
      debugPrint('Falha ao solicitar permissão de notificação: $erro');
      return false;
    }
  }

  int _idAntecedencia(int gastoFixoId, String mesReferencia) {
    final mes = int.parse(mesReferencia.split('-')[1]);
    final ano = int.parse(mesReferencia.split('-')[0]);
    return gastoFixoId * 1000 + ano % 100 * 12 + mes;
  }

  int _idNoDia(int gastoFixoId, String mesReferencia) {
    return _idAntecedencia(gastoFixoId, mesReferencia) + 500000;
  }

  /// Agenda (ou reagenda) as notificações de um gasto fixo para o mês
  /// informado. Qualquer erro aqui é silenciado (apenas registrado no
  /// console) para nunca travar o carregamento de dados do app.
  Future<void> agendarParaGastoFixo({
    required GastoFixo fixo,
    required String mesReferencia,
    required String nomeUsuario,
  }) async {
    try {
      await cancelarParaGastoFixo(fixo.id!, mesReferencia);

      if (!fixo.notificarAtivo || fixo.id == null) return;

      final vencimento = Formatters.dataVencimento(mesReferencia, fixo.diaVencimento);
      final agora = tz.TZDateTime.now(tz.local);
      final saudacao = nomeUsuario.trim().isEmpty ? 'Oi' : 'Oi, $nomeUsuario';

      final dataNoDia = tz.TZDateTime(tz.local, vencimento.year, vencimento.month, vencimento.day, 8);
      if (dataNoDia.isAfter(agora)) {
        await _plugin.zonedSchedule(
          _idNoDia(fixo.id!, mesReferencia),
          '$saudacao, sua conta vence hoje!',
          '${fixo.nome} — ${Formatters.moeda(fixo.valor)} vence hoje.',
          dataNoDia,
          _detalhesNotificacao(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }

      if (fixo.diasAntecedencia > 0) {
        final dataAntecedencia = tz.TZDateTime(
          tz.local,
          vencimento.year,
          vencimento.month,
          vencimento.day,
          8,
        ).subtract(Duration(days: fixo.diasAntecedencia));

        if (dataAntecedencia.isAfter(agora)) {
          final dias = fixo.diasAntecedencia;
          await _plugin.zonedSchedule(
            _idAntecedencia(fixo.id!, mesReferencia),
            '$saudacao, uma conta está chegando',
            '${fixo.nome} — ${Formatters.moeda(fixo.valor)} vence em $dias dia${dias > 1 ? 's' : ''}.',
            dataAntecedencia,
            _detalhesNotificacao(),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    } catch (erro) {
      debugPrint('Falha ao agendar notificação para "${fixo.nome}": $erro');
    }
  }

  /// Cancela as notificações (antecedência + dia) de um gasto fixo em um
  /// mês específico. Protegido contra o bug conhecido do pacote que pode
  /// lançar "Missing type parameter" ao tentar ler o cache interno dele.
  Future<void> cancelarParaGastoFixo(int gastoFixoId, String mesReferencia) async {
    try {
      await _plugin.cancel(_idAntecedencia(gastoFixoId, mesReferencia));
    } catch (erro) {
      debugPrint('Falha ao cancelar notificação (antecedência): $erro');
    }
    try {
      await _plugin.cancel(_idNoDia(gastoFixoId, mesReferencia));
    } catch (erro) {
      debugPrint('Falha ao cancelar notificação (dia do vencimento): $erro');
    }
  }

  NotificationDetails _detalhesNotificacao() {
    const android = AndroidNotificationDetails(
      'gastos_fixos_canal',
      'Vencimento de gastos fixos',
      channelDescription: 'Avisos sobre contas fixas próximas do vencimento',
      importance: Importance.high,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails();
    return const NotificationDetails(android: android, iOS: ios);
  }

  /// Dispara uma notificação IMEDIATA, útil pra confirmar rapidamente
  /// que o app tem permissão e consegue mostrar notificações.
  Future<void> testarNotificacaoImediata({required String nomeUsuario}) async {
    try {
      final saudacao = nomeUsuario.trim().isEmpty ? 'Oi' : 'Oi, $nomeUsuario';
      await _plugin.show(
        999998,
        '$saudacao, isso é um teste!',
        'Se você está vendo essa notificação, está tudo funcionando certinho.',
        _detalhesNotificacao(),
      );
    } catch (erro) {
      debugPrint('Falha ao disparar notificação de teste: $erro');
      rethrow; // aqui sim deixamos "vazar" — é um teste explícito do usuário, ele precisa saber se falhou
    }
  }

  /// Agenda uma notificação de teste para daqui a 10 segundos.
  Future<void> testarNotificacaoAgendada({required String nomeUsuario}) async {
    try {
      final saudacao = nomeUsuario.trim().isEmpty ? 'Oi' : 'Oi, $nomeUsuario';
      final dataAlvo = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));

      await _plugin.zonedSchedule(
        999999,
        '$saudacao, teste agendado chegou!',
        'Essa notificação foi agendada 10 segundos atrás — o agendamento está funcionando.',
        dataAlvo,
        _detalhesNotificacao(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (erro) {
      debugPrint('Falha ao agendar notificação de teste: $erro');
      rethrow; // idem: teste explícito, o usuário precisa ver que falhou
    }
  }

  /// Cancela absolutamente todas as notificações agendadas pelo app.
  /// Útil como "botão de emergência" caso o cache interno do pacote
  /// fique corrompido — limpa tudo e deixa o app reagendar do zero.
  Future<void> cancelarTodas() async {
    try {
      await _plugin.cancelAll();
    } catch (erro) {
      debugPrint('Falha ao cancelar todas as notificações: $erro');
    }
  }
}
