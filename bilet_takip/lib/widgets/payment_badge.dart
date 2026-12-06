import 'package:material_ui/material_ui.dart';

import '../models/payment_status.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class PaymentBadge extends StatelessWidget {
  const PaymentBadge(this.status, {super.key});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(label: status.label, color: status.color);
  }
}
