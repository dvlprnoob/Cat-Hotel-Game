import '../enums/service_type.dart';

class ServiceModel {
  const ServiceModel({
    required this.type,
    required this.duration,
    required this.baseReward,
  });

  final ServiceType type;
  final Duration duration;
  final int baseReward;
}
