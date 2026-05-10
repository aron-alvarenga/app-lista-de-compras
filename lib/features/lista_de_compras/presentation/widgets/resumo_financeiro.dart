import 'package:flutter/material.dart';
import '../../domain/entities/item_compra.dart';

/// Widget que exibe o resumo financeiro da lista
class ResumoFinanceiro extends StatelessWidget {
  final List<ItemCompra> itens;

  const ResumoFinanceiro({
    super.key,
    required this.itens,
  });

  /// Calcula o valor total de todos os itens
  double get valorTotal {
    return itens.fold(0.0, (sum, item) => sum + item.valorTotal);
  }

  /// Calcula o valor total dos itens comprados
  double get valorGasto {
    return itens
        .where((item) => item.comprado)
        .fold(0.0, (sum, item) => sum + item.valorTotal);
  }

  /// Calcula o valor restante a ser gasto
  double get valorRestante {
    return valorTotal - valorGasto;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumo Financeiro',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 16),
            _buildLinhaResumo(
              context,
              'Valor Total',
              valorTotal,
              Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: 8),
            _buildLinhaResumo(
              context,
              'Valor Gasto',
              valorGasto,
              Colors.green[700]!,
            ),
            const SizedBox(height: 8),
            _buildLinhaResumo(
              context,
              'Valor Restante',
              valorRestante,
              Colors.orange[700]!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinhaResumo(
    BuildContext context,
    String label,
    double valor,
    Color cor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: cor,
                fontWeight: FontWeight.w500,
              ),
        ),
        Text(
          'R\$ ${valor.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: cor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
        ),
      ],
    );
  }
}
