import 'package:conceps/src/game/bloc/game_event.dart';
import 'package:conceps/src/game/bloc/game_state.dart';
import 'package:conceps/src/game/repo/game_repo.dart';
import 'package:conceps/src/common/services/error_mapper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameRepo repository;

  GameBloc({required this.repository}) : super(const GameInitial()) {
    on<FetchGameDetailsEvent>((event, emit) async {
      emit(const GameLoading());
      try {
        final game = await repository.fetchGameDetails(event.gameId);
        emit(GameLoaded([game]));
      } catch (e) {
        emit(GameError(ErrorMapper.map(e)));
      }
    });
  }
}
