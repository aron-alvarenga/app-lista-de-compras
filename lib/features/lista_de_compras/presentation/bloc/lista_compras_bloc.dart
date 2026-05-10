import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/item_compra.dart';
import '../../domain/usecases/adicionar_item.dart';
import '../../domain/usecases/atualizar_item.dart';
import '../../domain/usecases/get_itens.dart';
import '../../domain/usecases/remover_item.dart';
import '../../domain/usecases/toggle_comprado.dart';
import '../../domain/usecases/limpar_lista.dart';
import 'lista_compras_event.dart';
import 'lista_compras_state.dart';

/// Bloc para gerenciar o estado da lista de compras
class ListaComprasBloc extends Bloc<ListaComprasEvent, ListaComprasState> {
  final GetItens getItens;
  final AdicionarItem adicionarItem;
  final AtualizarItem atualizarItem;
  final RemoverItem removerItem;
  final ToggleComprado toggleComprado;
  final LimparLista limparLista;
  final Uuid uuid = const Uuid();

  ListaComprasBloc({
    required this.getItens,
    required this.adicionarItem,
    required this.atualizarItem,
    required this.removerItem,
    required this.toggleComprado,
    required this.limparLista,
  }) : super(const ListaComprasState.initial()) {
    on<ListaComprasEvent>(_onEvent);
  }

  Future<void> _onEvent(
    ListaComprasEvent event,
    Emitter<ListaComprasState> emit,
  ) async {
    await event.when(
      carregarItens: () => _onCarregarItens(emit),
      adicionarItem: (nome, quantidade, preco) => _onAdicionarItem(nome, quantidade, preco, emit),
      atualizarItem: (item) => _onAtualizarItem(item, emit),
      removerItem: (id) => _onRemoverItem(id, emit),
      toggleComprado: (id) => _onToggleComprado(id, emit),
      limparLista: () => _onLimparLista(emit),
    );
  }

  Future<void> _onCarregarItens(
    Emitter<ListaComprasState> emit,
  ) async {
    emit(const ListaComprasState.loading());
    final result = await getItens();
    result.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (itens) => emit(ListaComprasState.loaded(itens: itens)),
    );
  }

  Future<void> _onAdicionarItem(
    String nome,
    double quantidade,
    double preco,
    Emitter<ListaComprasState> emit,
  ) async {
    final novoItem = ItemCompra(
      id: uuid.v4(),
      nome: nome,
      quantidade: quantidade,
      preco: preco,
      comprado: false,
    );

    final result = await adicionarItem(novoItem);
    final failure = result.fold(
      (failure) => failure,
      (_) => null,
    );

    if (failure != null) {
      emit(ListaComprasState.error(failure: failure));
      return;
    }

    // Recarrega a lista após adicionar
    final listaResult = await getItens();
    listaResult.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (itens) => emit(ListaComprasState.loaded(itens: itens)),
    );
  }

  Future<void> _onAtualizarItem(
    ItemCompra item,
    Emitter<ListaComprasState> emit,
  ) async {
    final result = await atualizarItem(item);
    final failure = result.fold(
      (failure) => failure,
      (_) => null,
    );

    if (failure != null) {
      emit(ListaComprasState.error(failure: failure));
      return;
    }

    // Recarrega a lista após atualizar
    final listaResult = await getItens();
    listaResult.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (itens) => emit(ListaComprasState.loaded(itens: itens)),
    );
  }

  Future<void> _onRemoverItem(
    String id,
    Emitter<ListaComprasState> emit,
  ) async {
    final result = await removerItem(id);
    final failure = result.fold(
      (failure) => failure,
      (_) => null,
    );

    if (failure != null) {
      emit(ListaComprasState.error(failure: failure));
      return;
    }

    // Recarrega a lista após remover
    final listaResult = await getItens();
    listaResult.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (itens) => emit(ListaComprasState.loaded(itens: itens)),
    );
  }

  Future<void> _onToggleComprado(
    String id,
    Emitter<ListaComprasState> emit,
  ) async {
    final result = await toggleComprado(id);
    final failure = result.fold(
      (failure) => failure,
      (_) => null,
    );

    if (failure != null) {
      emit(ListaComprasState.error(failure: failure));
      return;
    }

    // Recarrega a lista após toggle
    final listaResult = await getItens();
    listaResult.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (itens) => emit(ListaComprasState.loaded(itens: itens)),
    );
  }

  Future<void> _onLimparLista(
    Emitter<ListaComprasState> emit,
  ) async {
    final result = await limparLista();
    result.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (_) => emit(const ListaComprasState.loaded(itens: [])),
    );
  }
}
