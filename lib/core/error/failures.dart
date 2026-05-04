// lib/core/error/failures.dart
import 'package:equatable/equatable.dart';

/// Base failure class — SOLID: Open/Closed Principle
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Permission denied failure
class PermissionFailure extends Failure {
  const PermissionFailure() : super('Musiqa fayllariga ruxsat berilmagan');
}

/// Storage read error
class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Musiqa fayllarini o\'qishda xatolik']);
}

/// Player related failure
class PlayerFailure extends Failure {
  const PlayerFailure([super.message = 'Pleer xatoligi yuz berdi']);
}

/// No songs found
class EmptySongsFailure extends Failure {
  const EmptySongsFailure() : super('Qurilmada musiqa topilmadi');
}
