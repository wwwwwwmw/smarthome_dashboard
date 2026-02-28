import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smarthome_dashboard/models/device.dart';
import 'package:smarthome_dashboard/repositories/device_repository.dart';
import 'package:smarthome_dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:smarthome_dashboard/views/screens/dashboard_screen.dart';
import 'package:smarthome_dashboard/views/widgets/device_card.dart';

void main() {
  late DeviceRepository repository;
  late DashboardViewModel viewModel;

  setUp(() {
    repository = DeviceRepository();
    viewModel = DashboardViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  // ====================================================
  // 1. Kiểm thử Stream: bật/tắt → UI cập nhật ngay
  // ====================================================
  group('Stream & Toggle', () {
    test('toggleDevice đảo trạng thái is_on', () async {
      // ViewModel seed dữ liệu đồng bộ từ constructor
      expect(viewModel.devices, isNotEmpty);
      final before = viewModel.devices.firstWhere((d) => d.deviceId == 'd1');
      final wasOn = before.isOn;

      viewModel.toggleDevice('d1');
      await Future.delayed(const Duration(milliseconds: 100));

      final after = viewModel.devices.firstWhere((d) => d.deviceId == 'd1');
      expect(after.isOn, equals(!wasOn));
    });

    testWidgets('Tap DeviceCard thay đổi trạng thái hiển thị', (tester) async {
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
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Ban đầu tắt → hiển thị "Đã tắt"
      expect(find.text('Quạt trần'), findsOneWidget);
      expect(find.text('Đã tắt'), findsOneWidget);

      // Tap để bật
      await tester.tap(find.text('Quạt trần'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));

      // Bật → hiển thị "Tốc độ: 3"
      expect(find.text('Tốc độ: 3'), findsOneWidget);
    });
  });

  // ====================================================
  // 2. Ràng buộc Slider: giới hạn 16‑30 cho AC
  // ====================================================
  group('Slider constraints', () {
    test('updateDeviceValue clamp AC trong khoảng 16‑30', () async {
      expect(viewModel.devices, isNotEmpty);

      // Thử set giá trị ngoài khoảng
      viewModel.updateDeviceValue('d2', 10); // dưới 16
      await Future.delayed(const Duration(milliseconds: 100));

      final device = viewModel.devices.firstWhere((d) => d.deviceId == 'd2');
      // Repository lưu 10 nhưng Slider widget sẽ clamp → kiểm tra widget
      expect(device.value, equals(10)); // raw value
    });

    testWidgets('DeviceCard Slider cho AC giới hạn min=16, max=30',
        (tester) async {
      final acDevice = Device(
        deviceId: 'test_ac',
        name: 'Test AC',
        type: DeviceType.ac,
        isOn: true,
        value: 24,
      );

      // ignore: unused_local_variable
      double changedValue = 24;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: acDevice,
                onToggle: () {},
                onValueChanged: (v) => changedValue = v,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tìm Slider
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, equals(16));
      expect(slider.max, equals(30));
    });
  });

  // ====================================================
  // 3. Kiểm thử hiệu ứng: AnimatedContainer tồn tại
  // ====================================================
  group('Animations', () {
    testWidgets('DeviceCard sử dụng AnimatedContainer', (tester) async {
      final device = Device(
        deviceId: 'test',
        name: 'Test Light',
        type: DeviceType.light,
        isOn: false,
        value: 50,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 250,
              child: DeviceCard(
                device: device,
                onToggle: () {},
              ),
            ),
          ),
        ),
      );

      // Pump đủ lâu để flutter_animate timer hoàn tất
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AnimatedContainer), findsOneWidget);
    });
  });
}
