import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/item_compra.dart';

part 'item_compra_model.g.dart';

/// Model de dados para ItemCompra (DTO)
@JsonSerializable()
class ItemCompraModel extends ItemCompra {
  const ItemCompraModel({
    required super.id,
    required super.nome,
    required super.quantidade,
    required super.preco,
    super.comprado = false,
  });

  /// Converte de JSON para ItemCompraModel
  factory ItemCompraModel.fromJson(Map<String, dynamic> json) =>
      _$ItemCompraModelFromJson(json);

  /// Converte ItemCompraModel para JSON
  Map<String, dynamic> toJson() => _$ItemCompraModelToJson(this);

  /// Converte de entidade para model
  factory ItemCompraModel.fromEntity(ItemCompra item) {
    return ItemCompraModel(
      id: item.id,
      nome: item.nome,
      quantidade: item.quantidade,
      preco: item.preco,
      comprado: item.comprado,
    );
  }

  /// Converte de model para entidade
  ItemCompra toEntity() {
    return ItemCompra(
      id: id,
      nome: nome,
      quantidade: quantidade,
      preco: preco,
      comprado: comprado,
    );
  }
}
