import '../../models/ticket_sale.dart';
import 'formatters.dart';

String buildSalesCsv(List<TicketSale> sales, {bool bom = false}) {
  final buffer = StringBuffer();
  if (bom) buffer.write('\uFEFF');
  buffer.writeln(
    'Tarih;Müşteri;Referans;İletişim;Cinsiyet;Etkinlik;Adet;Satış Tutarı;Tahsil Edilen;Bekleyen;Ödeme Durumu;Not',
  );
  final ordered = [...sales]..sort(compareSales);
  for (final sale in ordered.reversed) {
    buffer.writeln(
      [
        formatDateTime(sale.soldAt),
        sale.customerName,
        sale.referral ?? '',
        sale.contact ?? '',
        sale.gender.label,
        sale.eventType ?? '',
        sale.quantity.toString(),
        _csvMoney(sale.price),
        _csvMoney(sale.collectedAmount),
        _csvMoney(sale.pendingAmount),
        sale.paymentStatus.label,
        sale.notes ?? '',
      ].map(_csvCell).join(';'),
    );
  }
  return buffer.toString();
}

String _csvMoney(double value) => value.toStringAsFixed(2).replaceAll('.', ',');

String _csvCell(String value) {
  if (value.contains(';') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
