import '../models/ticket_sale.dart';
import 'ticket_repository.dart';

class MemoryTicketRepository implements TicketRepository {
  MemoryTicketRepository({List<TicketSale>? seed}) : _items = [...?seed] {
    var maxId = 0;
    for (final sale in _items) {
      final id = sale.id ?? 0;
      if (id > maxId) maxId = id;
    }
    _nextId = maxId + 1;
  }

  final List<TicketSale> _items;
  late int _nextId;

  @override
  Future<List<TicketSale>> getAll() async {
    final copy = [..._items]..sort(compareSales);
    return List.unmodifiable(copy);
  }

  @override
  Future<TicketSale> insert(TicketSale sale) async {
    final stored = sale.normalized().withId(_nextId++);
    _items.add(stored);
    return stored;
  }

  @override
  Future<void> update(TicketSale sale) async {
    final id = sale.id;
    if (id == null) {
      throw StateError('Güncellenecek satışın kimliği yok.');
    }
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw StateError('Satış bulunamadı.');
    }
    _items[index] = sale.normalized().withId(id);
  }

  @override
  Future<void> delete(int id) async {
    final before = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length == before) {
      throw StateError('Satış bulunamadı.');
    }
  }
}
