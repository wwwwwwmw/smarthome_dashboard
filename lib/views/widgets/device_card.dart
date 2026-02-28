import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/device.dart';

/// Widget hiển thị thông tin một thiết bị IoT dưới dạng Card.
///
/// Hỗ trợ icon động theo loại + trạng thái bật/tắt,
/// hiệu ứng chuyển đổi bằng `flutter_animate`.
class DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback onToggle;
  final ValueChanged<double>? onValueChanged;

  const DeviceCard({
    super.key,
    required this.device,
    required this.onToggle,
    this.onValueChanged,
  });

  // ---------- helpers ----------

  IconData _iconFor(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return Icons.lightbulb;
      case DeviceType.ac:
        return Icons.ac_unit;
      case DeviceType.fan:
        return Icons.toys; // fan icon
    }
  }

  Color _activeColor(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return Colors.amber;
      case DeviceType.ac:
        return Colors.cyan;
      case DeviceType.fan:
        return Colors.teal;
    }
  }

  String _subtitle(Device d) {
    if (!d.isOn) return 'Đã tắt';
    switch (d.type) {
      case DeviceType.light:
        return 'Độ sáng: ${d.value.toInt()} %';
      case DeviceType.ac:
        return '${d.value.toStringAsFixed(1)} °C';
      case DeviceType.fan:
        return 'Tốc độ: ${d.value.toInt()}';
    }
  }

  // Giới hạn theo spec: AC 16‑30, light 0‑100, fan 1‑5
  double _minValue(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return 0;
      case DeviceType.ac:
        return 16;
      case DeviceType.fan:
        return 1;
    }
  }

  double _maxValue(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return 100;
      case DeviceType.ac:
        return 30;
      case DeviceType.fan:
        return 5;
    }
  }

  int? _divisions(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return 100;
      case DeviceType.ac:
        return 28; // 16→30, mỗi 0.5 °C
      case DeviceType.fan:
        return 4; // 1→5
    }
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final color = device.isOn ? _activeColor(device.type) : Colors.grey;

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: device.isOn
              ? color.withAlpha(30)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: device.isOn ? color : Colors.grey.shade300,
            width: device.isOn ? 2 : 1,
          ),
          boxShadow: device.isOn
              ? [
                  BoxShadow(
                    color: color.withAlpha(60),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Icon + toggle indicator ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(_iconFor(device.type), color: color, size: 32)
                    .animate(target: device.isOn ? 1 : 0)
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.2, 1.2),
                      duration: 300.ms,
                      curve: Curves.easeOut,
                    )
                    .fade(begin: 0.6, end: 1, duration: 300.ms),
                Icon(
                  Icons.power_settings_new,
                  color: device.isOn ? color : Colors.grey.shade400,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // --- Tên thiết bị ---
            Text(
              device.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),

            // --- Trạng thái / giá trị ---
            Text(
              _subtitle(device),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: device.isOn ? color : Colors.grey,
                  ),
            ),

            // --- Slider (chỉ hiện khi thiết bị đang bật) ---
            if (device.isOn && onValueChanged != null) ...[
              const Spacer(),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: color,
                  thumbColor: color,
                  overlayColor: color.withAlpha(40),
                  inactiveTrackColor: color.withAlpha(50),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: device.value.clamp(
                    _minValue(device.type),
                    _maxValue(device.type),
                  ),
                  min: _minValue(device.type),
                  max: _maxValue(device.type),
                  divisions: _divisions(device.type),
                  onChanged: onValueChanged,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
