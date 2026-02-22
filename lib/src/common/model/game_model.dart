import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'game_model.g.dart';

@JsonSerializable()
class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  @JsonKey(name: 'short_description')
  final String shortDescription;
  @JsonKey(name: 'game_url')
  final String? gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  @JsonKey(name: 'release_date')
  final String releaseDate;
  @JsonKey(name: 'freetogame_profile_url')
  final String? profileUrl;

  GameModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    this.profileUrl,
  });

  factory GameModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GameModel.fromJson(data);
  }

  factory GameModel.fromJson(Map<String, dynamic> json) =>
      _$GameModelFromJson(json);
  Map<String, dynamic> toJson() => _$GameModelToJson(this);
}
