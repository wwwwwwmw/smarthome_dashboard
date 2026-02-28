import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/device.dart';
import '../repositories/i_device_repository.dart';

/// ViewModel chính cho màn hình Dashboard.
///
/// Lắng nghe [IDeviceRepository.devicesStream] và thông báo cho UI mỗi khi
/// dữ liệu thay đổi thông qua [ChangeNotifier].
class DashboardViewModel extends ChangeNotifier {
  final IDeviceRepository _repository;
  StreamSubscription<List<Device>>? _subscription;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Device> _devices = <Device>[];
  List<Device> get devices => _devices;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  // --- Mock environment data ---
  double _temperature = 28.5;
  double get temperature => _temperature;

  double _humidity = 65.0;
  double get humidity => _humidity;

  Timer? _envTimer;

  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------

  DashboardViewModel(this._repository) {
    // Seed synchronous data (broadcast stream loses events before subscribe).
    _devices = _repository.currentDevices.toList();
    _loading = false;
    _listenToDevices();
    _startEnvironmentSimulation();
  }

  // ---------------------------------------------------------------------------
  // Stream listener
  // ---------------------------------------------------------------------------

  void _listenToDevices() {
    _subscription = _repository.devicesStream.listen(
      (List<Device> deviceList) {
        _devices = deviceList;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object err) {
        _error = err.toString();
        notifyListeners();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Environment simulation (realtime mock)
  // ---------------------------------------------------------------------------

  void _startEnvironmentSimulation() {
    final random = Random();
    _envTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _temperature = 25 + random.nextDouble() * 10; // 25‑35 °C
      _humidity = 50 + random.nextDouble() * 30; // 50‑80 %
      notifyListeners();
    });
  }

  // ---------------------------------------------------------------------------
  // Public actions
  // ---------------------------------------------------------------------------

  /// Toggle device on / off.
  void toggleDevice(String deviceId) {
    _repository.toggleDevice(deviceId);
  }

  /// Update numeric value (AC temp, light brightness, fan speed).
  void updateDeviceValue(String deviceId, double value) {
    _repository.updateValue(deviceId, value);
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _subscription?.cancel();
    _envTimer?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
