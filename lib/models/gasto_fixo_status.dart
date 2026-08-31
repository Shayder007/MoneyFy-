/// Ocorrência de um [GastoFixo] em um mês específico.
/// mesReferencia usa o formato 'YYYY-MM' (ex: '2026-08').
class GastoFixoStatus {
  final int? id;
  final int gastoFixoId;
  final String mesReferencia;
  final bool pago;

  const GastoFixoStatus({
    this.id,
    required this.gastoFixoId,
    required this.mesReferencia,
    this.pago = false,
  });

  GastoFixoStatus copyWith({
    int? id,
    int? gastoFixoId,
    String? mesReferencia,
    bool? pago,
  }) {
    return GastoFixoStatus(
      id: id ?? this.id,
      gastoFixoId: gastoFixoId ?? this.gastoFixoId,
      mesReferencia: mesReferencia ?? this.mesReferencia,
      pago: pago ?? this.pago,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gastoFixoId': gastoFixoId,
      'mesReferencia': mesReferencia,
      'pago': pago ? 1 : 0,
    };
  }

  factory GastoFixoStatus.fromMap(Map<String, dynamic> map) {
    return GastoFixoStatus(
      id: map['id'] as int?,
      gastoFixoId: map['gastoFixoId'] as int,
      mesReferencia: map['mesReferencia'] as String,
      pago: (map['pago'] as int) == 1,
    );
  }
}
