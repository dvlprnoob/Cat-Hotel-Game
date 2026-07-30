import '../enums/cat_state.dart';
import '../enums/cat_personality.dart';
import '../enums/service_type.dart';

class CatModel {
  CatModel({
    required this.id,
    required this.name,
    ServiceType? requestedService,
    List<ServiceType> serviceQueue = const [],
    required this.variant,
    double patience = 100,
    this.reward = 20,
    this.state = CatState.waiting,
    this.personality = CatPersonality.normal,
    this.currentServiceIndex = 0,
    this.hasBeenDiscovered = false,
  }) : serviceQueue = _buildServiceQueue(requestedService, serviceQueue),
       patience = patience.clamp(0, 100).toDouble();

  final String id;
  final String name;
  final String variant;
  final CatPersonality personality;
  final List<ServiceType> serviceQueue;

  double patience;
  int reward;
  CatState state;
  int currentServiceIndex;
  bool hasBeenDiscovered;

  ServiceType? get currentRequestedService {
    if (currentServiceIndex < 0 || currentServiceIndex >= serviceQueue.length) {
      return null;
    }
    return serviceQueue[currentServiceIndex];
  }

  /// Alias kompatibilitas untuk controller dan component tahap sebelumnya.
  ServiceType get requestedService =>
      currentRequestedService ?? serviceQueue.last;

  bool get hasMoreServices =>
      currentServiceIndex >= 0 && currentServiceIndex < serviceQueue.length - 1;

  bool get hasCompletedAllServices =>
      currentServiceIndex >= serviceQueue.length;

  bool get isOutOfPatience => patience <= 0;

  bool get canBeSelected => !isOutOfPatience && state == CatState.waiting;

  bool get canBeServed =>
      !isOutOfPatience &&
      (state == CatState.waiting || state == CatState.selected);

  void reducePatience(double amount) {
    if (amount <= 0 ||
        (state != CatState.waiting && state != CatState.selected)) {
      return;
    }

    patience = (patience - amount).clamp(0, 100).toDouble();
    if (isOutOfPatience) {
      becomeAngry();
    }
  }

  bool select() {
    if (!canBeSelected) {
      return false;
    }

    state = CatState.selected;
    return true;
  }

  void unselect() {
    if (state == CatState.selected) {
      state = CatState.waiting;
    }
  }

  bool startService() {
    if (!canBeServed) {
      return false;
    }

    state = CatState.beingServed;
    return true;
  }

  bool completeService() {
    if (state != CatState.beingServed) {
      return false;
    }

    completeCurrentService();
    state = hasCompletedAllServices ? CatState.completed : CatState.waiting;
    return true;
  }

  void completeCurrentService() {
    if (!hasCompletedAllServices) {
      currentServiceIndex += 1;
    }
  }

  void moveToNextService() {
    completeCurrentService();
  }

  void resetServiceProgress() {
    currentServiceIndex = 0;
  }

  void becomeAngry() {
    if (state == CatState.waiting || state == CatState.selected) {
      patience = 0;
      state = CatState.angry;
    }
  }

  static List<ServiceType> _buildServiceQueue(
    ServiceType? requestedService,
    List<ServiceType> serviceQueue,
  ) {
    if (serviceQueue.isNotEmpty) {
      return List<ServiceType>.unmodifiable(serviceQueue);
    }
    if (requestedService != null) {
      return List<ServiceType>.unmodifiable([requestedService]);
    }
    throw ArgumentError(
      'CatModel membutuhkan requestedService atau serviceQueue.',
    );
  }
}
