import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bilet_takip/main.dart';
import 'package:bilet_takip/models/gender.dart';
import 'package:bilet_takip/models/payment_status.dart';
import 'package:bilet_takip/models/ticket_sale.dart';
import 'package:bilet_takip/providers/sales_providers.dart';
import 'package:bilet_takip/repositories/memory_ticket_repository.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('tr_TR');
  });

  MemoryTicketRepository createSeededRepo() {
    return MemoryTicketRepository(
      seed: [
        TicketSale(
          customerName: 'Ayşe Yılmaz',
          referral: 'Instagram',
          contact: '@ayse',
          gender: Gender.female,
          price: 3000,
          quantity: 2,
          eventType: 'VIP',
          paymentStatus: PaymentStatus.paid,
          collectedAmount: 3000,
          soldAt: DateTime(2026, 12, 1, 20, 30),
        ),
        TicketSale(
          customerName: 'Mehmet Demir',
          referral: 'Ahmet Yılmaz',
          gender: Gender.male,
          price: 1500,
          quantity: 1,
          paymentStatus: PaymentStatus.pending,
          collectedAmount: 0,
          soldAt: DateTime(2026, 12, 2, 14, 0),
        ),
      ],
    );
  }

  testWidgets('Dashboard, eklenen satışlara ait metrikleri gösterir', (tester) async {
    final repository = createSeededRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketRepositoryProvider.overrideWithValue(repository)],
        child: const BiletTakipApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toplam Ciro'), findsOneWidget);
    expect(find.text('Cinsiyet Dağılımı'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ayşe Yılmaz'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ayşe Yılmaz'), findsWidgets);
    expect(find.text('Mehmet Demir'), findsWidgets);
  });

  testWidgets('Yeni satış formu mevcut müşteriyi tanır ve kayıt ekler', (tester) async {
    final repository = createSeededRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketRepositoryProvider.overrideWithValue(repository)],
        child: const BiletTakipApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yeni Bilet Satışı'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Müşteri Adı Soyadı *'),
      'Ayşe Yılmaz',
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Bu müşteri daha önce 2 bilet aldı'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Instagram'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Satış Fiyatı (₺) *'),
      '1800',
    );
    await tester.pumpAndSettle();

    final saveButton = find.text('Satışı Kaydet');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final all = await repository.getAll();
    expect(all.length, 3);
  });

  testWidgets('Satışlar ve Müşteriler sekmeleri arama ve analizleri gösterir', (tester) async {
    final repository = createSeededRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketRepositoryProvider.overrideWithValue(repository)],
        child: const BiletTakipApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Satışlar'));
    await tester.pumpAndSettle();

    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('Mehmet Demir'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Ödendi'));
    await tester.pumpAndSettle();

    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('Mehmet Demir'), findsNothing);

    await tester.tap(find.text('Müşteriler'));
    await tester.pumpAndSettle();

    expect(find.text('Müşteriler & Referanslar'), findsOneWidget);
    await tester.tap(find.text('Referanslar (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('Ahmet Yılmaz'), findsOneWidget);
  });

  testWidgets('0 TL ücretsiz bilet kaydedilir, parti ve kişi analizi görünür', (tester) async {
    final repository = createSeededRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ticketRepositoryProvider.overrideWithValue(repository)],
        child: const BiletTakipApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yeni Bilet Satışı'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Müşteri Adı Soyadı *'),
      'Can Özkan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Satış Fiyatı (₺) *'),
      '0',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Etkinlik / Bilet Türü'),
      'After Party',
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Ücretsiz (Davetiye) olarak kaydedilecek'),
      findsOneWidget,
    );

    final saveButton = find.text('Satışı Kaydet');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Ücretsiz Biletler'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ücretsiz Biletler'), findsOneWidget);
    expect(find.text('After Party: 1 bilet'), findsOneWidget);
    expect(find.text('Can Özkan'), findsWidgets);

    await tester.tap(find.text('Satışlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Ücretsiz'));
    await tester.pumpAndSettle();

    expect(find.text('Can Özkan'), findsOneWidget);
    expect(find.text('Ayşe Yılmaz'), findsNothing);
  });
}
