import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_compra.dart';
import '../repositories/lista_compras_repository.dart';

/// Use case para adicionar um novo item
class AdicionarItem {
  final ListaComprasRepository repository;

  AdicionarItem(this.repository);

  Future<Either<Failure, ItemCompra>> call(ItemCompra item) async {
    // Validações básicas
    if (item.nome.trim().isEmpty) {
      return const Left(ValidationFailure('O nome do item não pode estar vazio'));
    }
    if (item.quantidade <= 0) {
      return const Left(ValidationFailure('A quantidade deve ser maior que zero'));
    }
    if (item.preco < 0) {
      return const Left(ValidationFailure('O preço não pode ser negativo'));
    }

    return await repository.adicionarItem(item);
  }
}
