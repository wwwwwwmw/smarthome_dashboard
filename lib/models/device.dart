/// Enum đại diện cho loại thiết bị IoT.
enum DeviceType { light, ac, fan }

/// Model cho một thiết bị IoT trong hệ thống Smart Home.
class Device {
  final String deviceId;
  final String name;
  final DeviceType type;
  final bool isOn;

  /// Ý nghĩa theo type:
  /// - light → brightness 0‑100 %
  /// - ac   → temperature 16‑30 °C
  /// - fan  → speed 1‑5
  final double value;

  /// (Optional extension) Room label.
  final String? room;

  /// (Optional extension) Last-updated epoch ms.
  final int? updatedAt;

  const Device({
    required this.deviceId,
    required this.name,
    required this.type,
    this.isOn = false,
    this.value = 0,
    this.room,
    this.updatedAt,
  });

  /// Immutable copy helper.
  Device copyWith({
    String? deviceId,
    String? name,
    DeviceType? type,
    bool? isOn,
    double? value,
    String? room,
    int? updatedAt,
  }) {
    return Device(
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      type: type ?? this.type,
      isOn: isOn ?? this.isOn,
      value: value ?? this.value,
      room: room ?? this.room,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'Device(id: $deviceId, name: $name, type: $type, isOn: $isOn, value: $value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          runtimeType == other.runtimeType &&
          deviceId == other.deviceId &&
          name == other.name &&
          type == other.type &&
          isOn == other.isOn &&
          value == other.value;

  @override
  int get hashCode => Object.hash(deviceId, name, type, isOn, value);
}
