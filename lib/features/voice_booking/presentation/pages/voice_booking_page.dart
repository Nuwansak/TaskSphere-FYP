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

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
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
      backgroundColor: const Color(0xFFF4F7FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.primaryBlue,
        title: const Text(
          'Voice Booking',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
              children: [

                const SizedBox(height: 18),

                // Header
                const Text(
                  'Book Workers Using Voice',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Speak naturally and our AI will find the best workers for you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 40),

                // Mic Area
                _buildMicArea(provider),

                const SizedBox(height: 30),

                // Transcript
                _buildTranscriptBox(provider),

                const SizedBox(height: 20),

                // AI Spoken Response
                if (provider.spokenResponse != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.smart_toy_outlined,
                          color: AppTheme.primaryBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.spokenResponse!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // Summary Card
                if (provider.status ==
                        VoiceBookingStatus.confirmationPending &&
                    provider.parsedCommand != null)
                  _buildSummaryCard(provider.parsedCommand!),

                const SizedBox(height: 24),

                // Buttons
                _buildActionButtons(context, provider),

                const SizedBox(height: 32),

                // Text Fallback
                if (provider.status == VoiceBookingStatus.idle ||
                    provider.status == VoiceBookingStatus.error ||
                    provider.status ==
                        VoiceBookingStatus.permissionDenied) ...[

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),

                    child: Column(
                      children: [

                        const Row(
                          children: [
                            Icon(
                              Icons.keyboard_alt_outlined,
                              color: AppTheme.primaryBlue,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Type Instead',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        TextField(
                          controller: _textController,
                          focusNode: _textFocusNode,
                          textInputAction: TextInputAction.search,

                          onSubmitted: (text) {
                            if (text.trim().isNotEmpty) {
                              provider.processTextCommand(text.trim());
                            }
                          },

                          decoration: InputDecoration(
                            hintText:
                                'e.g. "I need a technician tomorrow morning"',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryBlue,
                                width: 2,
                              ),
                            ),

                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.search),
                            label: const Text(
                              'Find Workers',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () {
                              final text = _textController.text.trim();

                              if (text.isNotEmpty) {
                                provider.processTextCommand(text);
                              }
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: AppTheme.primaryBlue,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Try saying: "I need a plumber tomorrow evening"',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMicArea(VoiceBookingProvider provider) {

    Color micColor = Colors.grey;

    Widget centerWidget = const Icon(
      Icons.mic,
      size: 80,
      color: Colors.white,
    );

    switch (provider.status) {

      case VoiceBookingStatus.listening:
        micColor = Colors.red;
        break;

      case VoiceBookingStatus.processing:
        micColor = AppTheme.primaryBlue;

        centerWidget = const CircularProgressIndicator(
          color: Colors.white,
        );
        break;

      case VoiceBookingStatus.confirmationPending:
        micColor = Colors.green;

        centerWidget = const Icon(
          Icons.mic_none,
          size: 80,
          color: Colors.white,
        );
        break;

      case VoiceBookingStatus.success:
        micColor = Colors.green;

        centerWidget = const Icon(
          Icons.check_circle,
          size: 80,
          color: Colors.white,
        );
        break;

      case VoiceBookingStatus.error:
      case VoiceBookingStatus.permissionDenied:
        micColor = Colors.red;

        centerWidget = const Icon(
          Icons.error_outline,
          size: 80,
          color: Colors.white,
        );
        break;

      default:
        micColor = Colors.grey;
    }

    return ScaleTransition(
      scale: _pulseAnimation,

      child: Container(
        width: 170,
        height: 170,

        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              micColor,
              micColor.withOpacity(0.75),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

          boxShadow: [
            BoxShadow(
              color: micColor.withOpacity(0.3),
              blurRadius: 24,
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

    if (provider.status == VoiceBookingStatus.listening &&
        provider.transcript.isEmpty) {

      text = 'Listening...';

    } else if (provider.transcript.isNotEmpty) {

      text = provider.transcript;
    }

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),

      child: Text(
        text,
        textAlign: TextAlign.center,

        style: TextStyle(
          fontSize: 17,
          height: 1.5,
          color: provider.transcript.isEmpty
              ? Colors.grey
              : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ParsedCommand command) {

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [

          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Colors.green,
              ),
              SizedBox(width: 8),
              Text(
                'Booking Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildSummaryRow(
            'Service',
            command.serviceCategory ?? 'Not detected',
          ),

          _buildSummaryRow(
            'Day',
            command.dayReference ?? 'Not specified',
          ),

          _buildSummaryRow(
            'Time',
            command.timeOfDay ?? 'Not specified',
          ),

          const SizedBox(height: 18),

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Confidence',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 6),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              minHeight: 10,
              value: command.confidence,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                command.confidence >= 0.8
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),

          Flexible(
            child: Text(
              value.toUpperCase(),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    VoiceBookingProvider provider,
  ) {

    switch (provider.status) {

      case VoiceBookingStatus.idle:
      case VoiceBookingStatus.error:
      case VoiceBookingStatus.permissionDenied:

        return SizedBox(
          width: double.infinity,
          height: 55,

          child: ElevatedButton.icon(
            icon: const Icon(Icons.mic),

            label: Text(
              provider.status == VoiceBookingStatus.idle
                  ? 'Start Voice Booking'
                  : 'Try Again',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),

            onPressed: () => provider.startListening(),

            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );

      case VoiceBookingStatus.listening:

        return SizedBox(
          width: double.infinity,
          height: 55,

          child: ElevatedButton.icon(
            icon: const Icon(Icons.stop),

            label: const Text(
              'Stop Listening',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),

            onPressed: () => provider.cancelAndReset(),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );

      case VoiceBookingStatus.confirmationPending:

        return Row(
          children: [

            Expanded(
              child: SizedBox(
                height: 52,

                child: OutlinedButton(
                  onPressed: () => provider.retryListening(),

                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppTheme.primaryBlue,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  child: const Text(
                    'Try Again',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: SizedBox(
                height: 52,

                child: ElevatedButton(
                  onPressed: () => provider.confirmBooking(),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  child: const Text(
                    'Confirm',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

      case VoiceBookingStatus.success:

        return SizedBox(
          width: double.infinity,
          height: 55,

          child: ElevatedButton.icon(
            icon: const Icon(Icons.people_alt_outlined),

            label: const Text(
              'View Matched Workers',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),

            onPressed: () {

              final navState = context
                  .findAncestorStateOfType<CustomerNavigationPageState>();

              navState?.switchToTab(0);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}