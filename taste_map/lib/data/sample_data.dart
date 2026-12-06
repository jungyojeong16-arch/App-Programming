import '../models/place.dart';

/// 페르소나 준교의 취향 (PRD 3장). 공부할 조용한 곳과 단 것을 좋아하고 저렴한 곳을 선호한다.
const Map<String, double> junkyoTaste = {
  'spicy': 0.5, 'sweet': 0.7, 'salty': 0.5, 'novel': 0.5, 'light': 0.5, 'quiet': 0.9,
  'aesthetic': 0.3, 'solo': 0.5, 'work': 0.9, 'price': 0.2, 'portion': 0.5, 'noWait': 0.5,
};

/// 학교 주변 가상 가게 3곳.
const List<Place> samplePlaces = [
  Place(
    id: 'cafe_a',
    name: '카페 A',
    category: '카페',
    distanceKm: 0.8,
    walkMinutes: 10,
    attributes: {
      'spicy': 0.0, 'sweet': 0.6, 'salty': 0.2, 'novel': 0.2, 'light': 0.5, 'quiet': 0.8,
      'aesthetic': 0.4, 'solo': 0.9, 'work': 0.9, 'price': 0.3, 'portion': 0.5, 'noWait': 1.0,
    },
  ),
  Place(
    id: 'cafe_b',
    name: '카페 B',
    category: '디저트',
    distanceKm: 0.3,
    walkMinutes: 4,
    attributes: {
      'spicy': 0.0, 'sweet': 0.9, 'salty': 0.3, 'novel': 0.4, 'light': 0.4, 'quiet': 0.2,
      'aesthetic': 0.9, 'solo': 0.4, 'work': 0.3, 'price': 0.7, 'portion': 0.4, 'noWait': 0.6,
    },
  ),
  Place(
    id: 'brunch_c',
    name: '브런치 카페 C',
    category: '카페',
    distanceKm: 0.1,
    walkMinutes: 2,
    attributes: {
      'spicy': 0.1, 'sweet': 0.8, 'salty': 0.3, 'novel': 0.4, 'light': 0.6, 'quiet': 0.4,
      'aesthetic': 0.4, 'solo': 0.7, 'work': 0.4, 'price': 0.3, 'portion': 0.6, 'noWait': 0.8,
    },
  ),
];
