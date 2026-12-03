import 'package:flutter/foundation.dart';

/// Dedicated OCR Service to extract Telebirr and CBE transaction reference codes
/// from payment receipt screenshots using multimodal vision with zero fluff.
class ReceiptOcrService {
  ReceiptOcrService._();

  /// Scans receipt base64 image for Telebirr / CBE transaction references.
  /// Gemini runs on the BISHE AI server ([askAiServer]); the Gemini key never reaches
  /// this device. Returns null when the server is not available (e.g. signed out).
  static Future<String?> scanReferenceFromBase64({
    required String base64Image,
    required Future<Map<String, dynamic>?> Function(Map<String, dynamic> request) askAiServer,
  }) async {
    try {
      // Clean base64 string
      String cleanBase64 = base64Image;
      if (cleanBase64.contains(',')) {
        cleanBase64 = cleanBase64.split(',').last;
      }
      cleanBase64 = cleanBase64.replaceAll(RegExp(r'\s+'), '');

      final data = await askAiServer({
        'contents': [
          {
            'parts': [
              {
                'text': 'You are an OCR receipt scanner for Ethiopian digital payments (Telebirr and Commercial Bank of Ethiopia CBE). '
                    'Extract the 8-to-15 character alphanumeric transaction reference number (e.g. Telebirr code starting with DKK or CBE transaction starting with FT, or receipt transaction number). '
                    'Return ONLY the exact alphanumeric reference string in plain text without any explanation, markdown, punctuation or quotes. If none found, reply NONE.',
              },
              {
                'inlineData': {
                  'mimeType': 'image/jpeg',
                  'data': cleanBase64,
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'maxOutputTokens': 30,
        }
      }).timeout(const Duration(seconds: 20));

      if (data == null || data['error'] != null) return null;
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'];
        final parts = content?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          final rawText = (parts[0]['text'] as String?)?.trim() ?? '';
          final clean = rawText.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
          if (clean.isNotEmpty && clean.toLowerCase() != 'none' && clean.length >= 6) {
            return clean;
          }
        }
      }
    } catch (e) {
      debugPrint('ReceiptOcrService error: $e');
    }
    return null;
  }
}
