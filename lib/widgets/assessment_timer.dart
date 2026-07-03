import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../localization.dart';

class AssessmentTimer extends StatefulWidget {
  final DateTime endTime;
  final VoidCallback onExpire;

  const AssessmentTimer({
    super.key,
    required this.endTime,
    required this.onExpire,
  });

  @override
  State<AssessmentTimer> createState() => _AssessmentTimerState();
}

class _AssessmentTimerState extends State<AssessmentTimer> {
  late Timer _timer;
  Duration _remaining = Duration.zero;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    // IMPORTANT: assign _timer BEFORE the first _updateTime() call. If the
    // endTime has already passed (e.g. this screen is reached right as the
    // overall 15-minute budget runs out), _updateTime() tries to cancel
    // _timer immediately — calling that before _timer is assigned threw
    // "LateInitializationError: Field '_timer' has not been initialized"
    // and crashed the whole assessment with Flutter's red error screen.
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
    _updateTime();
  }

  void _updateTime() {
    final now = DateTime.now();
    if (now.isAfter(widget.endTime)) {
      _timer.cancel();
      if (mounted && !_expired) {
        _expired = true;
        _handleExpiry();
      }
    } else {
      setState(() {
        _remaining = widget.endTime.difference(now);
      });
    }
  }

  /// Shows a brief, non-dismissible "Time's Up!" screen so the patient
  /// understands what's happening, then auto-submits whatever answer is
  /// currently available by calling [widget.onExpire] (each assessment
  /// screen's onExpire already scores based on the in-progress answer).
  Future<void> _handleExpiry() async {
    if (!mounted) return;
    final lang = globalLanguage.value;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        Timer(const Duration(milliseconds: 1400), () {
          if (Navigator.of(dialogContext).canPop()) {
            Navigator.of(dialogContext).pop();
          }
        });
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
              decoration: BoxDecoration(
                color: NenaviTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer_off_rounded, size: 56, color: NenaviTheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    Localization.get('time_up_title', lang),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    Localization.get('time_up_message', lang),
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (mounted) widget.onExpire();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final bool isWarning = _remaining.inMinutes < 2;

    return ValueListenableBuilder<String>(
      valueListenable: globalLanguage,
      builder: (context, lang, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isWarning ? Colors.red.shade100 : Colors.white24,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timer_outlined,
                color: isWarning ? Colors.red.shade900 : Colors.white,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                '${Localization.get('time_remaining', lang)}: ${_formatDuration(_remaining)}',
                style: TextStyle(
                  color: isWarning ? Colors.red.shade900 : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
