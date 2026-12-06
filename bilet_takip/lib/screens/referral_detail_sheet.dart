import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/referral_summary.dart';
import '../providers/sales_providers.dart';
import '../widgets/section_card.dart';
import 'customer_detail_sheet.dart';

Future<void> showReferralDetail(
  BuildContext context,
  ReferralSummary referral,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ReferralDetailSheet(referralKey: referral.key, initial: referral),
  );
}

class _ReferralDetailSheet extends ConsumerWidget {
  const _ReferralDetailSheet({
    required this.referralKey,
    required this.initial,
  });

  final String referralKey;
  final ReferralSummary initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referrals = ref.watch(referralBoardProvider);
    final referral = referrals.cast<ReferralSummary?>().firstWhere(
          (item) => item?.key == referralKey,
          orElse: () => initial,
        )!;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  child: Icon(Icons.hub_outlined, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        referral.name,
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatCount(referral.customerCount)} müşteri · ${formatCount(referral.ticketCount)} bilet · ${formatMoney(referral.revenue)}',
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Bu Referansla Gelen Müşteriler',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SectionCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < referral.customers.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      onTap: () {
                        Navigator.of(context).pop();
                        showCustomerDetail(context, referral.customers[i]);
                      },
                      leading: CircleAvatar(
                        backgroundColor: referral.customers[i].gender.color
                            .withValues(alpha: 0.15),
                        child: Icon(
                          referral.customers[i].gender.icon,
                          size: 18,
                          color: referral.customers[i].gender.color,
                        ),
                      ),
                      title: Text(
                        referral.customers[i].name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${formatCount(referral.customers[i].ticketCount)} bilet · Son: ${formatDate(referral.customers[i].lastSaleAt)}',
                      ),
                      trailing: Text(
                        formatMoney(referral.customers[i].totalSpent),
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
