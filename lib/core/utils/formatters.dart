import 'package:intl/intl.dart';

class Formatters {
  static final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static String moeda(double valor) => _moeda.format(valor);

  static final _mesAno = DateFormat('MMMM yyyy', 'pt_BR');
  static String mesAno(DateTime data) {
    final texto = _mesAno.format(data);
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// Chave usada para agrupar por mês no banco, ex: '2026-08'.
  static String mesReferencia(DateTime data) {
    return '${data.year}-${data.month.toString().padLeft(2, '0')}';
  }

  /// Constrói a data de vencimento dentro de um mês de referência,
  /// lidando com meses que têm menos dias que o diaVencimento
  /// (ex: dia 31 em fevereiro vira o último dia de fevereiro).
  static DateTime dataVencimento(String mesReferencia, int diaVencimento) {
    final partes = mesReferencia.split('-');
    final ano = int.parse(partes[0]);
    final mes = int.parse(partes[1]);
    final ultimoDiaDoMes = DateTime(ano, mes + 1, 0).day;
    final dia = diaVencimento > ultimoDiaDoMes ? ultimoDiaDoMes : diaVencimento;
    return DateTime(ano, mes, dia);
  }
}
