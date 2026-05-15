import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/backend/ocr_service.dart';

enum VerificationStatus { idle, loading, picking, uploading, extracting, submitting, success, error }

class VerificationProvider extends ChangeNotifier {
  final OCRService _ocrService = OCRService();
  
  VerificationStatus _status = VerificationStatus.idle;
  String? _extractedText;
  String? _errorMessage;

  // Firestore verification state
  String? _firestoreStatus;   // 'pending', 'verified', 'rejected', or null
  int _attemptCount = 0;
  int _maxAttempts = OCRService.maxAdminAttempts;

  VerificationStatus get status => _status;
  String? get extractedText => _extractedText;
  String? get errorMessage => _errorMessage;
  String? get firestoreStatus => _firestoreStatus;
  int get attemptCount => _attemptCount;
  int get attemptsRemaining => (_maxAttempts - _attemptCount).clamp(0, _maxAttempts);
  bool get isVerified => _firestoreStatus == 'verified';
  bool get isPending => _firestoreStatus == 'pending';
  bool get isRejected => _firestoreStatus == 'rejected';
  bool get canSubmit {
    if (_firestoreStatus == null) return true;       // Never submitted
    if (_firestoreStatus == 'verified') return false; // Already approved
    if (_firestoreStatus == 'pending') return false;  // Waiting for admin
    if (_firestoreStatus == 'rejected') {
      return _attemptCount < _maxAttempts;           // Can retry if under limit
    }
    return false;
  }

  void reset() {
    _status = VerificationStatus.idle;
    _extractedText = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Load the current verification status from Firestore
  Future<void> loadVerificationStatus(String userId) async {
    _status = VerificationStatus.loading;
    notifyListeners();

    try {
      final data = await _ocrService.getVerificationStatus(userId);
      if (data != null) {
        _firestoreStatus = data['status'];
        _attemptCount = data['attemptCount'] ?? 0;
      } else {
        _firestoreStatus = null;
        _attemptCount = 0;
      }
      _status = VerificationStatus.idle;
    } catch (e) {
      _status = VerificationStatus.idle;
      debugPrint('Error loading verification status: $e');
    }
    notifyListeners();
  }

  Future<void> pickAndVerify(String userId) async {
    // Safety check
    if (!canSubmit) {
      _status = VerificationStatus.error;
      if (isVerified) {
        _errorMessage = 'Your account is already verified.';
      } else if (isPending) {
        _errorMessage = 'Your submission is under review. Please wait for admin response.';
      } else {
        _errorMessage = 'You have used all ${ _maxAttempts} attempts. Contact support.';
      }
      notifyListeners();
      return;
    }

    try {
      _status = VerificationStatus.picking;
      notifyListeners();

      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
      
      if (pickedFile == null) {
        _status = VerificationStatus.idle;
        notifyListeners();
        return;
      }

      final file = File(pickedFile.path);

      // 1. Upload to Firebase Storage first
      _status = VerificationStatus.uploading;
      notifyListeners();

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('verifications')
          .child(userId)
          .child('doc_${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await storageRef.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // 2. Extract text (OCR)
      _status = VerificationStatus.extracting;
      notifyListeners();

      final text = await _ocrService.extractTextFromImage(file);
      
      if (text.trim().isEmpty) {
        _status = VerificationStatus.error;
        _errorMessage = 'No text found in document. Please try a clearer image.';
        notifyListeners();
        return;
      }

      _extractedText = text;
      _status = VerificationStatus.submitting;
      notifyListeners();

      // 3. Submit to Firestore with the URL
      final result = await _ocrService.submitForVerification(userId, text, downloadUrl);
      final finalStatus = result['status'];
      
      if (finalStatus == 'rejected') {
        _status = VerificationStatus.error;
        _errorMessage = 'Document rejected by AI. Please provide a valid certificate image.';
      } else {
        _firestoreStatus = 'pending';
        _attemptCount = result['attemptCount'] ?? (_attemptCount + 1);
        _status = VerificationStatus.success;
      }
      
      notifyListeners();

    } catch (e) {
      _status = VerificationStatus.error;
      _errorMessage = 'An error occurred: $e';
      notifyListeners();
    }
  }
}
