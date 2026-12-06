import 'package:material_ui/material_ui.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.emphasized = false,
    this.accent,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? caption;
  final bool emphasized;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final background = emphasized ? scheme.primary : scheme.surfaceContainerLow;
    final foreground = emphasized ? scheme.onPrimary : scheme.onSurface;
    final muted = emphasized
        ? scheme.onPrimary.withValues(alpha: 0.78)
        : scheme.onSurfaceVariant;
    final iconColor = emphasized
        ? scheme.onPrimary
        : (accent ?? scheme.primary);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: emphasized
            ? null
            : Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: FittedBox(
                key: ValueKey(value),
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: (emphasized ? text.headlineMedium : text.titleLarge)
                      ?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 4),
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
