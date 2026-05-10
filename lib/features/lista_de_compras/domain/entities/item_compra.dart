import 'package:equatable/equatable.dart';

/// Entidade que representa um item da lista de compras
class ItemCompra extends Equatable {
  final String id;
  final String nome;
  final double quantidade;
  final double preco;
  final bool comprado;

  const ItemCompra({
    required this.id,
    required this.nome,
    required this.quantidade,
    required this.preco,
    this.comprado = false,
  });

  /// Calcula o valor total do item (quantidade * preço)
  double get valorTotal => quantidade * preco;

  /// Cria uma cópia do item com campos modificados
  ItemCompra copyWith({
    String? id,
    String? nome,
    double? quantidade,
    double? preco,
    bool? comprado,
  }) {
    return ItemCompra(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      quantidade: quantidade ?? this.quantidade,
      preco: preco ?? this.preco,
      comprado: comprado ?? this.comprado,
    );
  }

  @override
  List<Object> get props => [id, nome, quantidade, preco, comprado];
}
