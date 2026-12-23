import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

final FThemeData moveriaForuiDark = FThemeData(
  touch: true,
  colors: FTheme.neutral.dark.touch.colors.copyWith(
    background: const Color(0xFF0C1219),
    foreground: const Color(0xFFEAF1F4),
    card: const Color(0xFF151E28),
    border: const Color(0xFF2B3946),
    primary: const Color(0xFF70D8CB),
    primaryForeground: const Color(0xFF071B19),
    secondary: const Color(0xFFF3AA70),
    secondaryForeground: const Color(0xFF241307),
    muted: const Color(0xFF1B2631),
    mutedForeground: const Color(0xFFA0ADB9),
    destructive: const Color(0xFFE47B78),
    destructiveForeground: const Color(0xFF260D0C),
  ),
);

class MoveriaDialog extends StatelessWidget {
  const MoveriaDialog({super.key, this.title, this.content, this.actions = const []});

  final Widget? title;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => FDialog(
        builder: (context, style) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                DefaultTextStyle(
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  child: title!,
                ),
                const SizedBox(height: 12),
              ],
              if (content != null) content!,
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(spacing: 8, runSpacing: 8, children: actions),
                ),
              ],
            ],
          ),
        ),
      );
}

class MoveriaSelect<T> extends StatelessWidget {
  const MoveriaSelect({
    super.key,
    required this.value,
    required this.options,
    required this.labelFor,
    required this.onChanged,
    this.label,
  });

  final T value;
  final List<T> options;
  final String Function(T value) labelFor;
  final ValueChanged<T?> onChanged;
  final Widget? label;

  @override
  Widget build(BuildContext context) => FSelect<T>.rich(
        format: labelFor,
        label: label,
        control: .lifted(value: value, onChange: onChanged),
        children: [
          for (final option in options)
            FSelectItem<T>(title: Text(labelFor(option)), value: option),
        ],
      );
}

class MoveriaActionTile extends StatelessWidget {
  const MoveriaActionTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onPress,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => FButton(
        variant: .ghost,
        onPress: onPress,
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  title,
                  if (subtitle != null) ...[const SizedBox(height: 3), subtitle!],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      );
}

class MoveriaSlider extends StatelessWidget {
  const MoveriaSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final normalized = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return FSlider(
      label: label == null ? null : Text(label!),
      control: .liftedContinuous(
        value: FSliderValue(max: normalized),
        onChange: (next) {
          var result = min + next.max * (max - min);
          if (divisions case final count? when count > 0) {
            result = min + ((result - min) / (max - min) * count).round() / count * (max - min);
          }
          onChanged(result);
        },
      ),
    );
  }
}
