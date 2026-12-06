import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/formatters.dart';
import '../models/analytics.dart';
import '../models/customer_summary.dart';
import '../models/referral_summary.dart';
import '../models/ticket_sale.dart';
import '../providers/sales_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/gender_chart.dart';
import '../widgets/kpi_card.dart';
import '../widgets/sale_tile.dart';
import '../widgets/section_card.dart';
import '../widgets/section_header.dart';
import 'customer_detail_sheet.dart';
import 'export_sheet.dart';
import 'referral_detail_sheet.dart';
import 'sale_form_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesProvider);

    return salesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          _ErrorState(onRetry: () => ref.invalidate(salesProvider)),
      data: (sales) {
        if (sales.isEmpty) return _buildEmpty(context);
        final stats = ref.watch(dashboardStatsProvider);
        final recent = sales.take(6).toList(growable: false);
        return _buildContent(context, ref, stats, recent);
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('Bilet Takip'),
          actions: [
            IconButton(
              tooltip: 'Dışa aktar',
              onPressed: () => showExportSheet(context),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.confirmation_number_outlined,
            title: 'Henüz satış kaydı yok',
            message: 'İlk bilet satışını ekleyerek ciro, referans ve müşteri analizlerini canlı olarak görmeye başla.',
            action: FilledButton.icon(
              onPressed: () => openSaleForm(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('İlk Satışı Ekle'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    DashboardStats stats,
    List<TicketSale> recent,
  ) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('Bilet Takip'),
          pinned: true,
          actions: [
            IconButton(
              tooltip: 'Dışa aktar',
              onPressed: () => showExportSheet(context),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _BentoGrid(stats: stats),
              const SizedBox(height: 16),
              _GenderSection(stats: stats),
              const SizedBox(height: 16),
              _ReferralSection(
                referrals: stats.referrals.take(5).toList(growable: false),
                onSeeAll: () => openPeopleTab(ref, 1),
              ),
              const SizedBox(height: 16),
              _LoyalCustomersSection(
                customers: stats.loyalCustomers.take(5).toList(growable: false),
                onSeeAll: () => openPeopleTab(ref, 0),
              ),
              if (stats.freeTickets > 0) ...[
                const SizedBox(height: 16),
                _FreeTicketsSection(
                  stats: stats,
                  onSeeAll: () {
                    final filter = ref.read(saleFilterProvider.notifier);
                    filter.clear();
                    filter.toggleFree();
                    ref.read(shellIndexProvider.notifier).select(1);
                  },
                ),
              ],
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Son Satışlar',
                trailing: TextButton(
                  onPressed: () =>
                      ref.read(shellIndexProvider.notifier).select(1),
                  child: const Text('Tümünü Gör'),
                ),
              ),
              const SizedBox(height: 8),
              SectionCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < recent.length; i++) ...[
                      if (i > 0) const Divider(),
                      SaleTile(
                        sale: recent[i],
                        onTap: () => openSaleForm(context, existing: recent[i]),
                        onLongPress: () =>
                            _confirmDelete(context, ref, recent[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TicketSale sale,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Satışı Sil'),
        content: Text('${sale.customerName} adlı satış kaydı silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && sale.id != null) {
      await ref.read(salesProvider.notifier).remove(sale.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Satış silindi.')));
      }
    }
  }
}

class _BentoGrid extends StatelessWidget {
  const _BentoGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        KpiCard(
          label: 'Toplam Ciro',
          value: formatMoney(stats.totalRevenue),
          icon: Icons.payments_rounded,
          caption:
              '${formatCount(stats.saleCount)} satış · ${formatCount(stats.totalTickets)} bilet',
          emphasized: true,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                label: 'Satılan Bilet',
                value: formatCount(stats.totalTickets),
                icon: Icons.confirmation_number_rounded,
                caption: stats.freeTickets > 0
                    ? '${formatCount(stats.paidTickets)} ücretli · ${formatCount(stats.freeTickets)} ücretsiz'
                    : 'adet',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KpiCard(
                label: 'Ortalama Fiyat',
                value: formatMoney(stats.averagePrice),
                icon: Icons.calculate_rounded,
                caption: 'bilet başına',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                label: 'Tahsil Edilen',
                value: formatMoney(stats.collected),
                icon: Icons.check_circle_rounded,
                accent: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KpiCard(
                label: 'Bekleyen',
                value: formatMoney(stats.pending),
                icon: Icons.schedule_rounded,
                accent: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenderSection extends StatelessWidget {
  const _GenderSection({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Cinsiyet Dağılımı',
            subtitle: 'Bilet adedine göre',
          ),
          const SizedBox(height: 16),
          GenderChart(
            femaleTickets: stats.femaleTickets,
            maleTickets: stats.maleTickets,
            unspecifiedTickets: stats.unspecifiedTickets,
            femaleCustomers: stats.femaleCustomers,
            maleCustomers: stats.maleCustomers,
            unspecifiedCustomers: stats.unspecifiedCustomers,
          ),
        ],
      ),
    );
  }
}

class _ReferralSection extends StatelessWidget {
  const _ReferralSection({required this.referrals, required this.onSeeAll});

  final List<ReferralSummary> referrals;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (referrals.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'En İyi Referanslar',
            subtitle: 'Müşteri getiren kaynaklar',
            trailing: TextButton(
              onPressed: onSeeAll,
              child: const Text('Tümü'),
            ),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < referrals.length; i++) ...[
            if (i > 0) const Divider(),
            _ReferralRow(rank: i + 1, referral: referrals[i]),
          ],
        ],
      ),
    );
  }
}

class _LoyalCustomersSection extends StatelessWidget {
  const _LoyalCustomersSection({
    required this.customers,
    required this.onSeeAll,
  });

  final List<CustomerSummary> customers;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Sadık Müşteriler',
            subtitle: 'En çok bilet alanlar',
            trailing: TextButton(
              onPressed: onSeeAll,
              child: const Text('Tümü'),
            ),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < customers.length; i++) ...[
            if (i > 0) const Divider(),
            _LoyalRow(rank: i + 1, customer: customers[i]),
          ],
        ],
      ),
    );
  }
}

class _ReferralRow extends StatelessWidget {
  const _ReferralRow({required this.rank, required this.referral});

  final int rank;
  final ReferralSummary referral;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => showReferralDetail(context, referral),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            _RankBadge(rank: rank),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    referral.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatCount(referral.customerCount)} müşteri · ${formatCount(referral.ticketCount)} bilet',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatMoney(referral.revenue),
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoyalRow extends StatelessWidget {
  const _LoyalRow({required this.rank, required this.customer});

  final int rank;
  final CustomerSummary customer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => showCustomerDetail(context, customer),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            _RankBadge(rank: rank),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 16,
              backgroundColor: customer.gender.color.withValues(alpha: 0.15),
              child: Icon(
                customer.gender.icon,
                size: 16,
                color: customer.gender.color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatCount(customer.ticketCount)} bilet · ${formatCount(customer.saleCount)} satış',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatMoney(customer.totalSpent),
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (rank) {
      1 => const Color(0xFFF59E0B),
      2 => const Color(0xFF94A3B8),
      3 => const Color(0xFFB45309),
      _ => scheme.surfaceContainerHighest,
    };
    final foreground = rank <= 3 ? Colors.white : scheme.onSurfaceVariant;

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        '$rank',
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _FreeTicketsSection extends StatelessWidget {
  const _FreeTicketsSection({required this.stats, required this.onSeeAll});

  final DashboardStats stats;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    const accent = Color(0xFF8B5CF6);
    final recipients = stats.freeRecipients.take(5).toList(growable: false);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Ücretsiz Biletler',
            subtitle:
                '${formatCount(stats.freeTickets)} bilet · ${formatCount(stats.freeRecipients.length)} kişiye verildi',
            trailing: TextButton(
              onPressed: onSeeAll,
              child: const Text('Tümünü Gör'),
            ),
          ),
          if (stats.freeByEvent.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Parti / Etkinlik Dağılımı',
              style: text.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in stats.freeByEvent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      '${item.eventName}: ${formatCount(item.ticketCount)} bilet',
                      style: text.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (recipients.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Ücretsiz Bilet Alanlar',
              style: text.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < recipients.length; i++) ...[
              if (i > 0) const Divider(),
              _FreeRecipientRow(recipient: recipients[i]),
            ],
          ],
        ],
      ),
    );
  }
}

class _FreeRecipientRow extends StatelessWidget {
  const _FreeRecipientRow({required this.recipient});

  final FreeRecipientSummary recipient;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    const accent = Color(0xFF8B5CF6);
    final eventLabel = recipient.events.isEmpty
        ? 'Etkinlik belirtilmemiş'
        : recipient.events.join(', ');

    return InkWell(
      onTap: () => showCustomerDetail(context, recipient.customer),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: accent.withValues(alpha: 0.14),
              child: const Icon(
                Icons.card_giftcard_rounded,
                size: 16,
                color: accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipient.customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    eventLabel,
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
            Text(
              '${formatCount(recipient.ticketCount)} bilet',
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Veriler yüklenemedi',
        message: 'Bir sorun oluştu. Tekrar deneyebilirsin.',
        action: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Tekrar Dene'),
        ),
      ),
    );
  }
}
