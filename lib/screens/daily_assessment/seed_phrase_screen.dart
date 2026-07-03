import 'package:flutter/material.dart';
import 'package:nenavi/main.dart';
import 'package:nenavi/data/question_bank.dart';
import 'package:nenavi/widgets/speakable_text.dart';
import 'package:nenavi/widgets/assessment_timer.dart';

/// Step 1 of the assessment — a single combined screen that:
///  1. Lets the patient set a comfortable text size using the slider,
///     previewing the change live on the real seed phrase below it, and
///  2. Lets them read/listen to the seed phrase "I AM A GOOD PERSON".
///
/// Tapping "Next" saves the chosen size as the app-wide text scale (via
/// [globalFontScale] in main.dart) so every remaining screen in the test —
/// not just this one — uses the size the patient picked, then advances.
class SeedPhraseScreen extends StatefulWidget {
  final String language;
  final DateTime endTime;
  final VoidCallback onComplete;

  const SeedPhraseScreen({
    super.key,
    required this.language,
    required this.endTime,
    required this.onComplete,
  });

  @override
  State<SeedPhraseScreen> createState() => _SeedPhraseScreenState();
}

class _SeedPhraseScreenState extends State<SeedPhraseScreen> {
  // Baseline size the slider/font-scale is calculated against. Matches the
  // default size the seed phrase used to render at before calibration.
  static const double _baseFontSize = 28.0;

  double _adjustedFontSize = 28.0; // Default font size for seed phrase

  bool _playing = false;
  int _highlightStart = -1;
  int _highlightEnd = -1;

  // ── Localisation ──────────────────────────────────────────────────────────
  static const _strings = {
    'en': {
      'fontSizeTitle': 'Adjust Text Size',
      'fontSizeHelp': 'Use the slider below to set the text size that\'s comfortable for you. This size will be used for the rest of the test.',
      'fontSizeInstruction': 'I am a good person',
      'fontSizeContinue': 'Next',
    },
    'kn': {
      'fontSizeTitle': 'ಪಠ್ಯ ಗಾತ್ರ ಸರಿಹೊಂದಿಸಿ',
      'fontSizeHelp': 'ನಿಮಗೆ  ಅನುಕೂಲವಾದ  ಪಠ್ಯ ಗಾತ್ರವನ್ನು ಆರಿಸಲು ಕೆಳಗಿನ ಸ್ಲೈಡರ್ ಅನ್ನು ಬಳಸಿ. ಈ ಗಾತ್ರವನ್ನು ಪರೀಕ್ಷೆಯ ಉಳಿದ ಭಾಗಕ್ಕೂ ಬಳಸಲಾಗುತ್ತದೆ.',
      'fontSizeInstruction': 'ನಾನು ಒಬ್ಬ ಒಳ್ಳೆಯ ವ್ಯಕ್ತಿ.',
      'fontSizeContinue': 'ಮುಂದೆ',
    },
    'tcy': {
      'fontSizeTitle': 'ಪಠ್ಯದ ಗಾತ್ರೊನು ಸರಿ ಮಲ್ಪುಲೆ',
      'fontSizeHelp': 'ನಿಕ್ಲೆಗ್ ಆರಾಮ ಆಪಿನ ಪಠ್ಯದ ಗಾತ್ರೊನು ನಿಗದಿ ಮಲ್ಪರೆ ತಿರ್ತ ಉಪ್ಪುನ  ಸ್ಲೈಡರ್ನ್ ಬಳಕೆ ಮಲ್ಪುಲೆ.',
      'fontSizeInstruction': 'ಯಾನ್ ಒರಿ ಎಡ್ಡೆ ವ್ಯಕ್ತಿ',
      'fontSizeContinue': 'ಮುಂದೆ',
    },
  };

  String _t(String key) {
    final lang = widget.language;
    return (_strings[lang] ?? _strings['en']!)[key]!;
  }

  /// Builds a Text widget for [text], highlighting the portion of it that
  /// falls within [_highlightStart, _highlightEnd) of the combined spoken
  /// string "$instruction. $phrase", where [offsetInCombined] is the index
  /// at which [text] begins within that combined string.
  Widget _buildHighlightable(
    String text,
    int offsetInCombined,
    TextStyle baseStyle,
  ) {
    final localStart = _highlightStart - offsetInCombined;
    final localEnd = _highlightEnd - offsetInCombined;
    if (_highlightStart < 0 || localEnd <= localStart || localStart >= text.length || localEnd <= 0) {
      return Text(text, style: baseStyle, textAlign: TextAlign.center);
    }
    final end = localEnd.clamp(0, text.length);
    final start = localStart.clamp(0, end);
    return Text.rich(
      TextSpan(children: [
        if (start > 0) TextSpan(text: text.substring(0, start), style: baseStyle),
        TextSpan(
          text: text.substring(start, end),
          style: baseStyle.copyWith(
            backgroundColor: NenaviTheme.ttsHighlightBorder,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (end < text.length) TextSpan(text: text.substring(end), style: baseStyle),
      ]),
      textAlign: TextAlign.center,
    );
  }

Future<void> _toggleReadAloud(String help, String instruction, String phrase) async {
    if (_playing) {
      await TtsService.stop();
      if (mounted) setState(() { _playing = false; _highlightStart = -1; _highlightEnd = -1; });
      return;
    }
    setState(() => _playing = true);
    TtsService.onWordBoundary = (word, start, end) {
      if (mounted) setState(() { _highlightStart = start; _highlightEnd = end; });
    };
    TtsService.onManualComplete = () {
      if (mounted) setState(() { _playing = false; _highlightStart = -1; _highlightEnd = -1; });
    };
    await TtsService.speak('$help. $instruction. $phrase', widget.language);
  }

  void _handleNext() {
    // Persist the chosen size as the app-wide text scale so every
    // remaining screen in the test uses it too, then advance.
    globalFontScale.value = (_adjustedFontSize / _baseFontSize).clamp(0.5, 2.0);
    widget.onComplete();
  }

  @override
  void dispose() {
    TtsService.onWordBoundary = null;
    TtsService.onManualComplete = null;
    TtsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data =
        QuestionBank.seedPhrase[widget.language] ?? QuestionBank.seedPhrase['en']!;
    final instruction = data['instruction'] as String;
    final phrase = data['phrase'] as String;

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('fontSizeTitle')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: AssessmentTimer(
              endTime: widget.endTime,
              onExpire: () {
                if (context.mounted) widget.onComplete();
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              _buildHighlightable(
                _t('fontSizeHelp'),
                0,
                const TextStyle(fontSize: 18, color: Color.fromARGB(255, 29, 2, 2)),
              ),
              const SizedBox(height: 20),
              _buildHighlightable(
                instruction,
                _t('fontSizeHelp').length + 2,
                const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _playing ? Colors.blue.shade100 : Colors.blue.shade50,
                    foregroundColor: Colors.blue.shade800,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  icon: Icon(_playing ? Icons.stop_rounded : Icons.volume_up_rounded, size: 20),
                  label: Text(
                    _playing ? 'Stop' : 'Read Aloud',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  onPressed: TtsService.supportsLanguage(widget.language)
                      ? () => _toggleReadAloud(_t('fontSizeHelp'), instruction, phrase)
                      : null,
                ),
              ),
              const SizedBox(height: 32),

              // ── The real seed phrase, sized live by the slider below ──────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: _buildHighlightable(
                  phrase,
                  _t('fontSizeHelp').length + 2 + instruction.length + 2,
                  TextStyle(
                    fontSize: _adjustedFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ── Slider — sets the text size for the rest of the test ──────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: [
                    Text(
                      'Font Size: ${_adjustedFontSize.toStringAsFixed(1)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: _adjustedFontSize,
                      min: 12.0,
                      max: 36.0,
                      divisions: 24,
                      label: _adjustedFontSize.toStringAsFixed(1),
                      onChanged: (newValue) {
                        setState(() {
                          _adjustedFontSize = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Next button ────────────────────────────────────────────────
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleNext,
                  style: ElevatedButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  child: Text(_t('fontSizeContinue')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
