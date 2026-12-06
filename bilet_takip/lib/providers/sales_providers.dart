import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analytics.dart';
import '../models/customer_summary.dart';
import '../models/gender.dart';
import '../models/payment_status.dart';
import '../models/referral_summary.dart';
import '../models/sale_filter.dart';
import '../models/ticket_sale.dart';
import '../repositories/ticket_repository.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  throw UnimplementedError('TicketRepository başlatılmadı');
});

class SalesController extends AsyncNotifier<List<TicketSale>> {
  TicketRepository get _repository => ref.read(ticketRepositoryProvider);

  @override
  Future<List<TicketSale>> build() => _repository.getAll();

  Future<void> save(TicketSale sale) async {
    final normalized = sale.normalized();
    normalized.validate();
    if (normalized.id == null) {
      await _repository.insert(normalized);
    } else {
      await _repository.update(normalized);
    }
    state = AsyncData(await _repository.getAll());
  }

  Future<void> remove(int id) async {
    await _repository.delete(id);
    state = AsyncData(await _repository.getAll());
  }
}

final salesProvider =
    AsyncNotifierProvider<SalesController, List<TicketSale>>(SalesController.new);

final saleListProvider = Provider<List<TicketSale>>((ref) {
  return ref.watch(salesProvider).value ?? const [];
});

class SaleFilterController extends Notifier<SaleFilter> {
  @override
  SaleFilter build() => const SaleFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void togglePayment(PaymentStatus status) {
    state = state.copyWith(payment: state.payment == status ? null : status);
  }

  void toggleGender(Gender gender) {
    state = state.copyWith(gender: state.gender == gender ? null : gender);
  }

  void toggleFree() {
    state = state.copyWith(onlyFree: !state.onlyFree);
  }

  void clearFacets() =>
      state = state.copyWith(payment: null, gender: null, onlyFree: false);

  void clear() => state = const SaleFilter();
}

final saleFilterProvider =
    NotifierProvider<SaleFilterController, SaleFilter>(SaleFilterController.new);

final filteredSalesProvider = Provider<List<TicketSale>>((ref) {
  final sales = ref.watch(saleListProvider);
  final filter = ref.watch(saleFilterProvider);
  if (!filter.isActive) return sales;
  return sales.where((sale) => matchesSale(sale, filter)).toList(growable: false);
});

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  return DashboardStats.fromSales(ref.watch(saleListProvider));
});

final customerDirectoryProvider = Provider<List<CustomerSummary>>((ref) {
  return groupCustomers(ref.watch(saleListProvider));
});

final referralBoardProvider = Provider<List<ReferralSummary>>((ref) {
  return groupReferrals(ref.watch(saleListProvider));
});

class ShellIndexController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final shellIndexProvider =
    NotifierProvider<ShellIndexController, int>(ShellIndexController.new);

class PeopleTabController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final peopleTabProvider =
    NotifierProvider<PeopleTabController, int>(PeopleTabController.new);

void openPeopleTab(WidgetRef ref, int tab) {
  ref.read(peopleTabProvider.notifier).select(tab);
  ref.read(shellIndexProvider.notifier).select(2);
}
