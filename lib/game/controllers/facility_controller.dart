import 'dart:collection';

import '../enums/service_type.dart';
import '../models/facility_model.dart';
import '../models/service_model.dart';

class FacilityController {
  FacilityController(Iterable<FacilityModel> facilities)
    : _facilities = List.of(facilities);

  final List<FacilityModel> _facilities;

  UnmodifiableListView<FacilityModel> get facilities =>
      UnmodifiableListView(_facilities);

  FacilityModel? findById(String id) {
    for (final facility in _facilities) {
      if (facility.id == id) {
        return facility;
      }
    }
    return null;
  }

  FacilityModel? availableFor(ServiceType serviceType) {
    for (final facility in _facilities) {
      if (facility.serviceType == serviceType && facility.isAvailable) {
        return facility;
      }
    }
    return null;
  }

  bool assignCat({required String facilityId, required String catId}) {
    final facility = findById(facilityId);
    return facility?.assignCat(catId) ?? false;
  }

  bool releaseFacility(String facilityId) {
    final facility = findById(facilityId);
    if (facility == null) {
      return false;
    }
    facility.releaseCat();
    return true;
  }

  Duration serviceDuration({
    required String facilityId,
    required ServiceModel service,
  }) {
    final level = findById(facilityId)?.level ?? 1;
    final multiplier = switch (level) {
      2 => 0.85,
      3 => 0.75,
      _ => 1.0,
    };
    return Duration(
      microseconds: (service.duration.inMicroseconds * multiplier).round(),
    );
  }

  bool upgradeFacility(String facilityId) {
    final facility = findById(facilityId);
    if (facility == null || facility.level >= 3) {
      return false;
    }
    facility.level += 1;
    return true;
  }

  void releaseAll() {
    for (final facility in _facilities) {
      facility.releaseCat();
    }
  }
}
