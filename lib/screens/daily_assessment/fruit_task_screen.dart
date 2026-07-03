import 'package:flutter/material.dart';
import 'package:nenavi/main.dart';
import 'package:nenavi/data/question_bank.dart';
import 'package:nenavi/widgets/speakable_text.dart';
import 'package:nenavi/widgets/assessment_timer.dart';
import '../../localization.dart';

/// Attention task 2 of 3 — pick the fruit words from a list.
/// SATURN: 2 points if both correct fruits selected on first attempt, 0 otherwise.
/// Returns the score (int).
class FruitTaskScreen extends StatefulWidget {
  final String language;
  final DateTime endTime;
  final Function(int score) onComplete;

  const FruitTaskScreen({
    super.key,
    required this.language,
    required this.endTime,
    required this.onComplete,
  });

  @override
  State<FruitTaskScreen> createState() => _FruitTaskScreenState();
}

class _FruitTaskScreenState extends State<FruitTaskScreen> {
  final Set<String> _selected = {};
  bool _firstAttempt = true;
  String? _activeOption;

  late String _instruction;
  late List<String> _options;
  late Set<String> _correctWords;

  @override
  void initState() {
    super.initState();
    final data =
        QuestionBank.fruitTask[widget.language] ?? QuestionBank.fruitTask['en']!;
    _instruction = data['instruction'] as String;
    _options = List<String>.from(data['options'] as List);
    _correctWords = Set<String>.from(data['correct'] as List);
  }

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  bool get _isCorrect =>
      _selected.length == _correctWords.length &&
      _selected.every((w) => _correctWords.contains(w));

  void _submit() {
    final score = _isCorrect ? 2 : 0;
    widget.onComplete(score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Selection'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: AssessmentTimer(
              endTime: widget.endTime,
              onExpire: () {
                // SATURN: wrong / unanswered = 0 pts
                if (mounted) widget.onComplete(0);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TtsHighlightText(
                      text: _instruction,
                      language: widget.language,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          PlayAudioButton(
                            textToRead: _instruction,
                            language: widget.language,
                            label: 'Read Question',
                          ),
                          ReadOptionsButton(
                            options: _options,
                            language: widget.language,
                            onActiveOption: (opt) =>
                                setState(() => _activeOption = opt),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Single vertical column — one option per row.
                    for (final option in _options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _WordButton(
                          word: option,
                          isSelected: _selected.contains(option),
                          isActive: _activeOption == option,
                          onTap: () => setState(() {
                            if (_selected.contains(option)) {
                              _selected.remove(option);
                            } else {
                              _selected.add(option);
                            }
                          }),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: _selected.isEmpty ? null : _submit,
                child:  Text(Localization.get('next',  widget.language)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordButton extends StatelessWidget {
  final String word;
  final bool isSelected;
  final bool isActive;
  final VoidCallback onTap;

  const _WordButton({
    required this.word,
    required this.isSelected,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? Colors.blue.shade400
              : (isActive
                  ? NenaviTheme.ttsHighlightBg
                  : Colors.white),
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          elevation: isSelected ? 2 : 1,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected
                  ? Colors.blue.shade600
                  : (isActive
                      ? NenaviTheme.ttsHighlightBorder
                      : Colors.grey.shade300),
              width: isActive && !isSelected ? 3 : 1,
            ),
          ),
        ),
        onPressed: onTap,
        child: Text(
          word,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
