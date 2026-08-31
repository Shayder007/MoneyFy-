import '../core/database/database_helper.dart';
import '../models/gasto_fixo.dart';
import '../models/gasto_fixo_status.dart';

class GastoFixoRepository {
  final _dbHelper = DatabaseHelper.instance;

  // ---------- GastoFixo (definição) ----------

  Future<int> inserir(GastoFixo gastoFixo) async {
    final db = await _dbHelper.database;
    return db.insert('gastos_fixos', gastoFixo.toMap()..remove('id'));
  }

  Future<int> atualizar(GastoFixo gastoFixo) async {
    final db = await _dbHelper.database;
    return db.update('gastos_fixos', gastoFixo.toMap(), where: 'id = ?', whereArgs: [gastoFixo.id]);
  }

  /// Desativa: para de gerar ocorrências futuras, preserva histórico.
  Future<void> desativar(int id) async {
    final db = await _dbHelper.database;
    await db.update('gastos_fixos', {'ativo': 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> reativar(int id) async {
    final db = await _dbHelper.database;
    await db.update('gastos_fixos', {'ativo': 1}, where: 'id = ?', whereArgs: [id]);
  }

  /// Exclusão definitiva: remove o gasto e todo o histórico (cascade).
  Future<void> excluirDefinitivamente(int id) async {
    final db = await _dbHelper.database;
    await db.delete('gastos_fixos', where: 'id = ?', whereArgs: [id]);
  }

  Future<GastoFixo?> buscarPorId(int id) async {
    final db = await _dbHelper.database;
    final resultado = await db.query('gastos_fixos', where: 'id = ?', whereArgs: [id]);
    if (resultado.isEmpty) return null;
    return GastoFixo.fromMap(resultado.first);
  }

  Future<List<GastoFixo>> listarAtivos() async {
    final db = await _dbHelper.database;
    final resultado = await db.query('gastos_fixos', where: 'ativo = 1', orderBy: 'diaVencimento ASC');
    return resultado.map((map) => GastoFixo.fromMap(map)).toList();
  }

  Future<List<GastoFixo>> listarTodos() async {
    final db = await _dbHelper.database;
    final resultado = await db.query('gastos_fixos', orderBy: 'diaVencimento ASC');
    return resultado.map((map) => GastoFixo.fromMap(map)).toList();
  }

  // ---------- GastoFixoStatus (ocorrência do mês) ----------

  /// Garante que todo gasto fixo ativo tenha uma linha de status para o
  /// mês informado, criando quando necessário.
  Future<void> garantirStatusDoMes(String mesReferencia) async {
    final db = await _dbHelper.database;
    final fixosAtivos = await listarAtivos();

    for (final fixo in fixosAtivos) {
      final existente = await db.query(
        'gastos_fixos_status',
        where: 'gastoFixoId = ? AND mesReferencia = ?',
        whereArgs: [fixo.id, mesReferencia],
      );
      if (existente.isEmpty) {
        await db.insert('gastos_fixos_status', {
          'gastoFixoId': fixo.id,
          'mesReferencia': mesReferencia,
          'pago': 0,
        });
      }
    }
  }

  Future<List<GastoFixoComStatus>> buscarStatusDoMes(String mesReferencia) async {
    await garantirStatusDoMes(mesReferencia);

    final db = await _dbHelper.database;
    final resultado = await db.rawQuery('''
      SELECT gfs.*, gf.nome, gf.valor as valorPadrao, gf.diaVencimento, gf.categoriaId,
             gf.ativo, gf.notificarAtivo, gf.diasAntecedencia
      FROM gastos_fixos_status gfs
      INNER JOIN gastos_fixos gf ON gf.id = gfs.gastoFixoId
      WHERE gfs.mesReferencia = ?
      ORDER BY gf.diaVencimento ASC
    ''', [mesReferencia]);

    return resultado.map((map) {
      final status = GastoFixoStatus.fromMap(map);
      final fixo = GastoFixo(
        id: map['gastoFixoId'] as int,
        nome: map['nome'] as String,
        valor: (map['valorPadrao'] as num).toDouble(),
        diaVencimento: map['diaVencimento'] as int,
        categoriaId: map['categoriaId'] as int,
        ativo: (map['ativo'] as int) == 1,
        notificarAtivo: (map['notificarAtivo'] as int) == 1,
        diasAntecedencia: map['diasAntecedencia'] as int,
      );
      return GastoFixoComStatus(fixo: fixo, status: status);
    }).toList();
  }

  Future<void> marcarComoPago(int statusId, bool pago) async {
    final db = await _dbHelper.database;
    await db.update('gastos_fixos_status', {'pago': pago ? 1 : 0}, where: 'id = ?', whereArgs: [statusId]);
  }
}

/// Junta a definição do gasto fixo com o status daquele mês específico.
class GastoFixoComStatus {
  final GastoFixo fixo;
  final GastoFixoStatus status;

  GastoFixoComStatus({required this.fixo, required this.status});

  double get valor => fixo.valor;
  bool get pago => status.pago;
}
