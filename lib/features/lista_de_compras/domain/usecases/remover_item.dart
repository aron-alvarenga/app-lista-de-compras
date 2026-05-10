import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/lista_compras_repository.dart';

/// Use case para remover um item da lista
class RemoverItem {
  final ListaComprasRepository repository;

  RemoverItem(this.repository);

  Future<Either<Failure, Unit>> call(String id) async {
    if (id.trim().isEmpty) {
      return const Left(ValidationFailure('O ID do item não pode estar vazio'));
    }

    return await repository.removerItem(id);
  }
}
