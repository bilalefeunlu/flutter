import '../core/utils/text_key.dart';
import 'gender.dart';
import 'payment_status.dart';

class SaleValidationException implements Exception {
  SaleValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TicketSale {
  const TicketSale({
    this.id,
    required this.customerName,
    this.referral,
    this.contact,
    required this.gender,
    required this.price,
    this.quantity = 1,
    this.eventType,
    required this.paymentStatus,
    required this.collectedAmount,
    required this.soldAt,
    this.notes,
  });

  final int? id;
  final String customerName;
  final String? referral;
  final String? contact;
  final Gender gender;
  final double price;
  final int quantity;
  final String? eventType;
  final PaymentStatus paymentStatus;
  final double collectedAmount;
  final DateTime soldAt;
  final String? notes;

  String get customerKey => normalizeKey(customerName);

  String? get referralKey {
    final value = referral;
    if (value == null || value.trim().isEmpty) return null;
    return normalizeKey(value);
  }

  bool get isFree => price <= 0;

  double get pendingAmount {
    final gap = price - collectedAmount;
    return gap <= 0 ? 0 : gap;
  }

  TicketSale normalized() {
    final name = cleanText(customerName);
    final cleanReferral = blankToNull(referral);
    final cleanContact = blankToNull(contact);
    final cleanEvent = blankToNull(eventType);
    final cleanNotes = blankToNull(notes);
    final safeQuantity = quantity < 1 ? 1 : quantity;
    final safePrice = price < 0 ? 0.0 : price;
    final safeStatus = safePrice == 0 ? PaymentStatus.paid : paymentStatus;
    final collected = safePrice == 0
        ? 0.0
        : switch (safeStatus) {
            PaymentStatus.paid => safePrice,
            PaymentStatus.pending => 0.0,
            PaymentStatus.deposit => collectedAmount.clamp(0, safePrice).toDouble(),
          };

    return TicketSale(
      id: id,
      customerName: name,
      referral: cleanReferral,
      contact: cleanContact,
      gender: gender,
      price: safePrice,
      quantity: safeQuantity,
      eventType: cleanEvent,
      paymentStatus: safeStatus,
      collectedAmount: collected,
      soldAt: soldAt,
      notes: cleanNotes,
    );
  }

  void validate() {
    if (customerName.trim().isEmpty) {
      throw SaleValidationException('Müşteri adı zorunludur.');
    }
    if (price < 0) {
      throw SaleValidationException('Satış fiyatı sıfırdan küçük olamaz.');
    }
    if (quantity < 1) {
      throw SaleValidationException('Bilet adedi en az 1 olmalı.');
    }
    if (price > 0 && paymentStatus == PaymentStatus.deposit) {
      if (collectedAmount <= 0) {
        throw SaleValidationException('Alınan kapora tutarını girin.');
      }
      if (collectedAmount >= price) {
        throw SaleValidationException(
          'Kapora, satış fiyatından küçük olmalı. Tamamı alındıysa Ödendi seçin.',
        );
      }
    }
  }

  TicketSale withId(int id) {
    return TicketSale(
      id: id,
      customerName: customerName,
      referral: referral,
      contact: contact,
      gender: gender,
      price: price,
      quantity: quantity,
      eventType: eventType,
      paymentStatus: paymentStatus,
      collectedAmount: collectedAmount,
      soldAt: soldAt,
      notes: notes,
    );
  }

  Map<String, Object?> toRow() {
    return {
      'customer_name': customerName,
      'customer_key': customerKey,
      'referral': referral,
      'referral_key': referralKey,
      'contact': contact,
      'gender': gender.code,
      'price': price,
      'quantity': quantity,
      'event_type': eventType,
      'payment_status': paymentStatus.code,
      'collected_amount': collectedAmount,
      'sold_at': soldAt.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  factory TicketSale.fromRow(Map<String, Object?> row) {
    return TicketSale(
      id: (row['id'] as num).toInt(),
      customerName: row['customer_name'] as String,
      referral: row['referral'] as String?,
      contact: row['contact'] as String?,
      gender: Gender.fromCode(row['gender'] as String?),
      price: (row['price'] as num).toDouble(),
      quantity: (row['quantity'] as num).toInt(),
      eventType: row['event_type'] as String?,
      paymentStatus: PaymentStatus.fromCode(row['payment_status'] as String?),
      collectedAmount: (row['collected_amount'] as num).toDouble(),
      soldAt: DateTime.fromMillisecondsSinceEpoch((row['sold_at'] as num).toInt()),
      notes: row['notes'] as String?,
    );
  }
}

int compareSales(TicketSale a, TicketSale b) {
  final byDate = b.soldAt.compareTo(a.soldAt);
  if (byDate != 0) return byDate;
  return (b.id ?? 0).compareTo(a.id ?? 0);
}
