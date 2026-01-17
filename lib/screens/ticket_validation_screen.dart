import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class TicketValidationScreen extends StatefulWidget {
  final Map<String, String> ticketData;

  const TicketValidationScreen({
    super.key,
    required this.ticketData,
  });

  @override
  State<TicketValidationScreen> createState() => _TicketValidationScreenState();
}

class _TicketValidationScreenState extends State<TicketValidationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isValidating = false;
  bool? _validationResult;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  bool _isTicketValid() {
    // Un ticket est valide si le montant est négatif (débit = achat de ticket)
    final amount = double.tryParse(widget.ticketData['MONTANT'] ?? '0') ?? 0;
    return amount < 0;
  }

  Future<void> _validateTicket(bool accept) async {
    setState(() => _isValidating = true);

    // Simulation de validation
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _isValidating = false;
      _validationResult = accept;
    });

    _animationController.forward();

    // Attendre l'animation puis retourner au dashboard
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    context.go('/driver-dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    
    final transactionId = widget.ticketData['TRANSACTION'] ?? 'N/A';
    final amount = double.tryParse(widget.ticketData['MONTANT'] ?? '0') ?? 0;
    final dateStr = widget.ticketData['DATE'] ?? '';
    final description = widget.ticketData['DESC'] ?? 'N/A';
    
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (e) {
      date = DateTime.now();
    }

    final isTicketValid = _isTicketValid();

    if (_validationResult != null) {
      return _buildResultScreen(_validationResult!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation du ticket'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Statut du ticket
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isTicketValid
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isTicketValid ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isTicketValid
                        ? Icons.check_circle_rounded
                        : Icons.warning_rounded,
                    color: isTicketValid ? Colors.green : Colors.orange,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTicketValid ? 'Ticket valide' : 'Attention',
                          style: TextStyle(
                            color: isTicketValid ? Colors.green : Colors.orange,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isTicketValid
                              ? 'Ce ticket peut être validé'
                              : 'Vérifiez les informations',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Détails du ticket
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Détails du ticket',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      icon: Icons.receipt_long_rounded,
                      label: 'ID Transaction',
                      value: transactionId,
                    ),
                    if (widget.ticketData.containsKey('LIGNE')) ...[
                      const Divider(height: 24),
                      _buildDetailRow(
                        icon: Icons.directions_bus_rounded,
                        label: 'Ligne demandée',
                        value: widget.ticketData['LIGNE']!,
                        valueColor: Colors.blue[800],
                      ),
                    ],
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.description_rounded,
                      label: 'Description',
                      value: description,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date',
                      value: DateFormat('dd/MM/yyyy').format(date),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.access_time_rounded,
                      label: 'Heure',
                      value: DateFormat('HH:mm:ss').format(date),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.payments_rounded,
                      label: 'Montant à valider',
                      value: currencyFormatter.format(amount.abs()),
                      valueColor: amount < 0 ? Colors.red : Colors.green,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Boutons de validation
            if (!_isValidating) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => _validateTicket(true),
                  icon: const Icon(Icons.check_circle_rounded, size: 24),
                  label: const Text(
                    'Valider le ticket',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => _validateTicket(false),
                  icon: const Icon(Icons.cancel_rounded, size: 24),
                  label: const Text(
                    'Refuser',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ] else
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Validation en cours...',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultScreen(bool success) {
    return Scaffold(
      backgroundColor: success ? Colors.green : Colors.red,
      body: Center(
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.elasticOut,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Icon(
                  success ? Icons.check_rounded : Icons.close_rounded,
                  size: 80,
                  color: success ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                success ? 'Ticket validé !' : 'Ticket refusé',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                success
                    ? 'Le passager peut embarquer'
                    : 'Le passager ne peut pas embarquer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
