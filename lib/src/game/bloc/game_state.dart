import 'package:conceps/src/common/model/model.dart';
import 'package:equatable/equatable.dart';

abstract class GameState extends Equatable {
  const GameState();

  @override
  List<Object> get props => [];
}

class GameInitial extends GameState {
  const GameInitial();
}

class GameLoading extends GameState {
  const GameLoading();
}

class GameLoaded extends GameState {
  final List<GameModel> games;
  const GameLoaded(this.games);

  @override
  List<Object> get props => [games];
}

class GameError extends GameState {
  final String message;
  const GameError(this.message);

  @override
  List<Object> get props => [message];
}
