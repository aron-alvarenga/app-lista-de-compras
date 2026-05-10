import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_compra.dart';
import '../repositories/lista_compras_repository.dart';

/// Use case para marcar/desmarcar um item como comprado
class ToggleComprado {
  final ListaComprasRepository repository;

  ToggleComprado(this.repository);

  Future<Either<Failure, ItemCompra>> call(String id) async {
    if (id.trim().isEmpty) {
      return const Left(ValidationFailure('O ID do item não pode estar vazio'));
    }

    return await repository.toggleComprado(id);
  }
}
