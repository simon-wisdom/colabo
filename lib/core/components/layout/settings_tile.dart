import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// A row in a settings list: a switch, an arrow, or a custom trailing widget.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.title,
    super.key,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
  });

  /// A row that opens another screen.
  factory SettingsTile.navigation({
    required String title,
    required VoidCallback onTap,
    Key? key,
    String? subtitle,
    IconData? icon,
    bool isDestructive = false,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      icon: icon,
      isDestructive: isDestructive,
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }

  /// A row with a switch. Tapping the row toggles it.
  factory SettingsTile.toggle({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    Key? key,
    String? subtitle,
    IconData? icon,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      icon: icon,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = isDestructive ? colors.error : colors.primary;
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      leading: icon == null
          ? null
          : Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: tone),
            ),
      title: Text(
        title,
        style: context.text.titleSmall?.copyWith(
          color: isDestructive ? colors.error : colors.onSurface,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: context.text.bodySmall?.copyWith(color: context.muted),
            ),
      trailing: trailing,
    );
  }
}
