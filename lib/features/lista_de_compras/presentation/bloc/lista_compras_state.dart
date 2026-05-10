import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/item_compra.dart';

part 'lista_compras_state.freezed.dart';

/// Estados do Bloc de Lista de Compras
@freezed
class ListaComprasState with _$ListaComprasState {
  /// Estado inicial
  const factory ListaComprasState.initial() = _Initial;

  /// Estado de carregamento
  const factory ListaComprasState.loading() = _Loading;

  /// Estado de sucesso com lista de itens
  const factory ListaComprasState.loaded({
    required List<ItemCompra> itens,
  }) = _Loaded;

  /// Estado de erro
  const factory ListaComprasState.error({
    required Failure failure,
  }) = _Error;
}
