import 'gender.dart';
import 'ticket_sale.dart';

class CustomerSummary {
  const CustomerSummary({
    required this.key,
    required this.name,
    required this.contact,
    required this.gender,
    required this.ticketCount,
    required this.saleCount,
    required this.totalSpent,
    required this.collected,
    required this.pending,
    required this.lastSaleAt,
    required this.sales,
  });

  final String key;
  final String name;
  final String? contact;
  final Gender gender;
  final int ticketCount;
  final int saleCount;
  final double totalSpent;
  final double collected;
  final double pending;
  final DateTime lastSaleAt;
  final List<TicketSale> sales;

  factory CustomerSummary.fromSales(String key, List<TicketSale> sales) {
    final sorted = [...sales]..sort(compareSales);
    final latest = sorted.first;
    String? contact;
    for (final sale in sorted) {
      final value = sale.contact;
      if (value != null && value.isNotEmpty) {
        contact = value;
        break;
      }
    }

    return CustomerSummary(
      key: key,
      name: latest.customerName,
      contact: contact,
      gender: latest.gender,
      ticketCount: sorted.fold(0, (sum, sale) => sum + sale.quantity),
      saleCount: sorted.length,
      totalSpent: sorted.fold(0, (sum, sale) => sum + sale.price),
      collected: sorted.fold(0, (sum, sale) => sum + sale.collectedAmount),
      pending: sorted.fold(0, (sum, sale) => sum + sale.pendingAmount),
      lastSaleAt: latest.soldAt,
      sales: List.unmodifiable(sorted),
    );
  }
}
