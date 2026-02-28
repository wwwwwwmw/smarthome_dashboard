/// Enum đại diện cho loại thiết bị IoT.
enum DeviceType { light, ac, fan }

/// Model cho một thiết bị IoT trong hệ thống Smart Home.
class Device {
  final String deviceId;
  final String name;
  final DeviceType type;
  bool isOn;

  /// [value] đại diện cho:
  /// - Đèn (light): độ sáng (0‑100 %)
  /// - Điều hòa (ac): nhiệt độ (16‑30 °C)
  /// - Quạt (fan): tốc độ (1‑5)
  double value;

  Device({
    required this.deviceId,
    required this.name,
    required this.type,
    this.isOn = false,
    this.value = 0,
  });

  /// Tạo bản sao có thể chỉnh sửa.
  Device copyWith({
    String? deviceId,
    String? name,
    DeviceType? type,
    bool? isOn,
    double? value,
  }) {
    return Device(
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      type: type ?? this.type,
      isOn: isOn ?? this.isOn,
      value: value ?? this.value,
    );
  }

  @override
  String toString() =>
      'Device(id: $deviceId, name: $name, type: $type, isOn: $isOn, value: $value)';
}
