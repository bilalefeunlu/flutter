import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/customer_summary.dart';
import '../providers/sales_providers.dart';
import '../widgets/sale_tile.dart';
import '../widgets/section_card.dart';
import 'sale_form_sheet.dart';

Future<void> showCustomerDetail(
  BuildContext context,
  CustomerSummary customer,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CustomerDetailSheet(customerKey: customer.key, initial: customer),
  );
}

class _CustomerDetailSheet extends ConsumerWidget {
  const _CustomerDetailSheet({
    required this.customerKey,
    required this.initial,
  });

  final String customerKey;
  final CustomerSummary initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customerDirectoryProvider);
    final customer = customers.cast<CustomerSummary?>().firstWhere(
          (item) => item?.key == customerKey,
          orElse: () => initial,
        )!;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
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
                  backgroundColor: customer.gender.color.withValues(alpha: 0.15),
                  child: Icon(
                    customer.gender.icon,
                    color: customer.gender.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          customer.gender.label,
                          if (customer.contact != null) customer.contact!,
                        ].join(' · '),
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    label: 'Toplam Bilet',
                    value: formatCount(customer.ticketCount),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatPill(
                    label: 'Toplam Harcama',
                    value: formatMoney(customer.totalSpent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    label: 'Tahsil Edilen',
                    value: formatMoney(customer.collected),
                    valueColor: const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatPill(
                    label: 'Bekleyen',
                    value: formatMoney(customer.pending),
                    valueColor: customer.pending > 0
                        ? const Color(0xFFF59E0B)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                openSaleForm(
                  context,
                  initialCustomerName: customer.name,
                  initialContact: customer.contact,
                  initialGender: customer.gender,
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Bu Müşteriye Yeni Satış Ekle'),
            ),
            const SizedBox(height: 20),
            Text(
              'Satış Geçmişi (${formatCount(customer.saleCount)})',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SectionCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < customer.sales.length; i++) ...[
                    if (i > 0) const Divider(),
                    SaleTile(
                      sale: customer.sales[i],
                      onTap: () =>
                          openSaleForm(context, existing: customer.sales[i]),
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

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
