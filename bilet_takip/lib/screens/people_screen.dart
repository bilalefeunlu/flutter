import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../core/utils/text_key.dart';
import '../models/customer_summary.dart';
import '../models/referral_summary.dart';
import '../providers/sales_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'customer_detail_sheet.dart';
import 'export_sheet.dart';
import 'referral_detail_sheet.dart';

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(peopleTabProvider);
    final customers = ref.watch(customerDirectoryProvider);
    final referrals = ref.watch(referralBoardProvider);

    final queryKey = normalizeKey(_query);
    final filteredCustomers = queryKey.isEmpty
        ? customers
        : customers
              .where(
                (c) =>
                    c.key.contains(queryKey) ||
                    (c.contact != null &&
                        normalizeKey(c.contact!).contains(queryKey)),
              )
              .toList(growable: false);
    final filteredReferrals = queryKey.isEmpty
        ? referrals
        : referrals
              .where((r) => r.key.contains(queryKey))
              .toList(growable: false);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text('Müşteriler & Referanslar'),
          pinned: true,
          actions: [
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment<int>(
                      value: 0,
                      icon: const Icon(Icons.people_outline_rounded),
                      label: Text('Müşteriler (${customers.length})'),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      icon: const Icon(Icons.hub_outlined),
                      label: Text('Referanslar (${referrals.length})'),
                    ),
                  ],
                  selected: {tab},
                  onSelectionChanged: (selection) =>
                      ref.read(peopleTabProvider.notifier).select(selection.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: tab == 0
                        ? 'Müşteri adı veya iletişim ara...'
                        : 'Referans adı ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (tab == 0)
          _buildCustomers(filteredCustomers)
        else
          _buildReferrals(filteredReferrals),
      ],
    );
  }

  Widget _buildCustomers(List<CustomerSummary> customers) {
    if (customers.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.people_outline_rounded,
          title: 'Müşteri bulunamadı',
          message: 'Satış eklendikçe müşteri kartları burada otomatik oluşur.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      sliver: SliverList.separated(
        itemCount: customers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _CustomerCard(
          customer: customers[index],
          onTap: () => showCustomerDetail(context, customers[index]),
        ),
      ),
    );
  }

  Widget _buildReferrals(List<ReferralSummary> referrals) {
    if (referrals.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.hub_outlined,
          title: 'Referans kaydı yok',
          message:
              'Satış eklerken referans girdiğinizde performans sıralaması burada görünür.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      sliver: SliverList.separated(
        itemCount: referrals.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _ReferralCard(
          rank: index + 1,
          referral: referrals[index],
          onTap: () => showReferralDetail(context, referrals[index]),
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, required this.onTap});

  final CustomerSummary customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: customer.gender.color.withValues(alpha: 0.15),
              child: Icon(
                customer.gender.icon,
                color: customer.gender.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      '${formatCount(customer.ticketCount)} bilet',
                      '${formatCount(customer.saleCount)} işlem',
                      if (customer.contact != null) customer.contact!,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatMoney(customer.totalSpent),
                  style: text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (customer.pending > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Bekleyen: ${formatMoney(customer.pending)}',
                    style: text.labelSmall?.copyWith(
                      color: const Color(0xFFF59E0B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({
    required this.rank,
    required this.referral,
    required this.onTap,
  });

  final int rank;
  final ReferralSummary referral;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final top = rank <= 3;

    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: top
                    ? scheme.primary.withValues(alpha: 0.14)
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$rank',
                style: text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: top ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    referral.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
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
            const SizedBox(width: 10),
            Text(
              formatMoney(referral.revenue),
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
