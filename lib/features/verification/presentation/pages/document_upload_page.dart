import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../bloc/verification_provider.dart';

class DocumentUploadPage extends StatefulWidget {
  const DocumentUploadPage({super.key});

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  @override
  void initState() {
    super.initState();
    // Load verification status when page opens
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<VerificationProvider>().loadVerificationStatus(userId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Verification'),
      ),
      body: Consumer<VerificationProvider>(
        builder: (context, provider, child) {
          final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

          // Show Firestore-based status screens first
          if (provider.status == VerificationStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == VerificationStatus.idle && provider.firestoreStatus != null) {
            return _buildFirestoreStatusScreen(provider, currentUserId);
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: _buildStatusDisplay(provider),
                  ),
                ),
                const SizedBox(height: 24),
                _buildPrimaryButton(provider, currentUserId),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Shows status screen based on Firestore verification state
  Widget _buildFirestoreStatusScreen(VerificationProvider provider, String userId) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: _buildFirestoreStatusWidget(provider),
            ),
          ),
          const SizedBox(height: 24),
          if (provider.canSubmit)
            ElevatedButton(
              onPressed: () {
                provider.reset();
                provider.pickAndVerify(userId);
              },
              child: Text('Resubmit Document (${provider.attemptsRemaining} attempts left)'),
            )
          else if (provider.isRejected && !provider.canSubmit)
            ElevatedButton(
              onPressed: null,
              child: const Text('No attempts remaining'),
            ),
        ],
      ),
    );
  }

  Widget _buildFirestoreStatusWidget(VerificationProvider provider) {
    if (provider.isVerified) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 80, color: Colors.green),
          SizedBox(height: 16),
          Text(
            'Your account is verified!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'You now have full access to all features.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      );
    }

    if (provider.isPending) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.hourglass_top, size: 80, color: Colors.orange),
          const SizedBox(height: 16),
          const Text(
            'Waiting for Admin Review',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Your document has been submitted (attempt ${provider.attemptCount} of ${provider.attemptsRemaining + provider.attemptCount}).\nPlease wait for the admin to review it.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      );
    }

    if (provider.isRejected) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cancel_outlined, size: 80, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Document Rejected by Admin',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (provider.canSubmit)
            Text(
              'You have ${provider.attemptsRemaining} attempt(s) remaining.\nPlease upload a valid certificate.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            )
          else
            const Text(
              'You have used all your attempts.\nPlease contact support for assistance.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildStatusDisplay(VerificationProvider provider) {
    switch (provider.status) {
      case VerificationStatus.idle:
      case VerificationStatus.picking:
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey, style: BorderStyle.solid),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(32),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.upload_file, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Tap to upload your certificate or qualification',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      case VerificationStatus.uploading:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Uploading document to secure storage...'),
          ],
        );
      case VerificationStatus.extracting:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Reading document...'),
          ],
        );
      case VerificationStatus.submitting:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Submitting for review...'),
          ],
        );
      case VerificationStatus.success:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              'Submitted successfully!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your document is now pending admin review.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              height: 200,
              width: double.infinity,
              child: SingleChildScrollView(
                child: Text(
                  provider.extractedText ?? '',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        );
      case VerificationStatus.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ],
        );
      case VerificationStatus.loading:
        return const CircularProgressIndicator();
    }
  }

  Widget _buildPrimaryButton(VerificationProvider provider, String currentUserId) {
    if (provider.status == VerificationStatus.success) {
      return const SizedBox.shrink(); // No button after success — they need to wait for admin
    }

    if (provider.status == VerificationStatus.error) {
      return ElevatedButton(
        onPressed: () => provider.reset(),
        child: const Text('Try Again'),
      );
    }

    final isDisabled = provider.status == VerificationStatus.uploading ||
                       provider.status == VerificationStatus.extracting || 
                       provider.status == VerificationStatus.submitting;

    return ElevatedButton(
      onPressed: isDisabled || currentUserId.isEmpty
          ? null
          : () => provider.pickAndVerify(currentUserId),
      child: const Text('Choose Document'),
    );
  }
}
