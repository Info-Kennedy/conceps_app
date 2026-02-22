import 'package:equatable/equatable.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object> get props => [];
}

class FetchGameDetailsEvent extends GameEvent {
  final int gameId;
  const FetchGameDetailsEvent(this.gameId);

  @override
  List<Object> get props => [gameId];
}
