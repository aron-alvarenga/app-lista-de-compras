import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/lista_de_compras/data/datasources/lista_compras_local_datasource.dart';
import '../../features/lista_de_compras/data/repositories/lista_compras_repository_impl.dart';
import '../../features/lista_de_compras/domain/repositories/lista_compras_repository.dart';
import '../../features/lista_de_compras/domain/usecases/adicionar_item.dart';
import '../../features/lista_de_compras/domain/usecases/atualizar_item.dart';
import '../../features/lista_de_compras/domain/usecases/get_itens.dart';
import '../../features/lista_de_compras/domain/usecases/remover_item.dart';
import '../../features/lista_de_compras/domain/usecases/toggle_comprado.dart';
import '../../features/lista_de_compras/domain/usecases/limpar_lista.dart';
import '../../features/lista_de_compras/presentation/bloc/lista_compras_bloc.dart';

/// Instância global do GetIt
final getIt = GetIt.instance;

/// Configura todas as dependências do aplicativo
Future<void> initDependencies() async {
  // Core - SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Features - Lista de Compras

  // Data Sources
  getIt.registerLazySingleton<ListaComprasLocalDataSource>(
    () => ListaComprasLocalDataSourceImpl(
      sharedPreferences: getIt(),
    ),
  );

  // Repository
  getIt.registerLazySingleton<ListaComprasRepository>(
    () => ListaComprasRepositoryImpl(
      localDataSource: getIt(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetItens(getIt()));
  getIt.registerLazySingleton(() => AdicionarItem(getIt()));
  getIt.registerLazySingleton(() => AtualizarItem(getIt()));
  getIt.registerLazySingleton(() => RemoverItem(getIt()));
  getIt.registerLazySingleton(() => ToggleComprado(getIt()));
  getIt.registerLazySingleton(() => LimparLista(getIt()));

  // Bloc
  getIt.registerFactory(
    () => ListaComprasBloc(
      getItens: getIt(),
      adicionarItem: getIt(),
      atualizarItem: getIt(),
      removerItem: getIt(),
      toggleComprado: getIt(),
      limparLista: getIt(),
    ),
  );
}
