/// Definição de um gasto fixo (ex: "Netflix, R$ 39,90, dia 10").
/// Cadastrado uma única vez; as ocorrências mensais ficam em
/// [GastoFixoStatus].
///
/// [notificarAtivo] e [diasAntecedencia] controlam a notificação:
/// - notificarAtivo = false → nunca notifica esse gasto
/// - diasAntecedencia = 0   → avisa só no dia do vencimento
/// - diasAntecedencia = 3   → avisa 3 dias antes + no dia do vencimento
class GastoFixo {
  final int? id;
  final String nome;
  final double valor;
  final int diaVencimento; // 1 a 31
  final int categoriaId;
  final bool ativo;
  final bool notificarAtivo;
  final int diasAntecedencia;

  const GastoFixo({
    this.id,
    required this.nome,
    required this.valor,
    required this.diaVencimento,
    required this.categoriaId,
    this.ativo = true,
    this.notificarAtivo = true,
    this.diasAntecedencia = 1,
  });

  GastoFixo copyWith({
    int? id,
    String? nome,
    double? valor,
    int? diaVencimento,
    int? categoriaId,
    bool? ativo,
    bool? notificarAtivo,
    int? diasAntecedencia,
  }) {
    return GastoFixo(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      valor: valor ?? this.valor,
      diaVencimento: diaVencimento ?? this.diaVencimento,
      categoriaId: categoriaId ?? this.categoriaId,
      ativo: ativo ?? this.ativo,
      notificarAtivo: notificarAtivo ?? this.notificarAtivo,
      diasAntecedencia: diasAntecedencia ?? this.diasAntecedencia,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'valor': valor,
      'diaVencimento': diaVencimento,
      'categoriaId': categoriaId,
      'ativo': ativo ? 1 : 0,
      'notificarAtivo': notificarAtivo ? 1 : 0,
      'diasAntecedencia': diasAntecedencia,
    };
  }

  factory GastoFixo.fromMap(Map<String, dynamic> map) {
    return GastoFixo(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      valor: (map['valor'] as num).toDouble(),
      diaVencimento: map['diaVencimento'] as int,
      categoriaId: map['categoriaId'] as int,
      ativo: (map['ativo'] as int) == 1,
      notificarAtivo: (map['notificarAtivo'] as int? ?? 1) == 1,
      diasAntecedencia: map['diasAntecedencia'] as int? ?? 1,
    );
  }
}
