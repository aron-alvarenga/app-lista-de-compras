import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/item_compra.dart';

/// Widget de formulário para adicionar/editar item
class FormularioItem extends StatefulWidget {
  final ItemCompra? item;
  final Function(String nome, double quantidade, double preco) onSubmit;

  const FormularioItem({
    super.key,
    this.item,
    required this.onSubmit,
  });

  @override
  State<FormularioItem> createState() => _FormularioItemState();
}

class _FormularioItemState extends State<FormularioItem> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _quantidadeController;
  late TextEditingController _precoController;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.item?.nome ?? '');
    _quantidadeController = TextEditingController(
      text: widget.item?.quantidade.toStringAsFixed(2) ?? '1.00',
    );
    _precoController = TextEditingController(
      text: widget.item?.preco.toStringAsFixed(2) ?? '0.00',
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _quantidadeController.dispose();
    _precoController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final nome = _nomeController.text.trim();
      final quantidade = double.tryParse(_quantidadeController.text) ?? 0.0;
      final preco = double.tryParse(_precoController.text) ?? 0.0;

      widget.onSubmit(nome, quantidade, preco);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item == null ? 'Adicionar Item' : 'Editar Item',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do Item',
                hintText: 'Ex: Arroz, Feijão, etc.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.shopping_cart),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, insira o nome do item';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantidadeController,
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                hintText: 'Ex: 2.5',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, insira a quantidade';
                }
                final quantidade = double.tryParse(value);
                if (quantidade == null || quantidade <= 0) {
                  return 'A quantidade deve ser maior que zero';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _precoController,
              decoration: const InputDecoration(
                labelText: 'Preço Unitário',
                hintText: 'Ex: 5.99',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, insira o preço';
                }
                final preco = double.tryParse(value);
                if (preco == null || preco < 0) {
                  return 'O preço não pode ser negativo';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(widget.item == null ? 'Adicionar' : 'Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
