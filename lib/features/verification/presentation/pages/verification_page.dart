import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../domain/repositories/verification_repository.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  bool _isVerified = true; // Mock: true for demo
  bool _isUploading = false;

  Future<void> _uploadCertificate() async {
    setState(() => _isUploading = true);

    try {
      await context
          .read<VerificationRepository>()
          .uploadCertificate('mock/local/path/certificate.pdf');
      setState(() {
        _isUploading = false;
        _isVerified = true;
      });
    } catch (_) {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Verification'),
        backgroundColor: AppTheme.secondaryTeal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.lgSpacing),
        child: Column(
          children: [
            const SizedBox(height: AppTheme.lgSpacing),
            
            // Verification Status
            _VerificationStatusCard(
              isVerified: _isVerified,
            ),
            
            const SizedBox(height: AppTheme.lgSpacing),
            
            // QR Code Section (only show if verified)
            if (_isVerified) ...[
              const Text(
                'Your Verified QR Code',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AppTheme.mdSpacing),
              
              // QR Code
              Container(
                padding: const EdgeInsets.all(AppTheme.mdSpacing),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: 'TASKSPHERE_USER_001_VERIFIED',
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  errorCorrectionLevel: QrErrorCorrectLevel.M,
                ),
              ),
              
              const SizedBox(height: AppTheme.mdSpacing),
              
              Text(
                'Scan this QR code to verify your identity',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppTheme.lgSpacing),
              
              // Verification Details
              _VerificationDetailsCard(),
            ] else ...[
              // Upload Certificate Section
              const Text(
                'Upload Your Certificate',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AppTheme.smSpacing),
              const Text(
                'Upload your professional certificate for verification. We\'ll use OCR to verify your credentials.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.lgSpacing),
              
              // Upload Area
              _UploadArea(
                isUploading: _isUploading,
                onUpload: _uploadCertificate,
              ),
              
              const SizedBox(height: AppTheme.lgSpacing),
              
              // Info Card
              _InfoCard(),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerificationStatusCard extends StatelessWidget {
  final bool isVerified;

  const _VerificationStatusCard({required this.isVerified});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lgSpacing),
      decoration: BoxDecoration(
        color: isVerified 
            ? AppTheme.successGreen.withOpacity(0.1) 
            : AppTheme.warningYellow.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
        border: Border.all(
          color: isVerified ? AppTheme.successGreen : AppTheme.warningYellow,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isVerified 
                  ? AppTheme.successGreen.withOpacity(0.2) 
                  : AppTheme.warningYellow.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isVerified ? Icons.verified : Icons.pending,
              size: 32,
              color: isVerified ? AppTheme.successGreen : AppTheme.warningYellow,
            ),
          ),
          const SizedBox(width: AppTheme.mdSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isVerified ? 'Verified Professional' : 'Pending Verification',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? AppTheme.successGreen : AppTheme.warningYellow,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isVerified 
                      ? 'Your identity has been verified' 
                      : 'Your certificate is being reviewed',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadArea extends StatelessWidget {
  final bool isUploading;
  final VoidCallback onUpload;

  const _UploadArea({
    required this.isUploading,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.xlSpacing),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
        border: Border.all(
          color: AppTheme.primaryBlue.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: isUploading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                    ),
                  )
                : const Icon(
                    Icons.upload_file,
                    size: 40,
                    color: AppTheme.primaryBlue,
                  ),
          ),
          const SizedBox(height: AppTheme.mdSpacing),
          Text(
            isUploading ? 'Uploading & Processing...' : 'Tap to upload certificate',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.smSpacing),
          Text(
            'Supported: PDF, JPG, PNG',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppTheme.mdSpacing),
          CustomButton(
            text: 'Select File',
            width: 150,
            height: 44,
            onPressed: onUpload,
          ),
        ],
      ),
    );
  }
}

class _VerificationDetailsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mdSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verification Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.mdSpacing),
            _DetailRow(
              label: 'Verified On',
              value: 'January 15, 2024',
            ),
            _DetailRow(
              label: 'Certificate ID',
              value: 'CERT-2024-001',
            ),
            _DetailRow(
              label: 'Expiry Date',
              value: 'January 15, 2025',
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.mdSpacing),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.primaryBlue,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Verification typically takes 24-48 hours. Once verified, you\'ll receive a verified badge and QR code.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
