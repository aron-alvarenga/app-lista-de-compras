import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/lista_compras_repository.dart';

/// Use case para limpar toda a lista de compras
class LimparLista {
  final ListaComprasRepository repository;

  LimparLista(this.repository);

  Future<Either<Failure, Unit>> call() async {
    return await repository.limparLista();
  }
}
