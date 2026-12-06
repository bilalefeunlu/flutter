import '../core/utils/text_key.dart';
import 'customer_summary.dart';
import 'gender.dart';
import 'referral_summary.dart';
import 'sale_filter.dart';
import 'ticket_sale.dart';

class FreeEventSummary {
  const FreeEventSummary({
    required this.eventName,
    required this.ticketCount,
    required this.customerCount,
  });

  final String eventName;
  final int ticketCount;
  final int customerCount;
}

class FreeRecipientSummary {
  const FreeRecipientSummary({
    required this.customer,
    required this.ticketCount,
    required this.events,
  });

  final CustomerSummary customer;
  final int ticketCount;
  final List<String> events;
}

class DashboardStats {
  const DashboardStats({
    required this.totalRevenue,
    required this.totalTickets,
    required this.paidTickets,
    required this.freeTickets,
    required this.saleCount,
    required this.averagePrice,
    required this.collected,
    required this.pending,
    required this.femaleTickets,
    required this.maleTickets,
    required this.unspecifiedTickets,
    required this.femaleCustomers,
    required this.maleCustomers,
    required this.unspecifiedCustomers,
    required this.referrals,
    required this.loyalCustomers,
    required this.freeByEvent,
    required this.freeRecipients,
  });

  final double totalRevenue;
  final int totalTickets;
  final int paidTickets;
  final int freeTickets;
  final int saleCount;
  final double averagePrice;
  final double collected;
  final double pending;
  final int femaleTickets;
  final int maleTickets;
  final int unspecifiedTickets;
  final int femaleCustomers;
  final int maleCustomers;
  final int unspecifiedCustomers;
  final List<ReferralSummary> referrals;
  final List<CustomerSummary> loyalCustomers;
  final List<FreeEventSummary> freeByEvent;
  final List<FreeRecipientSummary> freeRecipients;

  static const empty = DashboardStats(
    totalRevenue: 0,
    totalTickets: 0,
    paidTickets: 0,
    freeTickets: 0,
    saleCount: 0,
    averagePrice: 0,
    collected: 0,
    pending: 0,
    femaleTickets: 0,
    maleTickets: 0,
    unspecifiedTickets: 0,
    femaleCustomers: 0,
    maleCustomers: 0,
    unspecifiedCustomers: 0,
    referrals: [],
    loyalCustomers: [],
    freeByEvent: [],
    freeRecipients: [],
  );

  factory DashboardStats.fromSales(List<TicketSale> sales) {
    if (sales.isEmpty) return empty;

    final customers = groupCustomers(sales);
    var femaleTickets = 0;
    var maleTickets = 0;
    var unspecifiedTickets = 0;
    var revenue = 0.0;
    var collected = 0.0;
    var pending = 0.0;
    var tickets = 0;
    var paidTickets = 0;
    var freeTickets = 0;
    final freeSales = <TicketSale>[];

    for (final sale in sales) {
      revenue += sale.price;
      collected += sale.collectedAmount;
      pending += sale.pendingAmount;
      tickets += sale.quantity;
      if (sale.isFree) {
        freeTickets += sale.quantity;
        freeSales.add(sale);
      } else {
        paidTickets += sale.quantity;
      }
      switch (sale.gender) {
        case Gender.female:
          femaleTickets += sale.quantity;
        case Gender.male:
          maleTickets += sale.quantity;
        case Gender.unspecified:
          unspecifiedTickets += sale.quantity;
      }
    }

    var femaleCustomers = 0;
    var maleCustomers = 0;
    var unspecifiedCustomers = 0;
    for (final customer in customers) {
      switch (customer.gender) {
        case Gender.female:
          femaleCustomers++;
        case Gender.male:
          maleCustomers++;
        case Gender.unspecified:
          unspecifiedCustomers++;
      }
    }

    return DashboardStats(
      totalRevenue: revenue,
      totalTickets: tickets,
      paidTickets: paidTickets,
      freeTickets: freeTickets,
      saleCount: sales.length,
      averagePrice: paidTickets == 0 ? 0 : revenue / paidTickets,
      collected: collected,
      pending: pending,
      femaleTickets: femaleTickets,
      maleTickets: maleTickets,
      unspecifiedTickets: unspecifiedTickets,
      femaleCustomers: femaleCustomers,
      maleCustomers: maleCustomers,
      unspecifiedCustomers: unspecifiedCustomers,
      referrals: groupReferrals(sales),
      loyalCustomers: customers,
      freeByEvent: _groupFreeByEvent(freeSales),
      freeRecipients: _groupFreeRecipients(freeSales, customers),
    );
  }
}

List<FreeEventSummary> _groupFreeByEvent(List<TicketSale> freeSales) {
  if (freeSales.isEmpty) return const [];
  final grouped = <String, List<TicketSale>>{};
  final labels = <String, String>{};
  for (final sale in freeSales) {
    final raw = sale.eventType?.trim();
    final label = (raw == null || raw.isEmpty) ? 'Etkinlik Belirtilmemiş' : raw;
    final key = normalizeKey(label);
    grouped.putIfAbsent(key, () => []).add(sale);
    labels.putIfAbsent(key, () => label);
  }
  final result = grouped.entries.map((entry) {
    final tickets = entry.value.fold<int>(0, (sum, s) => sum + s.quantity);
    final customerKeys = entry.value.map((s) => s.customerKey).toSet();
    return FreeEventSummary(
      eventName: labels[entry.key] ?? entry.key,
      ticketCount: tickets,
      customerCount: customerKeys.length,
    );
  }).toList();
  result.sort((a, b) => b.ticketCount.compareTo(a.ticketCount));
  return result;
}

List<FreeRecipientSummary> _groupFreeRecipients(
  List<TicketSale> freeSales,
  List<CustomerSummary> allCustomers,
) {
  if (freeSales.isEmpty) return const [];
  final byKey = {for (final c in allCustomers) c.key: c};
  final grouped = <String, List<TicketSale>>{};
  for (final sale in freeSales) {
    grouped.putIfAbsent(sale.customerKey, () => []).add(sale);
  }
  final result = grouped.entries.map((entry) {
    final customer =
        byKey[entry.key] ?? CustomerSummary.fromSales(entry.key, entry.value);
    final tickets = entry.value.fold<int>(0, (sum, s) => sum + s.quantity);
    final events = <String>{};
    for (final s in entry.value) {
      final ev = s.eventType?.trim();
      if (ev != null && ev.isNotEmpty) events.add(ev);
    }
    return FreeRecipientSummary(
      customer: customer,
      ticketCount: tickets,
      events: events.toList(growable: false),
    );
  }).toList();
  result.sort((a, b) => b.ticketCount.compareTo(a.ticketCount));
  return result;
}

List<CustomerSummary> groupCustomers(List<TicketSale> sales) {
  final grouped = <String, List<TicketSale>>{};
  for (final sale in sales) {
    grouped.putIfAbsent(sale.customerKey, () => []).add(sale);
  }
  final customers = grouped.entries
      .map((entry) => CustomerSummary.fromSales(entry.key, entry.value))
      .toList();
  customers.sort((a, b) {
    final byTickets = b.ticketCount.compareTo(a.ticketCount);
    if (byTickets != 0) return byTickets;
    final bySpend = b.totalSpent.compareTo(a.totalSpent);
    if (bySpend != 0) return bySpend;
    return a.name.compareTo(b.name);
  });
  return customers;
}

List<ReferralSummary> groupReferrals(List<TicketSale> sales) {
  final grouped = <String, List<TicketSale>>{};
  final labels = <String, String>{};
  final ordered = [...sales]..sort(compareSales);
  for (final sale in ordered) {
    final key = sale.referralKey;
    final label = sale.referral;
    if (key == null || label == null) continue;
    grouped.putIfAbsent(key, () => []).add(sale);
    labels.putIfAbsent(key, () => label);
  }

  final referrals = grouped.entries.map((entry) {
    final customers = groupCustomers(entry.value);
    final tickets = entry.value.fold<int>(0, (sum, sale) => sum + sale.quantity);
    final revenue = entry.value.fold<double>(0, (sum, sale) => sum + sale.price);
    return ReferralSummary(
      key: entry.key,
      name: labels[entry.key] ?? entry.key,
      customerCount: customers.length,
      ticketCount: tickets,
      revenue: revenue,
      customers: customers,
    );
  }).toList();

  referrals.sort((a, b) {
    final byRevenue = b.revenue.compareTo(a.revenue);
    if (byRevenue != 0) return byRevenue;
    final byCustomers = b.customerCount.compareTo(a.customerCount);
    if (byCustomers != 0) return byCustomers;
    return b.ticketCount.compareTo(a.ticketCount);
  });
  return referrals;
}

bool matchesSale(TicketSale sale, SaleFilter filter) {
  if (filter.onlyFree && !sale.isFree) return false;
  if (filter.payment != null && sale.paymentStatus != filter.payment) {
    return false;
  }
  if (filter.gender != null && sale.gender != filter.gender) return false;
  final query = normalizeKey(filter.query);
  if (query.isEmpty) return true;
  final haystack = normalizeKey(
    [
      sale.customerName,
      sale.referral ?? '',
      sale.contact ?? '',
      sale.eventType ?? '',
      sale.notes ?? '',
    ].join(' '),
  );
  return haystack.contains(query);
}

CustomerSummary? findCustomer(List<TicketSale> sales, String key) {
  final matched = sales.where((sale) => sale.customerKey == key).toList();
  if (matched.isEmpty) return null;
  return CustomerSummary.fromSales(key, matched);
}

ReferralSummary? findReferral(List<TicketSale> sales, String key) {
  for (final referral in groupReferrals(sales)) {
    if (referral.key == key) return referral;
  }
  return null;
}

List<String> frequentReferralNames(List<TicketSale> sales, {int limit = 8}) {
  final counts = <String, int>{};
  final labels = <String, String>{};
  final ordered = [...sales]..sort(compareSales);
  for (final sale in ordered) {
    final key = sale.referralKey;
    final label = sale.referral;
    if (key == null || label == null) continue;
    counts[key] = (counts[key] ?? 0) + 1;
    labels.putIfAbsent(key, () => label);
  }
  final keys = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  return keys.take(limit).map((key) => labels[key]!).toList(growable: false);
}
