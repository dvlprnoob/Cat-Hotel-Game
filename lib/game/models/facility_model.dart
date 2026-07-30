import '../enums/service_type.dart';

class FacilityModel {
  FacilityModel({
    required this.id,
    required this.serviceType,
    this.level = 1,
    this.activeCatId,
  });

  final String id;
  final ServiceType serviceType;
  int level;
  String? activeCatId;

  bool get isAvailable => activeCatId == null;

  bool assignCat(String catId) {
    if (!isAvailable || catId.isEmpty) {
      return false;
    }

    activeCatId = catId;
    return true;
  }

  void releaseCat() {
    activeCatId = null;
  }
}
