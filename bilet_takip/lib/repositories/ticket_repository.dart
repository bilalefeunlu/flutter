import '../models/ticket_sale.dart';

abstract class TicketRepository {
  Future<List<TicketSale>> getAll();

  Future<TicketSale> insert(TicketSale sale);

  Future<void> update(TicketSale sale);

  Future<void> delete(int id);
}
