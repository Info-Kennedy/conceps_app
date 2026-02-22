import 'package:conceps/src/home/bloc/home_event.dart';
import 'package:conceps/src/home/bloc/home_state.dart';
import 'package:conceps/src/home/repo/home_repo.dart';
import 'package:conceps/src/common/services/error_mapper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepo repository;

  HomeBloc({required this.repository}) : super(const HomeInitial()) {
    on<FetchGamesEvent>((event, emit) async {
      emit(const HomeLoading());
      try {
        final games = await repository.fetchGames();
        emit(HomeLoaded(games));
      } catch (e) {
        emit(HomeError(ErrorMapper.map(e)));
      }
    });
  }
}
