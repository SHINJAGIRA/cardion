import 'dart:io';
import 'dart:convert';
import '../models/transaction_model.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';

abstract class TransactionRepository {
  Future<List<TransactionModel>> getTransactions(String userId);
  Future<void> addTransaction(String userId, File cardImage, String cardType, double amount, double rate, String cardCode, {Function(double)? onProgress});
}


class TransactionRepositoryImpl implements TransactionRepository {
  @override
  Future<List<TransactionModel>> getTransactions(String userId) async {
    final response = await http.get(Uri.parse('${AppConstants.baseUrl}/wallet/$userId/transactions'));
    
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TransactionModel(
        id: json['id'],
        userId: json['userId'],
        cardType: json['cardType'],
        amount: (json['amount'] as num).toDouble(),
        rate: (json['rate'] as num).toDouble(),
        payoutAmount: (json['payoutAmount'] as num).toDouble(),
        imageUrl: json['imageUrl'],
        status: json['status'],
        timestamp: DateTime.parse(json['timestamp']),
      )).toList();
    } else {
      throw Exception('Failed to load transactions');
    }
  }

  @override
  Future<void> addTransaction(String userId, File cardImage, String cardType, double amount, double rate, String cardCode, {Function(double)? onProgress}) async {
    
    // Create Multipart Request
    var request = http.MultipartRequest('POST', Uri.parse('${AppConstants.baseUrl}/trade'));
    
    request.fields['userId'] = userId;
    request.fields['cardType'] = cardType;
    request.fields['amount'] = amount.toString();
    request.fields['cardCode'] = cardCode;
    
    // Add Image
    request.files.add(await http.MultipartFile.fromPath('image', cardImage.path));

    // Send Request
    // Note: http package doesn't support granular upload progress out of the box easily without streaming. 
    // For this MVP, we will simulate progress or just await response.
    // If progress is strictly needed, we'd wrap the stream, but let's simplify for Node migration speed.
    if (onProgress != null) onProgress(0.1);
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (onProgress != null) onProgress(1.0);

    if (response.statusCode != 201) {
       throw Exception(jsonDecode(response.body)['error']);
    }
  }
}
