import 'package:collabo/core/components/indicators/countdown_timer.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter/material.dart';

enum EventRsvpOption { going, maybe, notGoing }

/// An event: cover, date, live countdown, attendance and optional RSVP buttons.
class EventCard extends StatelessWidget {
  const EventCard({
    required this.title,
    required this.startsAt,
    super.key,
    this.coverUrl,
    this.locationText,
    this.goingCount = 0,
    this.selectedRsvp,
    this.onRsvp,
    this.onTap,
    this.clock,
  });

  final String title;
  final DateTime startsAt;
  final String? coverUrl;
  final String? locationText;
  final int goingCount;
  final EventRsvpOption? selectedRsvp;

  /// When null the RSVP buttons are hidden.
  final ValueChanged<EventRsvpOption>? onRsvp;
  final VoidCallback? onTap;

  /// Replaces the real clock. Used by tests.
  final DateTime Function()? clock;

  static String _label(EventRsvpOption option) {
    return switch (option) {
      EventRsvpOption.going => 'Going',
      EventRsvpOption.maybe => 'Maybe',
      EventRsvpOption.notGoing => 'Not going',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (coverUrl != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AppImage(url: coverUrl, placeholderIcon: Icons.event_outlined),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: context.text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: <Widget>[
                      Icon(Icons.calendar_today_outlined, size: 16, color: context.muted),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${formatEventDate(startsAt)} · ${formatTime(startsAt)}',
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
                  if (locationText != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: <Widget>[
                        Icon(Icons.place_outlined, size: 16, color: context.muted),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            locationText!,
                            style: context.text.bodyMedium?.copyWith(color: context.muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: CountdownTimer(
                          target: startsAt,
                          clock: clock,
                          style: context.text.labelMedium?.copyWith(color: context.accent),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${formatCount(goingCount)} going',
                        style: context.text.bodySmall?.copyWith(color: context.muted),
                      ),
                    ],
                  ),
                  if (onRsvp != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final option in EventRsvpOption.values)
                          ChoiceChip(
                            label: Text(_label(option)),
                            selected: selectedRsvp == option,
                            showCheckmark: false,
                            onSelected: (_) => onRsvp!(option),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
