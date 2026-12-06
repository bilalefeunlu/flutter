import 'package:material_ui/material_ui.dart';

enum PaymentStatus {
  paid('odendi', 'Ödendi', Color(0xFF10B981)),
  deposit('kapora', 'Kapora Alındı', Color(0xFFF59E0B)),
  pending('bekliyor', 'Bekliyor', Color(0xFFEF4444));

  const PaymentStatus(this.code, this.label, this.color);

  final String code;
  final String label;
  final Color color;

  IconData get icon => switch (this) {
        PaymentStatus.paid => Icons.check_circle_rounded,
        PaymentStatus.deposit => Icons.savings_rounded,
        PaymentStatus.pending => Icons.schedule_rounded,
      };

  static PaymentStatus fromCode(String? code) {
    return PaymentStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => PaymentStatus.pending,
    );
  }
}
