import 'customer_summary.dart';

class ReferralSummary {
  const ReferralSummary({
    required this.key,
    required this.name,
    required this.customerCount,
    required this.ticketCount,
    required this.revenue,
    required this.customers,
  });

  final String key;
  final String name;
  final int customerCount;
  final int ticketCount;
  final double revenue;
  final List<CustomerSummary> customers;
}
