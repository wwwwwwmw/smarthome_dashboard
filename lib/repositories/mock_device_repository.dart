import 'dart:async';

import '../models/device.dart';
import 'i_device_repository.dart';

/// Mock implementation of [IDeviceRepository].
///
/// Uses an in-memory list + [StreamController] to simulate realtime updates,
/// behaving like Firebase Realtime Database for development / testing.
class MockDeviceRepository implements IDeviceRepository {
  /// Internal mutable device list.
  final List<Device> _devices = [
    Device(
      deviceId: 'd1',
      name: 'Đèn phòng khách',
      type: DeviceType.light,
      isOn: true,
      value: 80,
    ),
    Device(
      deviceId: 'd2',
      name: 'Điều hòa phòng ngủ',
      type: DeviceType.ac,
      isOn: true,
      value: 24,
    ),
    Device(
      deviceId: 'd3',
      name: 'Quạt trần',
      type: DeviceType.fan,
      isOn: false,
      value: 3,
    ),
    Device(
      deviceId: 'd4',
      name: 'Đèn phòng ngủ',
      type: DeviceType.light,
      isOn: false,
      value: 50,
    ),
    Device(
      deviceId: 'd5',
      name: 'Điều hòa phòng khách',
      type: DeviceType.ac,
      isOn: false,
      value: 22,
    ),
    Device(
      deviceId: 'd6',
      name: 'Quạt phòng bếp',
      type: DeviceType.fan,
      isOn: true,
      value: 2,
    ),
  ];

  /// Broadcast controller – multiple listeners allowed.
  final StreamController<List<Device>> _controller =
      StreamController<List<Device>>.broadcast();

  MockDeviceRepository() {
    // Emit initial data immediately.
    _emit();
  }

  // ---------------------------------------------------------------------------
  // IDeviceRepository
  // ---------------------------------------------------------------------------

  @override
  Stream<List<Device>> get devicesStream => _controller.stream;

  @override
  List<Device> get currentDevices => List<Device>.unmodifiable(_devices);

  @override
  void toggleDevice(String deviceId) {
    final index = _devices.indexWhere((d) => d.deviceId == deviceId);
    if (index == -1) return;
    _devices[index] = _devices[index].copyWith(
      isOn: !_devices[index].isOn,
    );
    _emit();
  }

  @override
  void updateValue(String deviceId, double value) {
    final index = _devices.indexWhere((d) => d.deviceId == deviceId);
    if (index == -1) return;
    _devices[index] = _devices[index].copyWith(value: value);
    _emit();
  }

  @override
  void dispose() {
    _controller.close();
  }

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  /// Deep-copy emit to prevent external mutation.
  void _emit() {
    _controller.add(_devices.map((d) => d.copyWith()).toList());
  }
}
