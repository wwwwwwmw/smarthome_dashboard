import '../models/device.dart';

/// Abstract interface for device data sources.
///
/// Implement this to provide either mock data ([MockDeviceRepository])
/// or a real backend such as Firebase ([FirebaseDeviceRepository]).
abstract class IDeviceRepository {
  /// Realtime stream of the full device list.
  Stream<List<Device>> get devicesStream;

  /// Synchronous snapshot of current devices.
  List<Device> get currentDevices;

  /// Toggle the on/off state of a device by [deviceId].
  void toggleDevice(String deviceId);

  /// Update the numeric value of a device by [deviceId].
  ///
  /// For AC: temperature 16‑30; Light: brightness 0‑100; Fan: speed 1‑5.
  void updateValue(String deviceId, double value);

  /// Release resources (close streams, etc.).
  void dispose();
}
