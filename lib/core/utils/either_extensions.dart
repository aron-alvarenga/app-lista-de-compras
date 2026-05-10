import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import '../error/failures.dart';

/// Extensões para facilitar o trabalho com Either<Failure, T>
extension EitherExtensions<L extends Failure, R> on Either<L, R> {
  /// Obtém o valor Right
  R getRight() => (this as Right<L, R>).value;

  /// Obtém o valor Left
  L getLeft() => (this as Left<L, R>).value;

  /// Para uso na UI para mapear para diferentes widgets baseado em sucesso/falha
  Widget when({
    required Widget Function(L failure) failure,
    required Widget Function(R data) success,
  }) {
    return fold(
      (l) => failure(l),
      (r) => success(r),
    );
  }

  /// Simplifica operações encadeadas que podem falhar
  Either<L, T> flatMap<T>(Either<L, T> Function(R r) f) {
    return fold(
      (l) => Left(l),
      (r) => f(r),
    );
  }
}
