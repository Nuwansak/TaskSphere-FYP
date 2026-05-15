import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../api/ocr_api.dart';

class OCRService implements OCRApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const int maxAdminAttempts = 3;

  @override
  Future<String> extractTextFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    
    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } finally {
      textRecognizer.close();
    }
  }

  /// Fetches the current verification status for a user.
  /// Returns null if no verification record exists.
  Future<Map<String, dynamic>?> getVerificationStatus(String userId) async {
    final doc = await _firestore.collection('verifications').doc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return doc.data();
  }

  @override
  Future<Map<String, dynamic>> submitForVerification(String userId, String extractedText, String documentUrl) async {
    final aiResult = _calculateValidation(extractedText);

    // If AI rejects, return immediately without saving to Firestore.
    if (aiResult['status'] == 'rejected') {
      debugPrint('DEBUG: AI rejected document (confidence: ${aiResult['confidence']}%). Not saving.');
      return aiResult;
    }

    // AI accepted — save to Firestore as 'pending' for admin review
    final docRef = _firestore.collection('verifications').doc(userId);

    // Read existing doc to get current attempt count
    final existingDoc = await docRef.get();
    int currentAttempts = 0;
    if (existingDoc.exists && existingDoc.data() != null) {
      currentAttempts = existingDoc.data()!['attemptCount'] ?? 0;
    }
    final newAttemptCount = currentAttempts + 1;

    // Delete then create to satisfy Firestore 'create' rules
    try {
      await docRef.delete();
    } catch (e) {
      debugPrint('DEBUG: Delete failed (normal if first time): $e');
    }

    final data = {
      'extractedText': extractedText,
      'documentUrl': documentUrl, // SAVING THE URL HERE
      'status': 'pending',
      'confidence': aiResult['confidence'],
      'attemptCount': newAttemptCount,
      'submittedAt': FieldValue.serverTimestamp(),
      'processedAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(data);
    debugPrint('DEBUG: Saved to Firestore (attempt #$newAttemptCount)');

    return {
      'status': 'pending',
      'confidence': aiResult['confidence'],
      'attemptCount': newAttemptCount,
    };
  }

  Map<String, dynamic> _calculateValidation(String text) {
    final lowerText = text.toLowerCase();
    final keywords = [
      'certificate', 'issued by', 'certified', 'qualification', 
      'awarded', 'completion', 'training'
    ];
    
    int matchedKeywords = 0;
    for (final word in keywords) {
      if (lowerText.contains(word)) {
        matchedKeywords++;
      }
    }

    final dateRegex = RegExp(r'\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}');
    final hasDate = dateRegex.hasMatch(lowerText);

    final rawConfidence = (matchedKeywords / 7) * 80 + (hasDate ? 20 : 0);
    final confidence = rawConfidence.round().clamp(0, 100);

    String status = 'rejected';
    if (confidence >= 40) {
      status = 'pending';
    }

    return {
      'status': status,
      'confidence': confidence,
    };
  }
}
