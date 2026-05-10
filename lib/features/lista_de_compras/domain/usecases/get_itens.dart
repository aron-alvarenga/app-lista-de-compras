import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_compra.dart';
import '../repositories/lista_compras_repository.dart';

/// Use case para obter todos os itens da lista
class GetItens {
  final ListaComprasRepository repository;

  GetItens(this.repository);

  Future<Either<Failure, List<ItemCompra>>> call() async {
    return await repository.getItens();
  }
}
