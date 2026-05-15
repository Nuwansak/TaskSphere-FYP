import 'dart:io';

abstract class OCRApi {
  Future<String> extractTextFromImage(File imageFile);
  Future<Map<String, dynamic>> submitForVerification(String userId, String extractedText, String documentUrl);
}
