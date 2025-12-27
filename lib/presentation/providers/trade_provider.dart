import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../core/utils/card_scanner_service.dart';
import '../../data/repositories/transaction_repository.dart';

class TradeProvider extends ChangeNotifier {
  final CardScannerService _scannerService = CardScannerService();
  final TransactionRepository _repository = TransactionRepositoryImpl();

  File? _selectedImage;
  String? _scannedCode;
  bool _isLoading = false;
  double _rate = 0.75; // Mock rate
  double _estimatedPayout = 0.0;

  File? get selectedImage => _selectedImage;
  String? get scannedCode => _scannedCode;
  bool get isLoading => _isLoading;
  double get estimatedPayout => _estimatedPayout;
  double get rate => _rate;

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      _selectedImage = File(image.path);
      notifyListeners();
      await _scanCard();
    }
  }

  Future<void> _scanCard() async {
    if (_selectedImage == null) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      final inputImage = InputImage.fromFile(_selectedImage!);
      final code = await _scannerService.scanImage(inputImage);
      if (code != null) {
        _scannedCode = code;
      }
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateAmount(String amountStr) {
    if (amountStr.isEmpty) {
      _estimatedPayout = 0.0;
    } else {
      final amount = double.tryParse(amountStr) ?? 0.0;
      _estimatedPayout = amount * _rate;
    }
    notifyListeners();
  }

  final List<DateTime> _submissionTimestamps = [];
  double _uploadProgress = 0.0;
  
  double get uploadProgress => _uploadProgress;

  bool _isRateLimited(String userId) {
    final now = DateTime.now();
    // Remove timestamps older than 1 minute
    _submissionTimestamps.removeWhere((ts) => now.difference(ts).inMinutes >= 1);
    
    // Check count
    if (_submissionTimestamps.length >= 3) {
      return true;
    }
    
    _submissionTimestamps.add(now);
    return false;
  }

  Future<void> sellCard(String userId, String cardType, double amount, String code) async {
    if (_selectedImage == null) return;
    
    if (_isRateLimited(userId)) {
      throw Exception("Rate limit exceeded. Please wait a minute before trying again.");
    }

    _isLoading = true;
    _uploadProgress = 0.0;
    notifyListeners();

    try {
      await _repository.addTransaction(
        userId, 
        _selectedImage!, 
        cardType, 
        amount, 
        _rate, 
        code,
        onProgress: (progress) {
          _uploadProgress = progress;
          notifyListeners();
        }
      );
      _selectedImage = null;
      _scannedCode = null;
      _estimatedPayout = 0.0;
      _uploadProgress = 0.0;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
