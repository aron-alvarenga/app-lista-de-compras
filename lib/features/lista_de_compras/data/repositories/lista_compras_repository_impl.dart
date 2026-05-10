import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/item_compra.dart';
import '../../domain/repositories/lista_compras_repository.dart';
import '../datasources/lista_compras_local_datasource.dart';
import '../models/item_compra_model.dart';

/// Implementação do repositório de lista de compras
class ListaComprasRepositoryImpl implements ListaComprasRepository {
  final ListaComprasLocalDataSource localDataSource;

  ListaComprasRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ItemCompra>>> getItens() async {
    try {
      final itens = await localDataSource.getItens();
      return Right(itens.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Erro ao buscar itens: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ItemCompra>> adicionarItem(ItemCompra item) async {
    try {
      final model = ItemCompraModel.fromEntity(item);
      final itemSalvo = await localDataSource.adicionarItem(model);
      return Right(itemSalvo.toEntity());
    } catch (e) {
      return Left(CacheFailure('Erro ao adicionar item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ItemCompra>> atualizarItem(ItemCompra item) async {
    try {
      final model = ItemCompraModel.fromEntity(item);
      final itemAtualizado = await localDataSource.atualizarItem(model);
      return Right(itemAtualizado.toEntity());
    } catch (e) {
      return Left(CacheFailure('Erro ao atualizar item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removerItem(String id) async {
    try {
      await localDataSource.removerItem(id);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Erro ao remover item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ItemCompra>> toggleComprado(String id) async {
    try {
      final itemAtualizado = await localDataSource.toggleComprado(id);
      return Right(itemAtualizado.toEntity());
    } catch (e) {
      return Left(
          CacheFailure('Erro ao atualizar status do item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> limparLista() async {
    try {
      await localDataSource.limparLista();
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Erro ao limpar lista: ${e.toString()}'));
    }
  }
}
