import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class CardScannerService {
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  static final Map<String, RegExp> _cardPatterns = {
    'Amazon': RegExp(r'[A-Z0-9]{4}-[A-Z0-9]{6}-[A-Z0-9]{4,5}'),
    'iTunes': RegExp(r'X[A-Z0-9]{15}'),
    'Steam': RegExp(r'[A-Z0-9]{5}-[A-Z0-9]{5}-[A-Z0-9]{5}'),
    'Generic': RegExp(r'[A-Z0-9]{4}[ -]?[A-Z0-9]{4}[ -]?[A-Z0-9]{4}[ -]?[A-Z0-9]{4}'),
  };

  Future<String?> scanImage(InputImage inputImage, {String cardType = 'Generic'}) async {
    try {
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      return extractValidCode(recognizedText.text, cardType);
    } catch (e) {
      // Log error (in a real app, use a logger)
      return null;
    }
  }

  String? extractValidCode(String rawText, String cardType) {
    // Default to Generic if type not found
    final RegExp pattern = _cardPatterns[cardType] ?? _cardPatterns['Generic']!;
    
    // Split by lines to avoid multi-line matching issues if not desired, 
    // or just search the whole block. searching whole block is robust for wrapped lines 
    // but regex might be line-bound. Let's iterate matches.
    
    // Important: The regexes provided by user might be sensitive to spaces/hyphens. 
    // The Amazon one expects hyphens. The generic one allows optional spaces/hyphens.
    
    final Iterable<RegExpMatch> matches = pattern.allMatches(rawText);
    if (matches.isNotEmpty) {
      // Return the first match. 
      // For Generic, we want to return a clean string (no spaces/dashes).
      // For others like Amazon/Steam, the format usually INCLUDES dashes as standard.
      // However, usually backend expects raw alphanumeric for hashing.
      // Let's standardise: return the EXACT match found by regex for display, 
      // but we might need a separate method for "cleaning" before hashing if required.
      // The prompt says "return the extracted text".
      
      String code = matches.first.group(0)!;
      
      // Post-processing mainly for Generic to look clean
      if (cardType == 'Generic' || !_cardPatterns.containsKey(cardType)) {
         return code.replaceAll(RegExp(r'[ -]'), '');
      }
      return code;
    }
    return null;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
