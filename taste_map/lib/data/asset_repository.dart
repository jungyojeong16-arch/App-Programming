import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/place.dart';
import '../models/worldcup_candidate.dart';

const String kPlacesAsset = 'assets/places.json';
const String kWorldcupAsset = 'assets/worldcup.json';

/// places.json 문자열을 가게 목록으로 바꾼다.
List<Place> parsePlaces(String source) => [
      for (final item in jsonDecode(source) as List<dynamic>)
        Place.fromJson(item as Map<String, dynamic>),
    ];

/// worldcup.json 문자열을 월드컵 후보 목록으로 바꾼다.
List<WorldcupCandidate> parseWorldcup(String source) => [
      for (final item in jsonDecode(source) as List<dynamic>)
        WorldcupCandidate.fromJson(item as Map<String, dynamic>),
    ];

/// 앱에 내장된 가게·월드컵 데이터를 읽는다. (MVP는 서버 없이 assets만 쓴다.)
class AssetRepository {
  AssetRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<Place>> loadPlaces() async => parsePlaces(await _bundle.loadString(kPlacesAsset));

  Future<List<WorldcupCandidate>> loadWorldcup() async =>
      parseWorldcup(await _bundle.loadString(kWorldcupAsset));
}
