import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_compra.dart';

/// Interface do repositório para gerenciar lista de compras
abstract class ListaComprasRepository {
  /// Obtém todos os itens da lista
  Future<Either<Failure, List<ItemCompra>>> getItens();

  /// Adiciona um novo item à lista
  Future<Either<Failure, ItemCompra>> adicionarItem(ItemCompra item);

  /// Atualiza um item existente
  Future<Either<Failure, ItemCompra>> atualizarItem(ItemCompra item);

  /// Remove um item da lista
  Future<Either<Failure, Unit>> removerItem(String id);

  /// Marca/desmarca um item como comprado
  Future<Either<Failure, ItemCompra>> toggleComprado(String id);

  /// Remove todos os itens
  Future<Either<Failure, Unit>> limparLista();
}
