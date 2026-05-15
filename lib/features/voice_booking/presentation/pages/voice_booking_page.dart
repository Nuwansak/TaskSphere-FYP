import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/voice_command_parser.dart';
import '../../../../main.dart';
import '../bloc/voice_booking_provider.dart';

class VoiceBookingPage extends StatefulWidget {
  const VoiceBookingPage({super.key});

  @override
  State<VoiceBookingPage> createState() => _VoiceBookingPageState();
}

class _VoiceBookingPageState extends State<VoiceBookingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late TextEditingController _textController;
  late FocusNode _textFocusNode;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _textController = TextEditingController();
    _textFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _textController.dispose();
    _textFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Voice Booking'),
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
      ),
      body: Consumer<VoiceBookingProvider>(
        builder: (context, provider, child) {
          if (provider.isListening) {
            _pulseController.repeat(reverse: true);
          } else {
            _pulseController.stop();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),

                // Animated Microphone Area
                _buildMicArea(provider),

                const SizedBox(height: 32),

                // Transcript Box
                _buildTranscriptBox(provider),

                const SizedBox(height: 16),

                // Spoken Response
                if (provider.spokenResponse != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      provider.spokenResponse!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Confirmation Summary Card
                if (provider.status == VoiceBookingStatus.confirmationPending &&
                    provider.parsedCommand != null)
                  _buildSummaryCard(provider.parsedCommand!),

                const SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(context, provider),

                const SizedBox(height: 32),

                // ── Text Fallback (for emulator / accessibility) ──────────
                if (provider.status == VoiceBookingStatus.idle ||
                    provider.status == VoiceBookingStatus.error ||
                    provider.status == VoiceBookingStatus.permissionDenied) ...[
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Or type your request below',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _textController,
                    focusNode: _textFocusNode,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    onTap: () {
                      _textFocusNode.requestFocus();
                    },
                    onSubmitted: (text) {
                      if (text.trim().isNotEmpty) {
                        context.read<VoiceBookingProvider>().processTextCommand(text.trim());
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g. "I need a technician tomorrow morning"',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppTheme.primaryBlue),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppTheme.primaryBlue, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.search),
                      label: const Text('Find Workers from Text'),
                      onPressed: () {
                        final text = _textController.text.trim();
                        if (text.isNotEmpty) {
                          provider.processTextCommand(text);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryBlue,
                        side: const BorderSide(color: AppTheme.primaryBlue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Tip text
                const Text(
                  'Try: "I need a technician tomorrow morning"',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMicArea(VoiceBookingProvider provider) {
    Color micColor = Colors.grey;
    Widget centerWidget = const Icon(Icons.mic, size: 80, color: Colors.white);

    switch (provider.status) {
      case VoiceBookingStatus.listening:
        micColor = Colors.red;
        break;
      case VoiceBookingStatus.processing:
        micColor = AppTheme.primaryBlue;
        centerWidget = const CircularProgressIndicator(color: Colors.white);
        break;
      case VoiceBookingStatus.confirmationPending:
        micColor = Colors.green;
        centerWidget = const Icon(Icons.mic_none, size: 80, color: Colors.white);
        break;
      case VoiceBookingStatus.success:
        micColor = Colors.green;
        centerWidget = const Icon(Icons.check_circle, size: 80, color: Colors.white);
        break;
      case VoiceBookingStatus.error:
      case VoiceBookingStatus.permissionDenied:
        micColor = Colors.red;
        centerWidget = const Icon(Icons.error_outline, size: 80, color: Colors.white);
        break;
      default:
        micColor = Colors.grey;
    }

    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: micColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: micColor.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(child: centerWidget),
      ),
    );
  }

  Widget _buildTranscriptBox(VoiceBookingProvider provider) {
    String text = 'Tap the microphone to start';
    if (provider.status == VoiceBookingStatus.listening && provider.transcript.isEmpty) {
      text = 'Listening...';
    } else if (provider.transcript.isNotEmpty) {
      text = provider.transcript;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18,
          color: provider.transcript.isEmpty ? Colors.grey : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ParsedCommand command) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSummaryRow('Service', command.serviceCategory ?? 'Not detected'),
            _buildSummaryRow('Day', command.dayReference ?? 'Not specified'),
            _buildSummaryRow('Time', command.timeOfDay ?? 'Not specified'),
            const SizedBox(height: 12),
            const Text('Confidence', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: command.confidence,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                command.confidence >= 0.8 ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toUpperCase(), style: const TextStyle(color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, VoiceBookingProvider provider) {
    switch (provider.status) {
      case VoiceBookingStatus.idle:
      case VoiceBookingStatus.error:
      case VoiceBookingStatus.permissionDenied:
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => provider.startListening(),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: Text(provider.status == VoiceBookingStatus.idle ? 'Start Voice Booking' : 'Try Again'),
          ),
        );
      case VoiceBookingStatus.listening:
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => provider.cancelAndReset(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        );
      case VoiceBookingStatus.confirmationPending:
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: () => provider.retryListening(),
                  child: const Text('Try Again'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => provider.confirmBooking(),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Confirm'),
                ),
              ),
            ),
          ],
        );
      case VoiceBookingStatus.success:
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              // Switch bottom nav to "Find Workers" tab (index 0)
              // The MatchingProvider already has the AI results loaded
              final navState = context
                  .findAncestorStateOfType<CustomerNavigationPageState>();
              navState?.switchToTab(0);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
            child: const Text('View Matched Workers'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
