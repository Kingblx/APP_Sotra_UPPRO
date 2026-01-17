enum TicketStatus { valid, used, expired, pending }

class Ticket {
  final String id;
  final DateTime date;
  final String description;
  final double amount;
  final TicketStatus status;

  const Ticket({
    required this.id,
    required this.date,
    required this.description,
    required this.amount,
    this.status = TicketStatus.used,
  });
}


