import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/feedback.dart';
import '../core/utils/formatters.dart';
import '../models/gender.dart';
import '../models/payment_status.dart';
import '../models/ticket_sale.dart';
import '../providers/sales_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/sale_tile.dart';
import '../widgets/section_card.dart';
import 'export_sheet.dart';
import 'sale_form_sheet.dart';

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(saleFilterProvider).query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(saleFilterProvider);
    final allSales = ref.watch(saleListProvider);
    final filtered = ref.watch(filteredSalesProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final totalTickets = filtered.fold<int>(0, (sum, s) => sum + s.quantity);
    final totalRevenue = filtered.fold<double>(0, (sum, s) => sum + s.price);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('Satışlar'),
          pinned: true,
          actions: [
            if (filter.isActive)
              IconButton(
                tooltip: 'Filtreleri Temizle',
                onPressed: () {
                  _searchController.clear();
                  ref.read(saleFilterProvider.notifier).clear();
                },
                icon: const Icon(Icons.filter_alt_off_outlined),
              ),
            IconButton(
              tooltip: 'Dışa aktar',
              onPressed: () => showExportSheet(context),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) =>
                      ref.read(saleFilterProvider.notifier).setQuery(value),
                  decoration: InputDecoration(
                    hintText: 'Müşteri, referans veya etkinlik ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: filter.hasQuery
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(saleFilterProvider.notifier)
                                  .setQuery('');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: const Icon(
                            Icons.card_giftcard_rounded,
                            size: 16,
                            color: Color(0xFF8B5CF6),
                          ),
                          label: const Text('Ücretsiz'),
                          selected: filter.onlyFree,
                          selectedColor:
                              const Color(0xFF8B5CF6).withValues(alpha: 0.16),
                          onSelected: (_) {
                            lightTap();
                            ref.read(saleFilterProvider.notifier).toggleFree();
                          },
                        ),
                      ),
                      for (final status in PaymentStatus.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(
                              status.icon,
                              size: 16,
                              color: status.color,
                            ),
                            label: Text(status.label),
                            selected: filter.payment == status,
                            selectedColor: status.color.withValues(alpha: 0.16),
                            onSelected: (_) {
                              lightTap();
                              ref
                                  .read(saleFilterProvider.notifier)
                                  .togglePayment(status);
                            },
                          ),
                        ),
                      for (final gender in [Gender.female, Gender.male])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(
                              gender.icon,
                              size: 16,
                              color: gender.color,
                            ),
                            label: Text(gender.label),
                            selected: filter.gender == gender,
                            onSelected: (_) {
                              lightTap();
                              ref
                                  .read(saleFilterProvider.notifier)
                                  .toggleGender(gender);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${formatCount(filtered.length)} kayıt · ${formatCount(totalTickets)} bilet',
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      formatMoney(totalRevenue),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (allSales.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Henüz satış yok',
              message: 'Sağ alttaki butona dokunarak ilk bilet satışını ekle.',
              action: FilledButton.icon(
                onPressed: () => openSaleForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Yeni Bilet Satışı'),
              ),
            ),
          )
        else if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Eşleşen satış bulunamadı',
              message: 'Arama terimini veya seçili filtreleri değiştirmeyi dene.',
              action: OutlinedButton(
                onPressed: () {
                  _searchController.clear();
                  ref.read(saleFilterProvider.notifier).clear();
                },
                child: const Text('Filtreleri Temizle'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: SectionCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < filtered.length; i++) ...[
                      if (i > 0) const Divider(),
                      SaleTile(
                        sale: filtered[i],
                        onTap: () => openSaleForm(context, existing: filtered[i]),
                        onLongPress: () => _confirmDelete(filtered[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(TicketSale sale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Satışı sil'),
        content: Text(
          '${sale.customerName} adlı müşterinin ${formatMoney(sale.price)} tutarındaki satışını silmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || sale.id == null || !mounted) return;
    await ref.read(salesProvider.notifier).remove(sale.id!);
    if (!mounted) return;
    showAppMessage(context, 'Satış silindi.');
  }
}
