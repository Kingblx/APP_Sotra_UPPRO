import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../models/ticket.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  late AppUser _user;
  late List<Ticket> _transactions;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final logged = await AuthService.isLoggedIn();
    final user = await AuthService.loadUser();

    setState(() {
      _isLoggedIn = logged;
      _user = user;
      _transactions = MockData.getTransactions();
      _isLoading = false;
    });
  }

  Future<void> _openLogin() async {
    context.push('/login').then((_) async {
      await _loadState();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_isLoggedIn) {
      // Verrouille l’interface tant que l’utilisateur n’est pas connecté.
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_rounded,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Connectez-vous pour accéder à vos tickets et à votre solde.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Créez un compte ou connectez-vous depuis la page Profil, '
              'puis revenez ici pour utiliser cette fonctionnalité.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _openLogin,
              icon: const Icon(Icons.login_rounded),
              label: const Text('Se connecter'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final currencyFormatter =
        NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        _buildBalanceCard(context, currencyFormatter),
        const SizedBox(height: 16),
        _buildActionsRow(context),
        const SizedBox(height: 16),
        _buildHistoryCard(currencyFormatter),
      ],
    );
  }

  Widget _buildBalanceCard(
    BuildContext context,
    NumberFormat currencyFormatter,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF009E60),
            Color(0xFF00C27A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Carte SOTRA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const Icon(
                Icons.contactless_rounded,
                color: Colors.white70,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Solde disponible',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _user.balance),
            duration: const Duration(milliseconds: 800),
            builder: (context, value, child) {
              return Text(
                currencyFormatter.format(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '****  ****  ****  1234',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'YAM',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _showBuyTicketDialog(context),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text('Acheter'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => _showRechargeDialog(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text('Recharger'),
          ),
        ),
      ],
    );
  }

  // Opérateurs mobiles simulés
  final List<Map<String, dynamic>> _mobileOperators = [
    {'name': 'Orange Money', 'color': Colors.orange, 'icon': Icons.wallet_rounded},
    {'name': 'MTN MoMo', 'color': Colors.yellow.shade700, 'icon': Icons.account_balance_wallet_rounded},
    {'name': 'Wave', 'color': Colors.blue, 'icon': Icons.waves_rounded},
    {'name': 'Moov Money', 'color': Colors.blue.shade900, 'icon': Icons.attach_money_rounded},
  ];

  void _showRechargeDialog(BuildContext context) {
    final amounts = [500, 1000, 2000, 5000, 10000];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recharger - Étape 1/2',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Choisissez un montant'),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: amounts.length,
                itemBuilder: (context, index) {
                  return ActionChip(
                    label: Text('${amounts[index]} F'),
                    onPressed: () {
                      Navigator.pop(context);
                      _showRechargeOperatorDialog(context, amounts[index].toDouble());
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRechargeOperatorDialog(BuildContext context, double amount) {
    String? selectedOperator;
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recharger - Étape 2/2',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${amount.toInt()} FCFA',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Moyen de paiement', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _mobileOperators.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final op = _mobileOperators[index];
                      final isSelected = selectedOperator == op['name'];
                      return InkWell(
                        onTap: () => setState(() => selectedOperator = op['name']),
                        child: Container(
                          width: 80,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? const Color(0xFF009E60) : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: isSelected ? const Color(0xFF009E60).withOpacity(0.1) : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(op['icon'], color: op['color']),
                              const SizedBox(height: 4),
                              Text(
                                op['name'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Numéro de téléphone',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Requis';
                    if (value.length < 10) return 'Numéro invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (selectedOperator == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Veuillez choisir un opérateur')),
                        );
                        return;
                      }
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(context);
                        _processRecharge(amount);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Confirmer le paiement'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _processRecharge(double amount) async {
    setState(() => _isLoading = true);
    // Simulation délai réseau
    await Future.delayed(const Duration(seconds: 2));
    
    // Ajout transaction historique
    final newTx = Ticket(
      id: 'rech_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      description: 'Rechargement Mobile Money',
      amount: amount,
      status: TicketStatus.used, // Rechargement considéré comme "utilisé/validé"
    );

    setState(() {
      _transactions.insert(0, newTx);
    });
    
    final newBalance = _user.balance + amount;
    await AuthService.updateBalance(newBalance);
    await _loadState();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Compte rechargé de ${amount.toInt()} FCFA avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showBuyTicketDialog(BuildContext context) {
    final lines = MockData.getBusLines();
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Acheter un ticket',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Sélectionnez votre ligne'),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: lines.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final line = lines[index];
                  // Prix fixe 200F pour l'exemple, 500F si ID commence par 3 ou 4 (express simulé)
                  final price = (line.id.startsWith('3') || line.id.startsWith('4')) ? 500.0 : 200.0;
                  
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: line.color,
                      child: Text(
                        line.id,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                    title: Text(line.name),
                    subtitle: Text(line.route),
                    trailing: Text('${price.toInt()} F', style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      _processPurchase(price, 'Ticket ${line.name}', line.id);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPurchase(double amount, String description, String lineId) async {
    // Note: Le débit se fera à la validation par le chauffeur ou immédiatement selon les règles métier.
    // L'utilisateur a demandé : "le ticket est mis en attente... et le montant present dans la carte est adequat le payement sera valider"
    // On va débiter maintenat pour simplifier (réserver les fonds) et mettre en statut "Pending".
    
    if (_user.balance < amount) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Solde insuffisant pour cet achat.'),
          backgroundColor: Colors.red,
          action: SnackBarAction(label: 'Recharger', onPressed: () => _showRechargeDialog(context)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    // Créer un ticket "en attente" avec un ID unique
    final ticketId = 'TICKET-${DateTime.now().millisecondsSinceEpoch}';
    
    // On débite localement le solde "réservé"
    final newBalance = _user.balance - amount;
    await AuthService.updateBalance(newBalance);
    
    // Ajouter à l'historique en "PENDING"
    final newTicket = Ticket(
      id: ticketId,
      date: DateTime.now(),
      description: '$description (En attente)',
      amount: -amount,
      status: TicketStatus.pending,
    );
    
    setState(() {
      _transactions.insert(0, newTicket);
    });
    
    await _loadState();

    if (!mounted) return;
    _showTicketQr(ticketId, description, amount, lineId);
  }

  void _showTicketQr(String ticketId, String description, double amount, String lineId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_2_rounded, color: Color(0xFF009E60), size: 64),
              const SizedBox(height: 16),
              const Text(
                'Ticket en attente',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(description, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(
                'Ligne $lineId • ${amount.toInt()} FCFA',
                style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              // Code QR complet
              // Format: TRANSACTION:id|MONTANT:-200|DATE:...|DESC:...|LIGNE:201
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: QrImageView(
                  data: 'TRANSACTION:$ticketId|MONTANT:-$amount|DATE:${DateTime.now().toIso8601String()}|DESC:$description|LIGNE:$lineId',
                  version: QrVersions.auto,
                  gapless: false,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Présentez ce code au chauffeur de la ligne pour valider et finaliser le paiement.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: SimpleDialogOption( // Hack pour avoir un bouton pleine largeur style iOS ? Non, ElevatedButton mieux
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer et voir historique'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(NumberFormat currencyFormatter) {
    // Limiter à 5 transactions pour l'aperçu
    final displayedTransactions = _transactions.take(5).toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historique',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    context.push('/history');
                  },
                  icon: const Icon(Icons.list_rounded, size: 18),
                  label: const Text('Voir tout'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedTransactions.length,
              separatorBuilder: (_, __) => const Divider(height: 8),
              itemBuilder: (context, index) {
                final tx = displayedTransactions[index];
                final isCredit = tx.amount > 0;
                final icon = isCredit
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded;
                final color = isCredit ? Colors.green : Colors.red;

                return ListTile(
                  onTap: () {
                    context.push('/transaction/${tx.id}');
                  },
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(icon, color: color),
                  ),
                  title: Text(tx.description),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(tx.date),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (isCredit ? '+ ' : '- ') +
                            currencyFormatter.format(tx.amount.abs()),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey[400],
                        size: 20,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


