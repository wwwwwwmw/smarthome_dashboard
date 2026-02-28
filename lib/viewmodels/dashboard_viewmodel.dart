import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/device.dart';
import '../repositories/device_repository.dart';

/// ViewModel chính cho màn hình Dashboard.
///
/// Lắng nghe [DeviceRepository.devicesStream] và thông báo cho UI mỗi khi dữ liệu
/// thay đổi thông qua [ChangeNotifier].
class DashboardViewModel extends ChangeNotifier {
  final DeviceRepository _repository;
  StreamSubscription<List<Device>>? _subscription;

  List<Device> _devices = [];
  List<Device> get devices => _devices;

  // --- Dữ liệu môi trường giả lập ---
  double _temperature = 28.5;
  double get temperature => _temperature;

  double _humidity = 65.0;
  double get humidity => _humidity;

  Timer? _envTimer;

  DashboardViewModel(this._repository) {
    // Seed dữ liệu đồng bộ (broadcast stream mất event nếu emit trước subscribe).
    _devices = _repository.currentDevices.toList();
    _listenToDevices();
    _startEnvironmentSimulation();
  }

  /// Lắng nghe stream từ repository.
  void _listenToDevices() {
    _subscription = _repository.devicesStream.listen((deviceList) {
      _devices = deviceList;
      notifyListeners();
    });
  }

  /// Giả lập nhiệt độ & độ ẩm thay đổi theo thời gian thực.
  void _startEnvironmentSimulation() {
    final random = Random();
    _envTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _temperature = 25 + random.nextDouble() * 10; // 25‑35 °C
      _humidity = 50 + random.nextDouble() * 30; // 50‑80 %
      notifyListeners();
    });
  }

  /// Toggle bật / tắt thiết bị.
  void toggleDevice(String deviceId) {
    _repository.toggleDevice(deviceId);
  }

  /// Cập nhật giá trị (nhiệt độ AC, độ sáng đèn, tốc độ quạt).
  void updateDeviceValue(String deviceId, double value) {
    _repository.updateValue(deviceId, value);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _envTimer?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
