import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/gender.dart';

/// Cinsiyet dağılımını halka (donut) grafik ve açıklamalı lejant ile gösterir.
class GenderChart extends StatelessWidget {
  const GenderChart({
    required this.femaleTickets,
    required this.maleTickets,
    required this.unspecifiedTickets,
    this.femaleCustomers = 0,
    this.maleCustomers = 0,
    this.unspecifiedCustomers = 0,
    super.key,
  });

  final int femaleTickets;
  final int maleTickets;
  final int unspecifiedTickets;
  final int femaleCustomers;
  final int maleCustomers;
  final int unspecifiedCustomers;

  @override
  Widget build(BuildContext context) {
    final total = femaleTickets + maleTickets + unspecifiedTickets;

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: AspectRatio(
            aspectRatio: 1,
            child: _Donut(
              female: femaleTickets,
              male: maleTickets,
              unspecified: unspecifiedTickets,
              totalLabel: formatCount(total),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              _LegendRow(
                color: Gender.female.color,
                label: Gender.female.label,
                tickets: femaleTickets,
                customers: femaleCustomers,
                total: total,
              ),
              const SizedBox(height: 12),
              _LegendRow(
                color: Gender.male.color,
                label: Gender.male.label,
                tickets: maleTickets,
                customers: maleCustomers,
                total: total,
              ),
              const SizedBox(height: 12),
              _LegendRow(
                color: Gender.unspecified.color,
                label: Gender.unspecified.label,
                tickets: unspecifiedTickets,
                customers: unspecifiedCustomers,
                total: total,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.tickets,
    required this.customers,
    required this.total,
  });

  final Color color;
  final String label;
  final int tickets;
  final int customers;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatCount(tickets),
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              '$customers kişi · ${percentLabel(tickets, total)}',
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({
    required this.female,
    required this.male,
    required this.unspecified,
    required this.totalLabel,
  });

  final int female;
  final int male;
  final int unspecified;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return CustomPaint(
          painter: _DonutPainter(
            female: female,
            male: male,
            unspecified: unspecified,
            progress: progress,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  totalLabel,
                  style: text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'bilet',
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.female,
    required this.male,
    required this.unspecified,
    required this.progress,
  });

  final int female;
  final int male;
  final int unspecified;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    const stroke = 22.0;
    final rect = Rect.fromCircle(center: center, radius: radius - stroke / 2);

    final total = female + male + unspecified;
    final sweeps = <double>[];
    final colors = <Color>[];
    if (total <= 0) {
      sweeps.add(360.0);
      colors.add(const Color(0xFFE2E8F0));
    } else {
      sweeps.addAll([
        female / total * 360,
        male / total * 360,
        unspecified / total * 360,
      ]);
      colors.addAll([
        Gender.female.color,
        Gender.male.color,
        Gender.unspecified.color,
      ]);
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    var start = -math.pi / 2;
    for (var i = 0; i < sweeps.length; i++) {
      final drawn = sweeps[i] * progress;
      if (drawn <= 0) continue;
      paint.color = colors[i];
      canvas.drawArc(rect, start, drawn * math.pi / 180, false, paint);
      start += sweeps[i] * math.pi / 180;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.female != female ||
        oldDelegate.male != male ||
        oldDelegate.unspecified != unspecified ||
        oldDelegate.progress != progress;
  }
}
