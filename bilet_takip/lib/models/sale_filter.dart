import 'gender.dart';
import 'payment_status.dart';

class SaleFilter {
  const SaleFilter({
    this.query = '',
    this.payment,
    this.gender,
    this.onlyFree = false,
  });

  final String query;
  final PaymentStatus? payment;
  final Gender? gender;
  final bool onlyFree;

  bool get hasQuery => query.trim().isNotEmpty;
  bool get hasFacet => payment != null || gender != null || onlyFree;
  bool get isActive => hasQuery || hasFacet;

  SaleFilter copyWith({
    String? query,
    Object? payment = _keep,
    Object? gender = _keep,
    bool? onlyFree,
  }) {
    return SaleFilter(
      query: query ?? this.query,
      payment: identical(payment, _keep) ? this.payment : payment as PaymentStatus?,
      gender: identical(gender, _keep) ? this.gender : gender as Gender?,
      onlyFree: onlyFree ?? this.onlyFree,
    );
  }
}

const Object _keep = Object();
