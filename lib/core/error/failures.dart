import 'package:equatable/equatable.dart';

/// Classe base para todos os tipos de falhas
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Falha relacionada ao servidor
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Erro no servidor']) : super(message);
}

/// Falha relacionada ao cache/local storage
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Erro no armazenamento local'])
      : super(message);
}

/// Falha relacionada à rede
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Erro de conexão']) : super(message);
}

/// Falha relacionada à validação
class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validação falhou'])
      : super(message);
}
