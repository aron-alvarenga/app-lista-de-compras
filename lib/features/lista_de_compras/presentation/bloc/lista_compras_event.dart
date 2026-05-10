import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/item_compra.dart';

part 'lista_compras_event.freezed.dart';

/// Eventos do Bloc de Lista de Compras
@freezed
class ListaComprasEvent with _$ListaComprasEvent {
  /// Carrega todos os itens da lista
  const factory ListaComprasEvent.carregarItens() = _CarregarItens;

  /// Adiciona um novo item
  const factory ListaComprasEvent.adicionarItem({
    required String nome,
    required double quantidade,
    required double preco,
  }) = _AdicionarItem;

  /// Atualiza um item existente
  const factory ListaComprasEvent.atualizarItem({
    required ItemCompra item,
  }) = _AtualizarItem;

  /// Remove um item
  const factory ListaComprasEvent.removerItem({
    required String id,
  }) = _RemoverItem;

  /// Marca/desmarca um item como comprado
  const factory ListaComprasEvent.toggleComprado({
    required String id,
  }) = _ToggleComprado;

  /// Limpa toda a lista
  const factory ListaComprasEvent.limparLista() = _LimparLista;
}
