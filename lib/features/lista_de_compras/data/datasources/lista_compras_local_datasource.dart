import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item_compra_model.dart';

/// Interface do data source local
abstract class ListaComprasLocalDataSource {
  Future<List<ItemCompraModel>> getItens();
  Future<ItemCompraModel> adicionarItem(ItemCompraModel item);
  Future<ItemCompraModel> atualizarItem(ItemCompraModel item);
  Future<void> removerItem(String id);
  Future<ItemCompraModel> toggleComprado(String id);
  Future<void> limparLista();
}

/// Implementação do data source local usando SharedPreferences
class ListaComprasLocalDataSourceImpl implements ListaComprasLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _key = 'lista_compras_itens';

  ListaComprasLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<ItemCompraModel>> getItens() async {
    final jsonString = sharedPreferences.getString(_key);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((json) => ItemCompraModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<ItemCompraModel> adicionarItem(ItemCompraModel item) async {
    final itens = await getItens();
    itens.add(item);
    await _salvarItens(itens);
    return item;
  }

  @override
  Future<ItemCompraModel> atualizarItem(ItemCompraModel item) async {
    final itens = await getItens();
    final index = itens.indexWhere((i) => i.id == item.id);
    if (index == -1) {
      throw Exception('Item não encontrado');
    }
    itens[index] = item;
    await _salvarItens(itens);
    return item;
  }

  @override
  Future<void> removerItem(String id) async {
    final itens = await getItens();
    itens.removeWhere((item) => item.id == id);
    await _salvarItens(itens);
  }

  @override
  Future<ItemCompraModel> toggleComprado(String id) async {
    final itens = await getItens();
    final index = itens.indexWhere((item) => item.id == id);
    if (index == -1) {
      throw Exception('Item não encontrado');
    }
    final item = itens[index];
    final itemAtualizado = ItemCompraModel(
      id: item.id,
      nome: item.nome,
      quantidade: item.quantidade,
      preco: item.preco,
      comprado: !item.comprado,
    );
    itens[index] = itemAtualizado;
    await _salvarItens(itens);
    return itemAtualizado;
  }

  @override
  Future<void> limparLista() async {
    await sharedPreferences.remove(_key);
  }

  /// Salva a lista de itens no SharedPreferences
  Future<void> _salvarItens(List<ItemCompraModel> itens) async {
    final jsonList = itens.map((item) => item.toJson()).toList();
    final jsonString = json.encode(jsonList);
    await sharedPreferences.setString(_key, jsonString);
  }
}
