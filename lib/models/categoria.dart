import 'package:flutter/material.dart';

/// Categoria de gasto fixo (ex: Moradia, Assinaturas).
/// Lista fixa por enquanto — igual ao app anterior, mantém consistência.
class Categoria {
  final int id;
  final String nome;
  final IconData icone;
  final Color cor;

  const Categoria({
    required this.id,
    required this.nome,
    required this.icone,
    required this.cor,
  });
}

class CategoriasPadrao {
  static const List<Categoria> lista = [
    Categoria(id: 1, nome: 'Moradia', icone: Icons.home, cor: Color(0xFF8D6E63)),
    Categoria(id: 2, nome: 'Assinaturas', icone: Icons.subscriptions, cor: Color(0xFF7E57C2)),
    Categoria(id: 3, nome: 'Contas de consumo', icone: Icons.bolt, cor: Color(0xFFFFA726)),
    Categoria(id: 4, nome: 'Transporte', icone: Icons.directions_car, cor: Color(0xFF42A5F5)),
    Categoria(id: 5, nome: 'Saúde', icone: Icons.local_hospital, cor: Color(0xFF66BB6A)),
    Categoria(id: 6, nome: 'Educação', icone: Icons.school, cor: Color(0xFF26A69A)),
    Categoria(id: 7, nome: 'Outros', icone: Icons.category, cor: Color(0xFF78909C)),
  ];

  static Categoria porId(int? id) {
    return lista.firstWhere(
      (c) => c.id == id,
      orElse: () => lista.last,
    );
  }
}
