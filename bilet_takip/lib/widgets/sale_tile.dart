import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/ticket_sale.dart';
import 'payment_badge.dart';

class SaleTile extends StatelessWidget {
  const SaleTile({required this.sale, this.onTap, this.onLongPress, super.key});

  final TicketSale sale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final meta = [
      formatDateTime(sale.soldAt),
      if (sale.eventType != null && sale.eventType!.isNotEmpty) sale.eventType!,
      if (sale.referral != null && sale.referral!.isNotEmpty)
        'Kaynak: ${sale.referral}',
    ].join('  ·  ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: sale.gender.color.withValues(alpha: 0.15),
                child: Icon(
                  sale.gender.icon,
                  size: 20,
                  color: sale.gender.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sale.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (sale.quantity > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '×${sale.quantity}',
                              style: text.labelSmall?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    sale.isFree ? 'Ücretsiz' : formatMoney(sale.price),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: sale.isFree ? const Color(0xFF8B5CF6) : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (sale.pendingAmount > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${formatMoney(sale.pendingAmount)} bekliyor',
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  if (sale.isFree)
                    const StatusBadge(
                      label: 'Ücretsiz',
                      color: Color(0xFF8B5CF6),
                    )
                  else
                    PaymentBadge(sale.paymentStatus),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
