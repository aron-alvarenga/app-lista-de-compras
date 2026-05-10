# Manual Técnico - Lista de Compras

## 📋 Índice

1. [Arquitetura](#arquitetura)
2. [Estrutura de Camadas](#estrutura-de-camadas)
3. [Padrões de Design](#padrões-de-design)
4. [Implementação Detalhada](#implementação-detalhada)
5. [Gerenciamento de Estado](#gerenciamento-de-estado)
6. [Tratamento de Erros](#tratamento-de-erros)
7. [Dependency Injection](#dependency-injection)
8. [Persistência de Dados](#persistência-de-dados)
9. [Testes](#testes)
10. [Convenções de Código](#convenções-de-código)

---

## 🏗️ Arquitetura

### Clean Architecture

O projeto implementa **Clean Architecture** com três camadas principais:

```
┌─────────────────────────────────────┐
│     Presentation Layer              │
│  (UI, Bloc, Widgets, Pages)         │
└──────────────┬──────────────────────┘
               │ depende de
┌──────────────▼──────────────────────┐
│        Domain Layer                  │
│  (Entities, Use Cases, Interfaces)  │
└──────────────┬──────────────────────┘
               │ depende de
┌──────────────▼──────────────────────┐
│         Data Layer                   │
│  (Models, DataSources, Repositories) │
└─────────────────────────────────────┘
```

### Princípios Aplicados

1. **Dependency Rule**: Dependências sempre apontam para dentro
2. **Separation of Concerns**: Cada camada tem responsabilidade única
3. **Independence**: Domain layer não depende de frameworks
4. **Testability**: Cada camada pode ser testada isoladamente

### Feature-First Organization

Organização por funcionalidades em vez de camadas técnicas:

```
lib/
├── core/                          # Código compartilhado
│   ├── di/                        # Dependency Injection
│   ├── error/                     # Failures e tratamento de erros
│   ├── utils/                     # Extensões e utilitários
│   └── widgets/                    # Widgets reutilizáveis
│
├── features/                       # Funcionalidades
│   └── lista_de_compras/          # Feature: Lista de Compras
│       ├── data/                  # Implementação da camada de dados
│       │   ├── datasources/       # Fontes de dados
│       │   ├── models/            # DTOs
│       │   └── repositories/      # Implementação de repositórios
│       │
│       ├── domain/                # Lógica de negócio
│       │   ├── entities/          # Entidades de domínio
│       │   ├── repositories/      # Interfaces de repositórios
│       │   └── usecases/          # Casos de uso
│       │
│       └── presentation/          # Interface do usuário
│           ├── bloc/              # Gerenciamento de estado
│           ├── pages/             # Telas
│           └── widgets/           # Widgets específicos
│
└── main.dart
```

---

## 📐 Estrutura de Camadas

### 1. Domain Layer (Domínio)

**Responsabilidade**: Contém a lógica de negócio pura, sem dependências externas.

#### Entities (Entidades)

```dart
class ItemCompra extends Equatable {
  final String id;
  final String nome;
  final double quantidade;
  final double preco;
  final bool comprado;

  double get valorTotal => quantidade * preco;
}
```

**Características**:
- Objetos de negócio puros
- Sem dependências de frameworks
- Imutáveis quando possível
- Contêm lógica de domínio (ex: `valorTotal`)

#### Repository Interfaces

```dart
abstract class ListaComprasRepository {
  Future<Either<Failure, List<ItemCompra>>> getItens();
  Future<Either<Failure, ItemCompra>> adicionarItem(ItemCompra item);
  // ...
}
```

**Características**:
- Definem contratos de acesso a dados
- Retornam `Either<Failure, T>` para tratamento funcional de erros
- Independentes de implementação

#### Use Cases (Casos de Uso)

```dart
class AdicionarItem {
  final ListaComprasRepository repository;

  Future<Either<Failure, ItemCompra>> call(ItemCompra item) async {
    // Validações de negócio
    if (item.nome.trim().isEmpty) {
      return const Left(ValidationFailure('Nome não pode estar vazio'));
    }
    return await repository.adicionarItem(item);
  }
}
```

**Características**:
- Encapsulam lógica de negócio
- Um caso de uso = uma operação
- Validações de domínio
- Reutilizáveis

### 2. Data Layer (Dados)

**Responsabilidade**: Implementa acesso a dados e conversão entre modelos.

#### Models (DTOs)

```dart
@JsonSerializable()
class ItemCompraModel extends ItemCompra {
  factory ItemCompraModel.fromJson(Map<String, dynamic> json) =>
      _$ItemCompraModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ItemCompraModelToJson(this);
  
  factory ItemCompraModel.fromEntity(ItemCompra item) { /* ... */ }
  ItemCompra toEntity() { /* ... */ }
}
```

**Características**:
- Herdam de entidades de domínio
- Serialização JSON
- Conversão entre camadas

#### Data Sources

```dart
abstract class ListaComprasLocalDataSource {
  Future<List<ItemCompraModel>> getItens();
  Future<ItemCompraModel> adicionarItem(ItemCompraModel item);
  // ...
}
```

**Características**:
- Abstração de fontes de dados
- Implementação específica (SharedPreferences, API, etc.)
- Retornam models, não entities

#### Repository Implementation

```dart
class ListaComprasRepositoryImpl implements ListaComprasRepository {
  final ListaComprasLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<ItemCompra>>> getItens() async {
    try {
      final itens = await localDataSource.getItens();
      return Right(itens.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Erro ao buscar itens'));
    }
  }
}
```

**Características**:
- Implementa interfaces do domain
- Converte models para entities
- Trata exceções e retorna Failures
- Pode combinar múltiplas fontes de dados

### 3. Presentation Layer (Apresentação)

**Responsabilidade**: Interface do usuário e gerenciamento de estado.

#### Bloc (Gerenciamento de Estado)

```dart
class ListaComprasBloc extends Bloc<ListaComprasEvent, ListaComprasState> {
  final GetItens getItens;
  final AdicionarItem adicionarItem;
  // ...

  Future<void> _onAdicionarItem(
    _AdicionarItem event,
    Emitter<ListaComprasState> emit,
  ) async {
    final novoItem = ItemCompra(/* ... */);
    final result = await adicionarItem(novoItem);
    result.fold(
      (failure) => emit(ListaComprasState.error(failure: failure)),
      (_) async {
        final listaResult = await getItens();
        // Atualiza estado com nova lista
      },
    );
  }
}
```

**Características**:
- Usa use cases, não repositórios diretamente
- Estados imutáveis com Freezed
- Eventos tipados
- Tratamento de erros

#### States e Events (Freezed)

```dart
@freezed
class ListaComprasState with _$ListaComprasState {
  const factory ListaComprasState.initial() = _Initial;
  const factory ListaComprasState.loading() = _Loading;
  const factory ListaComprasState.loaded({
    required List<ItemCompra> itens,
  }) = _Loaded;
  const factory ListaComprasState.error({
    required Failure failure,
  }) = _Error;
}
```

**Características**:
- Union types para estados
- Pattern matching com `when`/`maybeWhen`
- Imutabilidade garantida
- Código gerado automaticamente

---

## 🎨 Padrões de Design

### Repository Pattern

Abstrai acesso a dados, permitindo trocar implementações:

```dart
// Interface no domain
abstract class ListaComprasRepository { /* ... */ }

// Implementação no data
class ListaComprasRepositoryImpl implements ListaComprasRepository { /* ... */ }
```

### Use Case Pattern

Encapsula lógica de negócio em operações específicas:

```dart
class GetItens {
  final ListaComprasRepository repository;
  Future<Either<Failure, List<ItemCompra>>> call() async { /* ... */ }
}
```

### BLoC Pattern

Separa lógica de negócio da UI:

```
UI → Event → Bloc → Use Case → Repository → Data Source
                    ↓
                  State → UI
```

### Dependency Injection

Inversão de controle com GetIt:

```dart
// Registro
getIt.registerLazySingleton<ListaComprasRepository>(
  () => ListaComprasRepositoryImpl(localDataSource: getIt()),
);

// Uso
final repository = getIt<ListaComprasRepository>();
```

---

## 🔄 Gerenciamento de Estado

### Fluxo de Dados

```
1. Usuário interage → UI dispara Event
2. Bloc recebe Event → Processa via Use Case
3. Use Case valida → Chama Repository
4. Repository acessa → Data Source
5. Dados retornam → Repository converte para Entity
6. Use Case retorna → Either<Failure, Success>
7. Bloc emite → Novo State
8. UI reage → Atualiza interface
```

### Estados do Bloc

- **Initial**: Estado inicial, antes de qualquer ação
- **Loading**: Operação em andamento
- **Loaded**: Dados carregados com sucesso
- **Error**: Erro ocorreu, contém Failure

### Eventos do Bloc

- `carregarItens()`: Carrega todos os itens
- `adicionarItem(...)`: Adiciona novo item
- `atualizarItem(...)`: Atualiza item existente
- `removerItem(id)`: Remove item
- `toggleComprado(id)`: Marca/desmarca como comprado
- `limparLista()`: Remove todos os itens

---

## ⚠️ Tratamento de Erros

### Failures (Falhas)

Hierarquia de falhas:

```dart
abstract class Failure extends Equatable {
  final String message;
}

class ServerFailure extends Failure { /* ... */ }
class CacheFailure extends Failure { /* ... */ }
class NetworkFailure extends Failure { /* ... */ }
class ValidationFailure extends Failure { /* ... */ }
```

### Either Pattern (Dartz)

Tratamento funcional de erros:

```dart
Future<Either<Failure, ItemCompra>> adicionarItem(ItemCompra item) async {
  try {
    final result = await repository.adicionarItem(item);
    return Right(result);
  } catch (e) {
    return Left(CacheFailure('Erro: ${e.toString()}'));
  }
}
```

### Uso na UI

```dart
result.fold(
  (failure) => emit(ListaComprasState.error(failure: failure)),
  (data) => emit(ListaComprasState.loaded(itens: data)),
);
```

---

## 💉 Dependency Injection

### Configuração (GetIt)

```dart
final getIt = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Data Sources
  getIt.registerLazySingleton<ListaComprasLocalDataSource>(
    () => ListaComprasLocalDataSourceImpl(sharedPreferences: getIt()),
  );

  // Repositories
  getIt.registerLazySingleton<ListaComprasRepository>(
    () => ListaComprasRepositoryImpl(localDataSource: getIt()),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetItens(getIt()));
  getIt.registerLazySingleton(() => AdicionarItem(getIt()));

  // Bloc (Factory para nova instância a cada uso)
  getIt.registerFactory(
    () => ListaComprasBloc(
      getItens: getIt(),
      adicionarItem: getIt(),
      // ...
    ),
  );
}
```

### Tipos de Registro

- **LazySingleton**: Uma instância criada sob demanda e reutilizada
- **Factory**: Nova instância a cada chamada (útil para Blocs)

---

## 💾 Persistência de Dados

### SharedPreferences

Armazenamento local chave-valor:

```dart
class ListaComprasLocalDataSourceImpl {
  final SharedPreferences sharedPreferences;
  static const String _key = 'lista_compras_itens';

  Future<List<ItemCompraModel>> getItens() async {
    final jsonString = sharedPreferences.getString(_key);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList
        .map((json) => ItemCompraModel.fromJson(json))
        .toList();
  }

  Future<void> _salvarItens(List<ItemCompraModel> itens) async {
    final jsonList = itens.map((item) => item.toJson()).toList();
    final jsonString = json.encode(jsonList);
    await sharedPreferences.setString(_key, jsonString);
  }
}
```

### Serialização JSON

Model com anotações:

```dart
@JsonSerializable()
class ItemCompraModel extends ItemCompra {
  factory ItemCompraModel.fromJson(Map<String, dynamic> json) =>
      _$ItemCompraModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ItemCompraModelToJson(this);
}
```

Geração de código:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 🧪 Testes

### Estrutura de Testes

```
test/
├── features/
│   └── lista_de_compras/
│       ├── data/
│       │   ├── datasources/
│       │   └── repositories/
│       ├── domain/
│       │   └── usecases/
│       └── presentation/
│           └── bloc/
└── core/
```

### Exemplo: Teste de Use Case

```dart
void main() {
  late AdicionarItem useCase;
  late MockListaComprasRepository mockRepository;

  setUp(() {
    mockRepository = MockListaComprasRepository();
    useCase = AdicionarItem(mockRepository);
  });

  test('deve retornar item quando adicionado com sucesso', () async {
    // Arrange
    final item = ItemCompra(/* ... */);
    when(mockRepository.adicionarItem(any))
        .thenAnswer((_) async => Right(item));

    // Act
    final result = await useCase(item);

    // Assert
    expect(result, Right(item));
    verify(mockRepository.adicionarItem(item));
  });
}
```

### Exemplo: Teste de Bloc

```dart
void main() {
  late ListaComprasBloc bloc;
  late MockGetItens mockGetItens;
  late MockAdicionarItem mockAdicionarItem;

  setUp(() {
    mockGetItens = MockGetItens();
    mockAdicionarItem = MockAdicionarItem();
    bloc = ListaComprasBloc(
      getItens: mockGetItens,
      adicionarItem: mockAdicionarItem,
      // ...
    );
  });

  blocTest<ListaComprasBloc, ListaComprasState>(
    'emite [loading, loaded] quando carrega itens com sucesso',
    build: () {
      when(() => mockGetItens())
          .thenAnswer((_) async => Right([tItem]));
      return bloc;
    },
    act: (bloc) => bloc.add(const ListaComprasEvent.carregarItens()),
    expect: () => [
      const ListaComprasState.loading(),
      ListaComprasState.loaded(itens: [tItem]),
    ],
  );
}
```

---

## 📝 Convenções de Código

### Nomenclatura

- **Classes**: PascalCase (`ItemCompra`, `ListaComprasBloc`)
- **Variáveis/Métodos**: camelCase (`getItens`, `adicionarItem`)
- **Constantes**: camelCase com `const` (`const _key = 'lista_compras'`)
- **Arquivos**: snake_case (`lista_compras_bloc.dart`)

### Estrutura de Arquivos

- Um arquivo = uma classe principal
- Nome do arquivo = nome da classe (snake_case)
- Imports organizados: Flutter → Packages → Relativos

### Documentação

- Comentários para lógica complexa
- Documentação em português
- Doc comments para APIs públicas

### Validações

- Validações de domínio nos Use Cases
- Validações de UI nos formulários
- Mensagens de erro amigáveis

---

## 🔧 Geração de Código

### Freezed (Estados e Eventos)

```dart
@freezed
class ListaComprasState with _$ListaComprasState {
  const factory ListaComprasState.loaded({
    required List<ItemCompra> itens,
  }) = _Loaded;
}
```

Gera: `lista_compras_state.freezed.dart`

### JSON Serializable (Models)

```dart
@JsonSerializable()
class ItemCompraModel extends ItemCompra {
  factory ItemCompraModel.fromJson(Map<String, dynamic> json) =>
      _$ItemCompraModelFromJson(json);
}
```

Gera: `item_compra_model.g.dart`

### Comando

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📚 Referências

- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter BLoC](https://bloclibrary.dev/)
- [Dartz](https://pub.dev/packages/dartz)
- [Freezed](https://pub.dev/packages/freezed)
- [GetIt](https://pub.dev/packages/get_it)

---

**Versão**: 1.0.0  
**Última atualização**: 2025
