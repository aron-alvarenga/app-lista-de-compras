import 'package:flutter/material.dart';
import '../../domain/entities/item_compra.dart';

/// Widget que exibe um card de item da lista de compras
class ItemCompraCard extends StatelessWidget {
  final ItemCompra item;
  final VoidCallback onToggleComprado;
  final VoidCallback onEditar;
  final VoidCallback onRemover;

  const ItemCompraCard({
    super.key,
    required this.item,
    required this.onToggleComprado,
    required this.onEditar,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onToggleComprado,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              Checkbox(
                value: item.comprado,
                onChanged: (_) => onToggleComprado(),
              ),
              const SizedBox(width: 8),
              // Informações do item
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nome,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: item.comprado
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: item.comprado
                            ? Colors.grey
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.quantidade.toStringAsFixed(2)} x R\$ ${item.preco.toStringAsFixed(2)} = R\$ ${item.valorTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: item.comprado
                            ? Colors.grey
                            : Colors.grey[600],
                        decoration: item.comprado
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              // Botões de ação
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: onEditar,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: onRemover,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
