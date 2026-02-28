import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/device.dart';

/// Widget hiển thị thông tin một thiết bị IoT dưới dạng Card.
///
/// **Spec rules:**
/// - Slider chỉ hiển thị cho thiết bị AC (`type == DeviceType.ac`) khi đang bật.
/// - Light / Fan không hiển thị slider trên card.
/// - Tap card → toggle on/off.
/// - Long-press card → mở bottom sheet chi tiết (AC có slider + presets).
class DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback onToggle;

  /// Only passed for AC devices – null for Light/Fan.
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
        return Icons.toys; // fan blade icon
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

  // ---------- bottom sheet ----------

  void _showDetailSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DeviceDetailSheet(
        device: device,
        onToggle: onToggle,
        onValueChanged: onValueChanged,
      ),
    );
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final color = device.isOn ? _activeColor(device.type) : Colors.grey;
    final bool showSlider =
        device.isOn && device.type == DeviceType.ac && onValueChanged != null;

    return GestureDetector(
      onTap: onToggle,
      onLongPress: () => _showDetailSheet(context),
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
                    blurRadius: 16,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Icon + power indicator ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Glow + scale animation on toggle
                Icon(_iconFor(device.type), color: color, size: 32)
                    .animate(target: device.isOn ? 1 : 0)
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.2, 1.2),
                      duration: 300.ms,
                      curve: Curves.easeOut,
                    )
                    .fade(begin: 0.6, end: 1, duration: 300.ms)
                    .shimmer(
                      duration: 1200.ms,
                      color: color.withAlpha(80),
                    ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: device.isOn
                        ? color.withAlpha(30)
                        : Colors.grey.shade200,
                  ),
                  child: Icon(
                    Icons.power_settings_new,
                    color: device.isOn ? color : Colors.grey.shade400,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // --- Device name ---
            Text(
              device.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),

            // --- Status / value ---
            Text(
              _subtitle(device),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: device.isOn ? color : Colors.grey,
                  ),
            ),

            // --- Slider: ONLY for AC when ON ---
            if (showSlider) ...[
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
                  value: device.value.clamp(16.0, 30.0),
                  min: 16,
                  max: 30,
                  divisions: 28, // 0.5 °C steps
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

// =============================================================================
// Bottom-sheet detail widget (stateful for local slider interaction)
// =============================================================================

class _DeviceDetailSheet extends StatefulWidget {
  final Device device;
  final VoidCallback onToggle;
  final ValueChanged<double>? onValueChanged;

  const _DeviceDetailSheet({
    required this.device,
    required this.onToggle,
    this.onValueChanged,
  });

  @override
  State<_DeviceDetailSheet> createState() => _DeviceDetailSheetState();
}

class _DeviceDetailSheetState extends State<_DeviceDetailSheet> {
  late double _sliderValue;
  late bool _isOn;

  @override
  void initState() {
    super.initState();
    _sliderValue = widget.device.value;
    _isOn = widget.device.isOn;
  }

  IconData _iconFor(DeviceType type) {
    switch (type) {
      case DeviceType.light:
        return Icons.lightbulb;
      case DeviceType.ac:
        return Icons.ac_unit;
      case DeviceType.fan:
        return Icons.toys;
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

  String _valueLabel(Device d, double val) {
    switch (d.type) {
      case DeviceType.light:
        return 'Độ sáng: ${val.toInt()} %';
      case DeviceType.ac:
        return '${val.toStringAsFixed(1)} °C';
      case DeviceType.fan:
        return 'Tốc độ: ${val.toInt()}';
    }
  }

  double _minValue(DeviceType t) =>
      t == DeviceType.ac ? 16 : (t == DeviceType.fan ? 1 : 0);
  double _maxValue(DeviceType t) =>
      t == DeviceType.ac ? 30 : (t == DeviceType.fan ? 5 : 100);
  int _divisions(DeviceType t) =>
      t == DeviceType.ac ? 28 : (t == DeviceType.fan ? 4 : 100);

  @override
  Widget build(BuildContext context) {
    final color = _isOn ? _activeColor(widget.device.type) : Colors.grey;
    final isAc = widget.device.type == DeviceType.ac;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Icon + name
          Icon(_iconFor(widget.device.type), size: 48, color: color),
          const SizedBox(height: 12),
          Text(
            widget.device.name,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _isOn ? _valueLabel(widget.device, _sliderValue) : 'Đã tắt',
            style: TextStyle(color: color, fontSize: 16),
          ),
          const SizedBox(height: 20),

          // Toggle button
          FilledButton.icon(
            onPressed: () {
              widget.onToggle();
              setState(() => _isOn = !_isOn);
            },
            icon:
                Icon(_isOn ? Icons.power_settings_new : Icons.power_off),
            label: Text(_isOn ? 'Tắt thiết bị' : 'Bật thiết bị'),
            style: FilledButton.styleFrom(
              backgroundColor: _isOn ? color : Colors.grey,
            ),
          ),
          const SizedBox(height: 16),

          // Slider for AC only (when on)
          if (isAc && _isOn && widget.onValueChanged != null) ...[
            Text(
              'Điều chỉnh nhiệt độ',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: color,
                thumbColor: color,
                overlayColor: color.withAlpha(40),
                inactiveTrackColor: color.withAlpha(50),
              ),
              child: Slider(
                value: _sliderValue.clamp(16.0, 30.0),
                min: 16,
                max: 30,
                divisions: 28,
                label: '${_sliderValue.toStringAsFixed(1)} °C',
                onChanged: (v) {
                  setState(() => _sliderValue = v);
                  widget.onValueChanged?.call(v);
                },
              ),
            ),
            // Preset buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [18.0, 24.0, 26.0].map((preset) {
                final selected = (_sliderValue - preset).abs() < 0.3;
                return ChoiceChip(
                  label: Text('${preset.toInt()} °C'),
                  selected: selected,
                  selectedColor: color.withAlpha(50),
                  onSelected: (_) {
                    setState(() => _sliderValue = preset);
                    widget.onValueChanged?.call(preset);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],

          // For non-AC: show a read-only slider in the detail sheet
          if (!isAc && _isOn) ...[
            Text(
              _valueLabel(widget.device, _sliderValue),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: color,
                thumbColor: color,
                overlayColor: color.withAlpha(40),
                inactiveTrackColor: color.withAlpha(50),
              ),
              child: Slider(
                value: _sliderValue.clamp(
                  _minValue(widget.device.type),
                  _maxValue(widget.device.type),
                ),
                min: _minValue(widget.device.type),
                max: _maxValue(widget.device.type),
                divisions: _divisions(widget.device.type),
                onChanged: null, // read-only for Light/Fan on card
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
