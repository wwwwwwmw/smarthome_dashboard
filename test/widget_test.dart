import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smarthome_dashboard/models/device.dart';
import 'package:smarthome_dashboard/repositories/i_device_repository.dart';
import 'package:smarthome_dashboard/repositories/mock_device_repository.dart';
import 'package:smarthome_dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:smarthome_dashboard/views/widgets/device_card.dart';

void main() {
  late MockDeviceRepository repository;
  late DashboardViewModel viewModel;

  setUp(() {
    repository = MockDeviceRepository();
    viewModel = DashboardViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  // ====================================================
  // 1. Unit test – repository stream emits updated list
  // ====================================================
  group('Repository stream', () {
    test('toggle emits new list via stream', () async {
      final IDeviceRepository repo = MockDeviceRepository();
      final List<List<Device>> emissions = [];
      final sub = repo.devicesStream.listen(emissions.add);

      // Wait for initial emission
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final initialCount = emissions.length;

      repo.toggleDevice('d1');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(emissions.length, greaterThan(initialCount));
      final last = emissions.last;
      final d1 = last.firstWhere((d) => d.deviceId == 'd1');
      // d1 starts isOn=true, after toggle should be false
      expect(d1.isOn, isFalse);

      sub.cancel();
      repo.dispose();
    });

    test('updateValue emits updated value via stream', () async {
      final IDeviceRepository repo = MockDeviceRepository();
      final List<List<Device>> emissions = [];
      final sub = repo.devicesStream.listen(emissions.add);

      await Future<void>.delayed(const Duration(milliseconds: 50));

      repo.updateValue('d2', 20);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final d2 = emissions.last.firstWhere((d) => d.deviceId == 'd2');
      expect(d2.value, equals(20));

      sub.cancel();
      repo.dispose();
    });
  });

  // ====================================================
  // 2. Stream & Toggle via ViewModel
  // ====================================================
  group('ViewModel toggle', () {
    test('toggleDevice inverts is_on', () async {
      expect(viewModel.devices, isNotEmpty);
      final before = viewModel.devices.firstWhere((d) => d.deviceId == 'd1');
      final wasOn = before.isOn;

      viewModel.toggleDevice('d1');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final after = viewModel.devices.firstWhere((d) => d.deviceId == 'd1');
      expect(after.isOn, equals(!wasOn));
    });

    testWidgets('Tap DeviceCard toggles display state', (tester) async {
      bool isOn = false;
      late StateSetter setState;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setStateFn) {
              setState = setStateFn;
              return Scaffold(
                body: SizedBox(
                  width: 200,
                  height: 280,
                  child: DeviceCard(
                    device: Device(
                      deviceId: 'test_fan',
                      name: 'Quạt trần',
                      type: DeviceType.fan,
                      isOn: isOn,
                      value: 3,
                    ),
                    onToggle: () {
                      setState(() => isOn = !isOn);
                    },
                    // Fan: no onValueChanged (slider not shown)
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Quạt trần'), findsOneWidget);
      expect(find.text('Đã tắt'), findsOneWidget);

      // Tap to toggle ON
      await tester.tap(find.text('Quạt trần'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Tốc độ: 3'), findsOneWidget);
    });
  });

  // ====================================================
  // 3. Slider constraints – AC only, 16‑30
  // ====================================================
  group('Slider constraints', () {
    testWidgets('AC card shows Slider with min=16, max=30 when ON',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: const Device(
                  deviceId: 'test_ac',
                  name: 'Test AC',
                  type: DeviceType.ac,
                  isOn: true,
                  value: 24,
                ),
                onToggle: () {},
                onValueChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, equals(16));
      expect(slider.max, equals(30));
    });

    testWidgets('Light card does NOT show Slider', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: const Device(
                  deviceId: 'test_light',
                  name: 'Test Light',
                  type: DeviceType.light,
                  isOn: true,
                  value: 80,
                ),
                onToggle: () {},
                // No onValueChanged for Light
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Slider), findsNothing);
    });

    testWidgets('Fan card does NOT show Slider', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: const Device(
                  deviceId: 'test_fan',
                  name: 'Test Fan',
                  type: DeviceType.fan,
                  isOn: true,
                  value: 3,
                ),
                onToggle: () {},
                // No onValueChanged for Fan
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Slider), findsNothing);
    });

    testWidgets('AC card hides Slider when OFF', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: const Device(
                  deviceId: 'test_ac_off',
                  name: 'AC Off',
                  type: DeviceType.ac,
                  isOn: false,
                  value: 24,
                ),
                onToggle: () {},
                onValueChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Slider), findsNothing);
    });
  });

  // ====================================================
  // 4. Animation – AnimatedContainer exists
  // ====================================================
  group('Animations', () {
    testWidgets('DeviceCard uses AnimatedContainer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: const Device(
                  deviceId: 'test',
                  name: 'Test Light',
                  type: DeviceType.light,
                  isOn: false,
                  value: 50,
                ),
                onToggle: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AnimatedContainer), findsWidgets);
    });
  });
}
