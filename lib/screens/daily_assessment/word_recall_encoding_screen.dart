import 'package:flutter/material.dart';
import 'package:nenavi/data/question_bank.dart';
import 'package:nenavi/widgets/speakable_text.dart';
import 'package:nenavi/widgets/assessment_timer.dart';
import 'package:nenavi/main.dart';
import '../../localization.dart';

class WordRecallEncodingScreen extends StatefulWidget {
  final String language;
  final DateTime endTime;
  final Function(List<String> words) onComplete;

  const WordRecallEncodingScreen({
    super.key,
    required this.language,
    required this.endTime,
    required this.onComplete,
  });

  @override
  State<WordRecallEncodingScreen> createState() =>
      _WordRecallEncodingScreenState();
}

class _WordRecallEncodingScreenState extends State<WordRecallEncodingScreen> {
  late List<String> _wordsToRemember;
  late String _instruction;
  String? _activeWord;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final data =
        QuestionBank.wordRecall[widget.language] ??
        QuestionBank.wordRecall['en']!;
    _wordsToRemember = List<String>.from(data['wordsToRemember']);
    _instruction = data['instruction'] as String;
  }

  Future<void> _toggleReadWords() async {
    if (_playing) {
      await TtsService.stop();
      if (mounted) setState(() { _playing = false; _activeWord = null; });
      return;
    }
    setState(() => _playing = true);
    TtsService.onWordBoundary = (word, start, end) {
      final clean = word.trim().toLowerCase();
      final match = _wordsToRemember.firstWhere(
        (w) => w.toLowerCase() == clean,
        orElse: () => '',
      );
      if (mounted) setState(() => _activeWord = match.isEmpty ? null : match);
    };
    TtsService.onManualComplete = () {
      if (mounted) setState(() { _playing = false; _activeWord = null; });
    };
    await TtsService.speak(
      '$_instruction. ${_wordsToRemember.join(', ')}',
      widget.language,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Word Memory'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: AssessmentTimer(
              endTime: widget.endTime,
              onExpire: () {
                if (mounted) widget.onComplete(_wordsToRemember);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header: instruction + audio button ──────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TtsHighlightText(
                    text: _instruction,
                    language: widget.language,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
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
                        _playing ? 'Stop' : 'Read Words',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      onPressed: TtsService.supportsLanguage(widget.language) ? _toggleReadWords : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // ── Word cards — scrollable so they never overflow ──────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                itemCount: _wordsToRemember.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final word = _wordsToRemember[i];
                  final isActive = _activeWord == word;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 16),
                    decoration: BoxDecoration(
                      color: isActive
                          ? NenaviTheme.ttsHighlightBg
                          : NenaviTheme.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isActive
                              ? NenaviTheme.ttsHighlightBorder
                              : NenaviTheme.secondary.withValues(alpha: 0.4),
                          width: isActive ? 3 : 1),
                      boxShadow: [
                        BoxShadow(
                          color: NenaviTheme.secondary.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      word,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),

            // ── Button always pinned at bottom ──────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => widget.onComplete(_wordsToRemember),
                child: Text(
                  Localization.get('RememberedWords', widget.language)
                  //'I have remembered them'
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    TtsService.onWordBoundary = null;
    TtsService.onManualComplete = null;
    TtsService.stop();
    super.dispose();
  }
}
