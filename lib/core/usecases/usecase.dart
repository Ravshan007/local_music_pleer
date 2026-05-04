// lib/core/usecases/usecase.dart
import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// SOLID: Interface Segregation — har bir UseCase bitta vazifani bajaradi
/// DRY: Umumiy UseCase interfeysi
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Parametrsiz UseCase uchun
class NoParams {
  const NoParams();
}

/// Stream qaytaruvchi UseCase
abstract class StreamUseCase<Type, Params> {
  Stream<Either<Failure, Type>> call(Params params);
}
