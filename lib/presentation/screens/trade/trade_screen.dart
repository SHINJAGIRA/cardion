import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trade_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../../core/utils/currency_formatter.dart';

class TradeScreen extends StatefulWidget {
  const TradeScreen({super.key});

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _typeController = TextEditingController(); // e.g. "Amazon"
  
  @override
  void dispose() {
    _codeController.dispose();
    _amountController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TradeProvider>(
      builder: (context, provider, child) {
        // Auto-fill code from OCR if available and field is empty or matches previous scan
        if (provider.scannedCode != null && _codeController.text != provider.scannedCode) {
           // Only update if it's a new scan to avoid overwriting user edits loop
           // For simplicity in this demo, we just set it when it comes in.
           // A better approach would be to listen to a stream or use a reaction.
           // Here we just set it if the provider has a code.
           WidgetsBinding.instance.addPostFrameCallback((_) {
             if (provider.scannedCode != null) {
                _codeController.text = provider.scannedCode!;
             }
           });
        }

        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(title: const Text('Sell Gift Card')),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Picker Area
                    // Image Picker Area
                    GestureDetector(
                      onTap: provider.pickImage,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          border: Border.all(color: Theme.of(context).colorScheme.secondary, width: 1, style: BorderStyle.solid), // Dotted is hard without package, solid thin is fine for minimal
                          borderRadius: BorderRadius.circular(0), // Sharp corners
                          image: provider.selectedImage != null
                              ? DecorationImage(
                                  image: FileImage(provider.selectedImage!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: provider.selectedImage == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.crop_free, size: 48, color: Theme.of(context).colorScheme.secondary),
                                  const SizedBox(height: 16),
                                  Text(
                                    'SCAN CARD',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      letterSpacing: 2.0,
                                      color: Theme.of(context).colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Card Details Form
                    // Card Details Form
                    TextField(
                      controller: _typeController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'CARD TYPE',
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _codeController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'CODE',
                        prefixIcon: Icon(Icons.pin),
                        helperText: 'AUTO-DETECTED OR MANUAL',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'AMOUNT',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      onChanged: (val) => provider.updateAmount(val),
                    ),
                    const SizedBox(height: 24),

                    // Payout Info
                    // Payout Info
                    const SizedBox(height: 24),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'ESTIMATED PAYOUT',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.secondary,
                                  letterSpacing: 1.5,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                             CurrencyFormatter.format(provider.estimatedPayout),
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Submit Button
                    CustomButton(
                      text: 'SELL NOW',
                      onPressed: () {
                         // Basic validation
                         if (provider.selectedImage == null) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Please scan a card image')),
                           );
                           return;
                         }
                         if (_amountController.text.isEmpty) return;
                         if (_codeController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Please enter or scan the card code')),
                           );
                           return;
                         }

                         final amount = double.tryParse(_amountController.text) ?? 0.0;
                         
                         final user = Provider.of<AuthProvider>(context, listen: false).user;
                         if (user == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('User not logged in')),
                           );
                           return;
                         }

                         provider.sellCard(user.uid, _typeController.text, amount, _codeController.text).then((_) {
                           if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Transaction Submitted!')),
                           );
                           // Reset UI
                           _codeController.clear();
                           _amountController.clear();
                           _typeController.clear();
                         }).catchError((e) {
                           if (!context.mounted) return;
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                           );
                         });
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            // Loading Overlay with Progress
            if (provider.isLoading)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Processing...', style: TextStyle(color: Colors.white, fontSize: 18)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 200,
                        child: LinearProgressIndicator(
                          value: provider.uploadProgress > 0 ? provider.uploadProgress : null,
                          backgroundColor: Colors.white24,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      if (provider.uploadProgress > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Uploading ${(provider.uploadProgress * 100).toStringAsFixed(0)}%',
                             style: const TextStyle(color: Colors.white70),
                          ),
                        )
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
