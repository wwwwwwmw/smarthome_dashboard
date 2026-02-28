import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/device.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../widgets/device_card.dart';
import '../widgets/environment_info.dart';

/// Main screen – environment info header + responsive device grid.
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
          if (vm.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.error != null) {
            return Center(child: Text('Error: ${vm.error}'));
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomScrollView(
              slivers: [
                // --- Environment header ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 8),
                    child: EnvironmentInfo(
                      temperature: vm.temperature,
                      humidity: vm.humidity,
                    ),
                  ),
                ),

                // --- Section title ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Thiết bị (${vm.devices.length})',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                ),

                // --- Responsive device grid ---
                SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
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
                        onValueChanged: device.type == DeviceType.ac
                            ? (val) => vm.updateDeviceValue(
                                device.deviceId, val)
                            : null,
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
