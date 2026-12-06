import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/feedback.dart';
import '../core/utils/formatters.dart';
import '../core/utils/text_key.dart';
import '../models/customer_summary.dart';
import '../models/gender.dart';
import '../models/payment_status.dart';
import '../models/ticket_sale.dart';
import '../providers/sales_providers.dart';

Future<void> openSaleForm(
  BuildContext context, {
  TicketSale? existing,
  String? initialCustomerName,
  String? initialContact,
  Gender? initialGender,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SaleFormSheet(
      existing: existing,
      initialCustomerName: initialCustomerName,
      initialContact: initialContact,
      initialGender: initialGender,
    ),
  );
}

class _SaleFormSheet extends ConsumerStatefulWidget {
  const _SaleFormSheet({
    this.existing,
    this.initialCustomerName,
    this.initialContact,
    this.initialGender,
  });

  final TicketSale? existing;
  final String? initialCustomerName;
  final String? initialContact;
  final Gender? initialGender;

  @override
  ConsumerState<_SaleFormSheet> createState() => _SaleFormSheetState();
}

class _SaleFormSheetState extends ConsumerState<_SaleFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _referralController;
  late final TextEditingController _contactController;
  late final TextEditingController _priceController;
  late final TextEditingController _depositController;
  late final TextEditingController _eventController;
  late final TextEditingController _notesController;

  late Gender _gender;
  late PaymentStatus _paymentStatus;
  late int _quantity;
  late DateTime _soldAt;
  bool _saving = false;
  bool _showNameSuggestions = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(
      text: e?.customerName ?? widget.initialCustomerName ?? '',
    );
    _referralController = TextEditingController(text: e?.referral ?? '');
    _contactController = TextEditingController(
      text: e?.contact ?? widget.initialContact ?? '',
    );
    _priceController = TextEditingController(
      text: e != null ? _formatInitialAmount(e.price) : '',
    );
    _depositController = TextEditingController(
      text: e != null && e.paymentStatus == PaymentStatus.deposit
          ? _formatInitialAmount(e.collectedAmount)
          : '',
    );
    _eventController = TextEditingController(text: e?.eventType ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');

    _gender = e?.gender ?? widget.initialGender ?? Gender.unspecified;
    _paymentStatus = e?.paymentStatus ?? PaymentStatus.paid;
    _quantity = e?.quantity ?? 1;
    _soldAt = e?.soldAt ?? DateTime.now();
  }

  String _formatInitialAmount(double value) {
    final whole = (value - value.roundToDouble()).abs() < 0.001;
    return whole ? value.round().toString() : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _referralController.dispose();
    _contactController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    _eventController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  CustomerSummary? _findExactCustomer(List<CustomerSummary> customers) {
    final key = normalizeKey(_nameController.text);
    if (key.isEmpty) return null;
    for (final c in customers) {
      if (c.key == key) return c;
    }
    return null;
  }

  List<CustomerSummary> _matchingCustomers(List<CustomerSummary> customers) {
    final query = normalizeKey(_nameController.text);
    if (query.isEmpty) return const [];
    return customers
        .where((c) => c.key.contains(query) && c.key != query)
        .take(4)
        .toList(growable: false);
  }

  void _selectCustomer(CustomerSummary customer) {
    lightTap();
    setState(() {
      _nameController.text = customer.name;
      _nameController.selection = TextSelection.collapsed(
        offset: customer.name.length,
      );
      if (_contactController.text.trim().isEmpty && customer.contact != null) {
        _contactController.text = customer.contact!;
      }
      if (_gender == Gender.unspecified) {
        _gender = customer.gender;
      }
      _showNameSuggestions = false;
    });
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _soldAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('tr'),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_soldAt),
    );
    if (!mounted) return;

    setState(() {
      _soldAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _soldAt.hour,
        pickedTime?.minute ?? _soldAt.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = parseMoney(_priceController.text);
    if (price == null || price < 0) {
      showAppMessage(context, 'Geçerli bir satış fiyatı girin.', error: true);
      return;
    }

    final isFree = price == 0;
    final status = isFree ? PaymentStatus.paid : _paymentStatus;
    final deposit = !isFree && status == PaymentStatus.deposit
        ? (parseMoney(_depositController.text) ?? 0)
        : 0.0;

    final sale = TicketSale(
      id: widget.existing?.id,
      customerName: _nameController.text,
      referral: _referralController.text,
      contact: _contactController.text,
      gender: _gender,
      price: price,
      quantity: _quantity,
      eventType: _eventController.text,
      paymentStatus: status,
      collectedAmount: switch (status) {
        PaymentStatus.paid => price,
        PaymentStatus.pending => 0,
        PaymentStatus.deposit => deposit,
      },
      soldAt: _soldAt,
      notes: _notesController.text,
    );

    setState(() => _saving = true);
    try {
      await ref.read(salesProvider.notifier).save(sale);
      lightTap();
      if (!mounted) return;
      Navigator.of(context).pop();
      showAppMessage(
        context,
        _isEditing ? 'Satış güncellendi.' : 'Bilet satışı kaydedildi.',
      );
    } on SaleValidationException catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showAppMessage(context, 'Kayıt sırasında bir hata oluştu.', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteExisting() async {
    final existing = widget.existing;
    if (existing?.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Satışı sil'),
        content: Text(
          '${existing!.customerName} adlı müşterinin satış kaydını silmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(salesProvider.notifier).remove(existing!.id!);
    lightTap();
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppMessage(context, 'Satış kaydı silindi.');
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerDirectoryProvider);
    final referrals = ref.watch(referralBoardProvider);
    final sales = ref.watch(saleListProvider);
    final exactCustomer = _findExactCustomer(customers);
    final suggestions = _showNameSuggestions
        ? _matchingCustomers(customers)
        : const <CustomerSummary>[];
    final eventSuggestions = _recentEvents(sales);

    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Satışı Düzenle' : 'Yeni Bilet Satışı',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: 'Satışı Sil',
                      onPressed: _saving ? null : _deleteExisting,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Müşteri Adı Soyadı + Otomatik Tamamlama
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() => _showNameSuggestions = true),
                decoration: const InputDecoration(
                  labelText: 'Müşteri Adı Soyadı *',
                  hintText: 'Örn: Zeynep Kaya',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Müşteri adı zorunludur.';
                  }
                  return null;
                },
              ),
              if (suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final customer in suggestions)
                      ActionChip(
                        avatar: Icon(
                          customer.gender.icon,
                          size: 16,
                          color: customer.gender.color,
                        ),
                        label: Text(
                          '${customer.name} (${customer.ticketCount} bilet)',
                        ),
                        onPressed: () => _selectCustomer(customer),
                      ),
                  ],
                ),
              ],
              if (exactCustomer != null && !_isEditing) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bu müşteri daha önce ${formatCount(exactCustomer.ticketCount)} bilet aldı (${formatMoney(exactCustomer.totalSpent)}).',
                          style: text.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Referans / Kaynak Kişi + Hızlı Seçim Çipleri
              TextFormField(
                controller: _referralController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Referans / Kaynak Kişi',
                  hintText: 'Örn: Ahmet Yılmaz, Instagram, Kendi Çevrem',
                  prefixIcon: const Icon(Icons.hub_outlined),
                  suffixIcon: _referralController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () =>
                              setState(() => _referralController.clear()),
                          icon: const Icon(Icons.clear_rounded, size: 18),
                        )
                      : null,
                ),
              ),
              if (referrals.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final refItem in referrals.take(8))
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(refItem.name),
                            selected:
                                normalizeKey(_referralController.text) ==
                                refItem.key,
                            onSelected: (selected) {
                              lightTap();
                              setState(() {
                                _referralController.text = selected
                                    ? refItem.name
                                    : '';
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Telefon / Instagram
              TextFormField(
                controller: _contactController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Telefon veya Instagram',
                  hintText: 'Örn: 0532... veya @kullanici',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
              ),
              const SizedBox(height: 12),

              // Cinsiyet Çipleri
              Text(
                'Cinsiyet',
                style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final gender in Gender.values)
                    ChoiceChip(
                      avatar: Icon(gender.icon, size: 16, color: gender.color),
                      label: Text(gender.label),
                      selected: _gender == gender,
                      onSelected: (_) {
                        lightTap();
                        setState(() => _gender = gender);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Fiyat + Bilet Adedi
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Satış Fiyatı (₺) *',
                        hintText: 'Örn: 1200 veya 0',
                        prefixIcon: const Icon(Icons.payments_outlined),
                        suffixIcon: TextButton(
                          onPressed: () {
                            lightTap();
                            setState(() {
                              _priceController.text = '0';
                              _paymentStatus = PaymentStatus.paid;
                            });
                          },
                          child: const Text('Ücretsiz'),
                        ),
                      ),
                      validator: (value) {
                        final parsed = parseMoney(value ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Geçerli fiyat girin.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: _quantity > 1
                                ? () {
                                    lightTap();
                                    setState(() => _quantity--);
                                  }
                                : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$_quantity',
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Adet',
                                style: text.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              lightTap();
                              setState(() => _quantity++);
                            },
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Etkinlik / Bilet Türü
              TextFormField(
                controller: _eventController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Etkinlik / Bilet Türü',
                  hintText: 'Örn: VIP, Standart, Erken Dönem',
                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                ),
              ),
              if (eventSuggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final ev in eventSuggestions)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(ev),
                            selected:
                                normalizeKey(_eventController.text) ==
                                normalizeKey(ev),
                            onSelected: (selected) {
                              lightTap();
                              setState(() {
                                _eventController.text = selected ? ev : '';
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Ödeme Durumu (0 ₺ girildiyse otomatik Ücretsiz/Davetiye sayılır)
              if (parseMoney(_priceController.text) == 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.card_giftcard_rounded,
                        size: 18,
                        color: Color(0xFF8B5CF6),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Fiyat 0 ₺ olduğu için bu kayıt Ücretsiz (Davetiye) olarak kaydedilecek.',
                          style: text.bodySmall?.copyWith(
                            color: const Color(0xFF8B5CF6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Text(
                  'Ödeme Durumu',
                  style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final status in PaymentStatus.values)
                      ChoiceChip(
                        avatar: Icon(
                          status.icon,
                          size: 16,
                          color: status.color,
                        ),
                        label: Text(status.label),
                        selected: _paymentStatus == status,
                        selectedColor: status.color.withValues(alpha: 0.16),
                        onSelected: (_) {
                          lightTap();
                          setState(() => _paymentStatus = status);
                        },
                      ),
                  ],
                ),
                if (_paymentStatus == PaymentStatus.deposit) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _depositController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Alınan Kapora Tutarı (₺) *',
                      hintText: 'Örn: 500',
                      prefixIcon: Icon(Icons.savings_outlined),
                    ),
                    validator: (value) {
                      if (_paymentStatus != PaymentStatus.deposit) return null;
                      final parsed = parseMoney(value ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Kapora tutarını girin.';
                      }
                      final price = parseMoney(_priceController.text) ?? 0;
                      if (price > 0 && parsed >= price) {
                        return 'Kapora, satış fiyatından küçük olmalı.';
                      }
                      return null;
                    },
                  ),
                ],
              ],
              const SizedBox(height: 12),

              // Satış Tarihi ve Saati
              InkWell(
                onTap: _pickDateTime,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Satış Tarihi ve Saati',
                    prefixIcon: Icon(Icons.schedule_rounded),
                    suffixIcon: Icon(Icons.edit_calendar_outlined),
                  ),
                  child: Text(
                    formatDateTime(_soldAt),
                    style: text.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Notlar
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notlar',
                  hintText: 'Masa tercihi, teslimat notu vb.',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Değişiklikleri Kaydet' : 'Satışı Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _recentEvents(List<TicketSale> sales) {
    final seen = <String>{};
    final result = <String>[];
    for (final s in sales) {
      final ev = s.eventType?.trim();
      if (ev == null || ev.isEmpty) continue;
      final key = normalizeKey(ev);
      if (seen.add(key)) {
        result.add(ev);
        if (result.length >= 6) break;
      }
    }
    return result;
  }
}
