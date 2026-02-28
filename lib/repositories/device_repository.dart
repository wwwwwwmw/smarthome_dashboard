import 'dart:async';
import '../models/device.dart';

/// Repository giả lập (mock) cơ sở dữ liệu realtime cho các thiết bị IoT.
///
/// Sử dụng [StreamController] để phát sự kiện mỗi khi danh sách thiết bị thay đổi,
/// giống như Firebase Realtime Database stream.
class DeviceRepository {
  /// Danh sách thiết bị nội bộ.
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

  /// StreamController broadcast – cho phép nhiều listener cùng lắng nghe.
  final _controller = StreamController<List<Device>>.broadcast();

  /// Stream mà ViewModel sẽ lắng nghe.
  Stream<List<Device>> get devicesStream => _controller.stream;

  /// Lấy snapshot hiện tại (không cần stream).
  List<Device> get currentDevices => List.unmodifiable(_devices);

  DeviceRepository() {
    // Phát dữ liệu khởi tạo ngay lập tức.
    _emit();
  }

  /// Toggle bật / tắt thiết bị theo [deviceId].
  void toggleDevice(String deviceId) {
    final index = _devices.indexWhere((d) => d.deviceId == deviceId);
    if (index == -1) return;
    _devices[index].isOn = !_devices[index].isOn;
    _emit();
  }

  /// Cập nhật giá trị [value] cho thiết bị theo [deviceId].
  void updateValue(String deviceId, double value) {
    final index = _devices.indexWhere((d) => d.deviceId == deviceId);
    if (index == -1) return;
    _devices[index].value = value;
    _emit();
  }

  /// Phát danh sách mới qua stream (deep‑copy để tránh mutation ngoài ý muốn).
  void _emit() {
    _controller.add(_devices.map((d) => d.copyWith()).toList());
  }

  /// Giải phóng tài nguyên.
  void dispose() {
    _controller.close();
  }
}
