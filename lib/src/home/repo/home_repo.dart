import 'package:conceps/src/common/model/model.dart';
import 'package:conceps/src/common/repo/api_repository.dart';
import 'package:conceps/src/common/constants/api_constants.dart';

class HomeRepo {
  final ApiRepository _api = ApiRepository();

  Future<List<GameModel>> fetchGames() async {
    try {
      final response = await _api.get(ApiConstants.gamesEndpoint);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => GameModel.fromJson(json)).toList();
      } else {
        return _getFallbackData();
      }
    } catch (e) {
      return _getFallbackData();
    }
  }

  List<GameModel> _getFallbackData() {
    return [
      GameModel(
        id: 1,
        title: "Overwatch 2",
        thumbnail: "https://www.freetogame.com/g/540/thumbnail.jpg",
        shortDescription:
            "A team-based action game set in the optimistic future.",
        genre: "Shooter",
        platform: "PC (Windows)",
        publisher: "Activision Blizzard",
        developer: "Blizzard Entertainment",
        releaseDate: "2022-10-04",
      ),
      GameModel(
        id: 2,
        title: "Diablo Immortal",
        thumbnail: "https://www.freetogame.com/g/521/thumbnail.jpg",
        shortDescription: "A mobile-first ARPG in the Diablo universe.",
        genre: "MMORPG",
        platform: "PC (Windows), Android, iOS",
        publisher: "Blizzard Entertainment",
        developer: "Blizzard Entertainment",
        releaseDate: "2022-06-02",
      ),
    ];
  }
}
