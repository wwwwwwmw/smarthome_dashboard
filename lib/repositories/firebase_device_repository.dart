// ignore_for_file: unused_import
import 'dart:async';

import '../models/device.dart';
import 'i_device_repository.dart';

/// Firebase Realtime Database implementation of [IDeviceRepository].
///
/// **Usage**: add `firebase_core` and `firebase_database` to pubspec.yaml,
/// call `Firebase.initializeApp()` in main, then swap this in via
/// [RepositoryConfig].
///
/// This file is provided as a scaffold. Uncomment the body when Firebase
/// dependencies are available.
///
/// ```dart
/// // Example pubspec.yaml additions:
/// // firebase_core: ^3.x.x
/// // firebase_database: ^11.x.x
/// ```
class FirebaseDeviceRepository implements IDeviceRepository {
  // final DatabaseReference _ref = FirebaseDatabase.instance.ref('devices');
  // StreamSubscription? _fbSub;
  // final StreamController<List<Device>> _controller =
  //     StreamController<List<Device>>.broadcast();
  // List<Device> _devices = [];

  // FirebaseDeviceRepository() {
  //   _fbSub = _ref.onValue.listen((event) {
  //     final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
  //     _devices = data.entries.map((e) {
  //       final m = Map<String, dynamic>.from(e.value as Map);
  //       return Device(
  //         deviceId: e.key as String,
  //         name: m['name'] as String,
  //         type: DeviceType.values.firstWhere(
  //           (t) => t.name == m['type'],
  //           orElse: () => DeviceType.light,
  //         ),
  //         isOn: m['is_on'] as bool? ?? false,
  //         value: (m['value'] as num?)?.toDouble() ?? 0,
  //       );
  //     }).toList();
  //     _controller.add(_devices.map((d) => d.copyWith()).toList());
  //   });
  // }

  @override
  Stream<List<Device>> get devicesStream => const Stream.empty();

  @override
  List<Device> get currentDevices => const [];

  @override
  void toggleDevice(String deviceId) {
    // _ref.child(deviceId).update({'is_on': !current.isOn});
  }

  @override
  void updateValue(String deviceId, double value) {
    // _ref.child(deviceId).update({'value': value});
  }

  @override
  void dispose() {
    // _fbSub?.cancel();
    // _controller.close();
  }
}
