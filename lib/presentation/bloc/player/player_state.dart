part of 'player_bloc.dart';

class PlayerBlocState extends Equatable {
  final PlayerStateEntity playerState;
  final String? errorMessage;

  const PlayerBlocState({
    this.playerState = const PlayerStateEntity(),
    this.errorMessage,
  });

  bool get hasError => errorMessage != null;

  PlayerBlocState copyWith({
    PlayerStateEntity? playerState,
    String? errorMessage,
  }) {
    return PlayerBlocState(
      playerState: playerState ?? this.playerState,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [playerState, errorMessage];
}
