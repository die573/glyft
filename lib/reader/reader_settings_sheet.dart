import 'package:flutter/material.dart';
import 'package:glyft/reader/reader_settings.dart';

Future<void> showReaderSettingsSheet(
  BuildContext context, {
  required ReaderSettings settings,
  required ValueChanged<ReaderSettings> onChanged,
}) {
  var current = settings;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheetState) {
        void update(ReaderSettings value) {
          current = value;
          setSheetState(() {});
          onChanged(value);
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Reading appearance',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {current.themeMode},
                  onSelectionChanged: (values) =>
                      update(current.copyWith(themeMode: values.single)),
                ),
                const SizedBox(height: 24),
                _SliderSetting(
                  label: 'Text size',
                  valueLabel: current.fontSize.toStringAsFixed(0),
                  value: current.fontSize,
                  min: 13,
                  max: 26,
                  divisions: 13,
                  onChanged: (value) =>
                      update(current.copyWith(fontSize: value)),
                ),
                _SliderSetting(
                  label: 'Line spacing',
                  valueLabel: current.lineHeight.toStringAsFixed(2),
                  value: current.lineHeight,
                  min: 1.2,
                  max: 2,
                  divisions: 8,
                  onChanged: (value) =>
                      update(current.copyWith(lineHeight: value)),
                ),
                _SliderSetting(
                  label: 'Page padding',
                  valueLabel: current.horizontalPadding.toStringAsFixed(0),
                  value: current.horizontalPadding,
                  min: 8,
                  max: 40,
                  divisions: 8,
                  onChanged: (value) =>
                      update(current.copyWith(horizontalPadding: value)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Wrap code lines'),
                  subtitle: const Text(
                    'Otherwise code blocks scroll horizontally.',
                  ),
                  value: current.wrapCode,
                  onChanged: (value) =>
                      update(current.copyWith(wrapCode: value)),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: valueLabel,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(valueLabel, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: valueLabel,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
