import 'package:conceps/src/common/model/model.dart';
import 'package:conceps/src/common/repo/api_repository.dart';
import 'package:conceps/src/common/constants/api_constants.dart';
import 'package:logger/logger.dart';

class GameRepo {
  final ApiRepository _api = ApiRepository();
  final _log = Logger();

  Future<List<GameModel>> fetchGames() async {
    try {
      final response = await _api.get(ApiConstants.gamesEndpoint);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => GameModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load games');
      }
    } catch (e) {
      _log.e('Error fetching games: $e');
      rethrow;
    }
  }

  Future<GameModel> fetchGameDetails(int id) async {
    try {
      final response = await _api.get(
        ApiConstants.gameDetailsEndpoint,
        queryParameters: {'id': id},
      );
      if (response.statusCode == 200) {
        return GameModel.fromJson(response.data);
      } else {
        throw Exception('Failed to load game details');
      }
    } catch (e) {
      _log.e('Error fetching game details: $e');
      rethrow;
    }
  }
}
