import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class WalletProvider extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepositoryImpl();

  double _balance = 0.0;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  double get balance => _balance;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  void init(String userId) {
    fetchBalance(userId);
    loadTransactions(userId);
  }

  Future<void> fetchBalance(String userId) async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/wallet/$userId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _balance = (data['balance'] as num).toDouble();
        notifyListeners();
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> loadTransactions(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _transactions = await _repository.getTransactions(userId);
      // Also refresh balance when loading transactions
      fetchBalance(userId); 
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
