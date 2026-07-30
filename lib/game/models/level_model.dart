import '../enums/service_type.dart';
import 'service_model.dart';

class LevelModel {
  const LevelModel({
    required this.number,
    required this.duration,
    required this.targetCoins,
    required this.maxCats,
    required this.spawnInterval,
    required this.initialPatience,
    required this.patienceDecreasePerSecond,
    required this.services,
    this.maxActiveCats = 4,
    this.facilityCounts = const {
      ServiceType.feeding: 1,
      ServiceType.cleaning: 1,
      ServiceType.playing: 1,
    },
  });

  final int number;
  final Duration duration;
  final int targetCoins;
  final int maxCats;
  final Duration spawnInterval;
  final double initialPatience;
  final double patienceDecreasePerSecond;
  final List<ServiceModel> services;
  final int maxActiveCats;
  final Map<ServiceType, int> facilityCounts;

  ServiceModel? serviceForType(ServiceType type) {
    for (final service in services) {
      if (service.type == type) {
        return service;
      }
    }
    return null;
  }
}
