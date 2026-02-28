import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../widgets/device_card.dart';
import '../widgets/environment_info.dart';

/// Màn hình chính – hiển thị thông tin môi trường + Grid thiết bị IoT.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Smart Home'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Consumer<DashboardViewModel>(
        builder: (context, vm, _) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomScrollView(
              slivers: [
                // --- Thông tin môi trường ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 8),
                    child: EnvironmentInfo(
                      temperature: vm.temperature,
                      humidity: vm.humidity,
                    ),
                  ),
                ),

                // --- Tiêu đề ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Thiết bị (${vm.devices.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),

                // --- Grid thiết bị ---
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final device = vm.devices[index];
                      return DeviceCard(
                        device: device,
                        onToggle: () => vm.toggleDevice(device.deviceId),
                        onValueChanged: (val) =>
                            vm.updateDeviceValue(device.deviceId, val),
                      );
                    },
                    childCount: vm.devices.length,
                  ),
                ),

                // Bottom padding
                const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}
