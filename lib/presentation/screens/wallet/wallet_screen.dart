import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/utils/currency_formatter.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch wallet data when screen inits
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        Provider.of<WalletProvider>(context, listen: false).init(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletProvider>(
      builder: (context, wallet, child) {
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              final user = Provider.of<AuthProvider>(context, listen: false).user;
              if (user != null) {
                await wallet.loadTransactions(user.uid);
              }
            },
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Balance Card
                // Minimalist Balance Display
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 48.0),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Text(
                        'TOTAL BALANCE',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              letterSpacing: 2.0,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        CurrencyFormatter.format(wallet.balance),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 56, // Massive font
                              fontWeight: FontWeight.w300,
                            ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24),
                const SizedBox(height: 24),
                const SizedBox(height: 24),
                
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                
                // Transactions List
                if (wallet.isLoading && wallet.transactions.isEmpty)
                   const Center(child: CircularProgressIndicator())
                else if (wallet.transactions.isEmpty)
                   const Center(child: Padding(
                     padding: EdgeInsets.all(32.0),
                     child: Text('No transactions yet'),
                   ))
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: wallet.transactions.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final transaction = wallet.transactions[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.transparent,
                          child: Icon(
                            Icons.arrow_outward, 
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          transaction.cardType.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          DateFormat('MMM d • h:mm a').format(transaction.timestamp).toUpperCase(),
                          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.secondary),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '+ ${CurrencyFormatter.format(transaction.payoutAmount)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold, 
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                             Text(
                              transaction.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                color: transaction.status == 'completed' ? Colors.white : Colors.white54,
                                letterSpacing: 1.0,
                              ),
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
      },
    );
  }
}
