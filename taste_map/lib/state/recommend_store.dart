import 'package:flutter/foundation.dart';

import '../models/place.dart';
import '../models/situation.dart';
import '../services/recommender.dart';

/// 홈 화면 상태: 선택한 상황과 그에 맞는 추천 목록.
class RecommendStore extends ChangeNotifier {
  RecommendStore({
    required this.userName,
    required this._taste,
    required this._places,
  });

  final String userName;
  final Map<String, double> _taste;
  final List<Place> _places;
  Situation _situation = Situation.basic;

  Situation get situation => _situation;

  List<Recommendation> get recommendations =>
      rankPlaces(_taste, _places, situation: _situation);

  /// 상황 칩을 바꾸면 즉시 다시 정렬한다 (PRD 9장 홈).
  void selectSituation(Situation situation) {
    if (_situation == situation) return;
    _situation = situation;
    notifyListeners();
  }
}
