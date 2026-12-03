import 'package:flutter/material.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Download / upload speed cards from the v2rayp5 Android prototype.
/// Reads only the live speeds and totals, so it redraws when the core reports them.
class SpeedStatsRow extends ConsumerWidget {
  const SpeedStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(
      statsNotifierProvider.select((a) {
        final s = a.valueOrNull;
        return s == null
            ? (0, 0, 0, 0)
            : (s.downlink.toInt(), s.uplink.toInt(), s.downlinkTotal.toInt(), s.uplinkTotal.toInt());
      }),
    );
    final (down, up, downTotal, upTotal) = stats;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _SpeedCard(
              label: 'Download',
              speed: down,
              total: downTotal,
              color: theme.colorScheme.secondary,
              icon: Icons.arrow_downward_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SpeedCard(
              label: 'Upload',
              speed: up,
              total: upTotal,
              color: theme.colorScheme.primary,
              icon: Icons.arrow_upward_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedCard extends StatelessWidget {
  const _SpeedCard({
    required this.label,
    required this.speed,
    required this.total,
    required this.color,
    required this.icon,
  });

  final String label;
  final int speed;
  final int total;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: .6)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatSpeed(speed),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(height: 2),
            Text(
              _formatBytes(total),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: .5)),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatSpeed(int bytesPerSec) {
  if (bytesPerSec < 1024 * 1024) return '${(bytesPerSec / 1024).toStringAsFixed(1)} KB/s';
  return '${(bytesPerSec / (1024 * 1024)).toStringAsFixed(2)} MB/s';
}

String _formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
