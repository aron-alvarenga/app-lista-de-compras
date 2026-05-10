import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/lista_compras_bloc.dart';
import '../bloc/lista_compras_event.dart';
import '../bloc/lista_compras_state.dart';
import '../widgets/item_compra_card.dart';
import '../widgets/resumo_financeiro.dart';
import '../widgets/formulario_item.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart' as core_error;
import '../../domain/entities/item_compra.dart';

/// Página principal da lista de compras
class ListaComprasPage extends StatelessWidget {
  const ListaComprasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Compras'),
        actions: [
          BlocBuilder<ListaComprasBloc, ListaComprasState>(
            builder: (context, state) {
              return state.maybeWhen(
                loaded: (itens) => itens.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.delete_sweep),
                        tooltip: 'Limpar Lista',
                        onPressed: () => _mostrarDialogoLimparLista(context),
                      )
                    : const SizedBox.shrink(),
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<ListaComprasBloc, ListaComprasState>(
        listener: (context, state) {
          state.maybeWhen(
            error: (failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message),
                  backgroundColor: Colors.red,
                ),
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          return state.when(
            initial: () {
              // Carrega os itens ao iniciar
              context.read<ListaComprasBloc>().add(
                    const ListaComprasEvent.carregarItens(),
                  );
              return const LoadingWidget();
            },
            loading: () => const LoadingWidget(),
            loaded: (itens) {
              if (itens.isEmpty) {
                return _buildEmptyState(context);
              }
              return _buildLista(context, itens);
            },
            error: (failure) => core_error.ErrorDisplayWidget(
              failure: failure,
              onRetry: () {
                context.read<ListaComprasBloc>().add(
                      const ListaComprasEvent.carregarItens(),
                    );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioAdicionar(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Item'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Sua lista está vazia',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toque no botão + para adicionar itens',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLista(BuildContext context, List<ItemCompra> itens) {
    return Column(
      children: [
        // Resumo Financeiro
        ResumoFinanceiro(itens: itens),
        // Lista de Itens
        Expanded(
          child: ListView.builder(
            itemCount: itens.length,
            itemBuilder: (context, index) {
              final item = itens[index];
              return ItemCompraCard(
                item: item,
                onToggleComprado: () {
                  context.read<ListaComprasBloc>().add(
                        ListaComprasEvent.toggleComprado(id: item.id),
                      );
                },
                onEditar: () => _mostrarFormularioEditar(context, item),
                onRemover: () => _mostrarDialogoRemover(context, item),
              );
            },
          ),
        ),
      ],
    );
  }

  void _mostrarFormularioAdicionar(BuildContext context) {
    final bloc = context.read<ListaComprasBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => BlocProvider.value(
        value: bloc,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
          ),
          child: FormularioItem(
            onSubmit: (nome, quantidade, preco) {
              bloc.add(
                ListaComprasEvent.adicionarItem(
                  nome: nome,
                  quantidade: quantidade,
                  preco: preco,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _mostrarFormularioEditar(BuildContext context, ItemCompra item) {
    final bloc = context.read<ListaComprasBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => BlocProvider.value(
        value: bloc,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
          ),
          child: FormularioItem(
            item: item,
            onSubmit: (nome, quantidade, preco) {
              final itemAtualizado = item.copyWith(
                nome: nome,
                quantidade: quantidade,
                preco: preco,
              );
              bloc.add(
                ListaComprasEvent.atualizarItem(item: itemAtualizado),
              );
            },
          ),
        ),
      ),
    );
  }

  void _mostrarDialogoRemover(BuildContext context, ItemCompra item) {
    final bloc = context.read<ListaComprasBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover Item'),
        content: Text('Deseja remover "${item.nome}" da lista?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              bloc.add(
                ListaComprasEvent.removerItem(id: item.id),
              );
              Navigator.of(dialogContext).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoLimparLista(BuildContext context) {
    final bloc = context.read<ListaComprasBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpar Lista'),
        content: const Text(
          'Deseja remover todos os itens da lista? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              bloc.add(
                const ListaComprasEvent.limparLista(),
              );
              Navigator.of(dialogContext).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Limpar Tudo'),
          ),
        ],
      ),
    );
  }
}
