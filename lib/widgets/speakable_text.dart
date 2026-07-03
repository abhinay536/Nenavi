import 'package:flutter/material.dart';
import 'package:nenavi/main.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();

  static final FlutterTts _tts = FlutterTts();
  static String? _configuredLocale;
  static bool _warmedUp = false;

  // Global callback for whichever PlayAudioButton most recently started
  // speaking. Kept for simple "playing" UI state.
  static void Function()? onComplete;

  // Optional manual hooks a screen can set when it needs custom highlighting
  // that isn't a single contiguous Text block (e.g. highlighting one card
  // out of several separate word cards). These run in addition to the
  // automatic TtsHighlightText registry lookup below.
  static void Function(String word, int start, int end)? onWordBoundary;
  static void Function()? onManualComplete;

  static bool supportsLanguage(String language) {
    return language == 'en' || language == 'kn' || language == 'tcy';
  }

  static String _localeFor(String language) {
    if (language == 'kn' || language == 'tcy') return 'kn-IN';
    return 'en-US';
  }

  /// Call this early (e.g. in main()) to pre-warm the TTS engine so the
  /// first actual utterance starts without a noticeable delay.
  static Future<void> warmUp() async {
    if (_warmedUp) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(0.0); // silent warm-up
      await _tts.speak(' ');
      await Future.delayed(const Duration(milliseconds: 300));
      await _tts.stop();
      await _tts.setVolume(1.0);
      _warmedUp = true;
    } catch (e) {
      debugPrint('TTS warm-up error: $e');
    }
  }

  static Future<void> speak(String text, String language) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || !supportsLanguage(language)) return;

    try {
      final locale = _localeFor(language);
      if (_configuredLocale != locale) {
        await _tts.setLanguage(locale);
        await _tts.setSpeechRate(0.45);
        await _tts.setVolume(1.0);
        await _tts.setPitch(1.0);
        _configuredLocale = locale;
      }

      // Whichever on-screen TtsHighlightText has the exact same text as
      // what's about to be spoken gets word-boundary updates. Looking this
      // up by text content (rather than requiring every call site to wire
      // up a GlobalKey by hand) means a screen only has to use
      // TtsHighlightText in place of Text() to get highlighting "for free".
      final highlightState = TtsHighlightText.registryLookup(trimmed);

      _tts.setProgressHandler((String text, int startOffset, int endOffset, String word) {
        highlightState?.onWordBoundary(word, startOffset, endOffset);
        onWordBoundary?.call(word, startOffset, endOffset);
      });

      _tts.setCompletionHandler(() {
        highlightState?.onSpeechComplete();
        onManualComplete?.call();
        onManualComplete = null;
        onWordBoundary = null;
        onComplete?.call();
        onComplete = null;
      });

      await _tts.stop();
      await _tts.speak(trimmed);
    } catch (e) {
      debugPrint('TTS error: $e');
    }
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
      onComplete = null;
      onWordBoundary = null;
      onManualComplete = null;
    } catch (e) {
      debugPrint('TTS stop error: $e');
    }
  }
}

/// A widget that displays text and highlights the currently spoken word in
/// orange. Use this in place of plain Text() anywhere a PlayAudioButton (or
/// any TtsService.speak call) reads that exact same string aloud — no extra
/// wiring required; matching is done by text content.
class TtsHighlightText extends StatefulWidget {
  final String text;
  final String language;
  final TextStyle? style;
  final TextAlign? textAlign;

  const TtsHighlightText({
    super.key,
    required this.text,
    required this.language,
    this.style,
    this.textAlign,
  });

  // Registry of currently-mounted highlight widgets, keyed by their exact
  // (trimmed) text content, so TtsService.speak() can find the right one.
  static final Map<String, TtsHighlightTextState> _registry = {};

  /// Looks up the [TtsHighlightTextState] whose registered text exactly
  /// matches [spoken], or — if nothing matches exactly — whose registered
  /// text is the longest prefix of [spoken]. The prefix fallback lets a
  /// single TTS utterance that reads "instruction. option1, option2, ..."
  /// (built by concatenating an instruction with a list of options) still
  /// highlight the instruction's own TtsHighlightText, since the offsets
  /// for that leading portion line up exactly.
  static TtsHighlightTextState? registryLookup(String spoken) {
    final exact = _registry[spoken];
    if (exact != null) return exact;

    TtsHighlightTextState? best;
    int bestLen = -1;
    for (final entry in _registry.entries) {
      final key = entry.key;
      if (key.isNotEmpty && spoken.startsWith(key) && key.length > bestLen) {
        best = entry.value;
        bestLen = key.length;
      }
    }
    return best;
  }

  @override
  State<TtsHighlightText> createState() => TtsHighlightTextState();
}

class TtsHighlightTextState extends State<TtsHighlightText> {
  int _highlightStart = -1;
  int _highlightEnd = -1;

  String get _key => widget.text.trim();

  @override
  void initState() {
    super.initState();
    TtsHighlightText._registry[_key] = this;
  }

  @override
  void didUpdateWidget(covariant TtsHighlightText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldKey = oldWidget.text.trim();
    if (oldKey != _key) {
      if (identical(TtsHighlightText._registry[oldKey], this)) {
        TtsHighlightText._registry.remove(oldKey);
      }
      TtsHighlightText._registry[_key] = this;
    }
  }

  @override
  void dispose() {
    if (identical(TtsHighlightText._registry[_key], this)) {
      TtsHighlightText._registry.remove(_key);
    }
    super.dispose();
  }

  void onWordBoundary(String word, int start, int end) {
    if (mounted) {
      setState(() {
        _highlightStart = start;
        _highlightEnd = end;
      });
    }
  }

  void onSpeechComplete() {
    if (mounted) {
      setState(() {
        _highlightStart = -1;
        _highlightEnd = -1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final baseStyle = widget.style ?? const TextStyle(fontSize: 18);

    if (_highlightStart < 0 || _highlightEnd <= _highlightStart ||
        _highlightStart >= text.length) {
      return Text(text, style: baseStyle, textAlign: widget.textAlign);
    }

    final end = _highlightEnd.clamp(0, text.length);
    final start = _highlightStart.clamp(0, end);

    return Text.rich(
      TextSpan(children: [
        if (start > 0)
          TextSpan(text: text.substring(0, start), style: baseStyle),
        TextSpan(
          text: text.substring(start, end),
          style: baseStyle.copyWith(
            backgroundColor: NenaviTheme.ttsHighlightBorder, // orange highlight
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (end < text.length)
          TextSpan(text: text.substring(end), style: baseStyle),
      ]),
      textAlign: widget.textAlign,
    );
  }
}

class PlayAudioButton extends StatefulWidget {
  final String textToRead;
  final String language;
  final String label;

  const PlayAudioButton({
    super.key,
    required this.textToRead,
    required this.language,
    required this.label,
  });

  @override
  State<PlayAudioButton> createState() => _PlayAudioButtonState();
}

class _PlayAudioButtonState extends State<PlayAudioButton> {
  bool _playing = false;

  Future<void> _speak() async {
    if (_playing) {
      await TtsService.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }

    setState(() => _playing = true);

    TtsService.onComplete = () {
      if (mounted) setState(() => _playing = false);
    };

    await TtsService.speak(widget.textToRead, widget.language);
  }

  @override
  Widget build(BuildContext context) {
    if (!TtsService.supportsLanguage(widget.language)) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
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
      icon: Icon(
        _playing ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: 20,
      ),
      label: Text(
        _playing ? 'Stop' : widget.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onPressed: _speak,
    );
  }
}

/// Tracks the character range of one option within a combined spoken string.
class _OptionRange {
  final String text;
  final int start;
  final int end;
  const _OptionRange(this.text, this.start, this.end);
}

/// A single button that reads an instruction followed by a list of answer
/// options as one utterance, and reports — via [onActiveOption] — which
/// option is currently being spoken so the caller can highlight the
/// matching on-screen button.
class ReadAloudButton extends StatefulWidget {
  final String instruction;
  final List<String> options;
  final String language;
  final ValueChanged<String?>? onActiveOption;
  final String label;

  const ReadAloudButton({
    super.key,
    required this.instruction,
    required this.options,
    required this.language,
    this.onActiveOption,
    this.label = 'Read Aloud',
  });

  @override
  State<ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends State<ReadAloudButton> {
  bool _playing = false;

  List<_OptionRange> _computeOptionRanges(String instruction) {
    final ranges = <_OptionRange>[];
    var cursor = instruction.isEmpty ? 0 : instruction.length + 2; // ". "
    for (final opt in widget.options) {
      final start = cursor;
      final end = start + opt.length;
      ranges.add(_OptionRange(opt, start, end));
      cursor = end + 2; // ", "
    }
    return ranges;
  }

  Future<void> _toggle() async {
    if (_playing) {
      await TtsService.stop();
      if (mounted) setState(() => _playing = false);
      widget.onActiveOption?.call(null);
      return;
    }

    final instruction = widget.instruction.trim();
    final ranges = _computeOptionRanges(instruction);

    setState(() => _playing = true);

    TtsService.onWordBoundary = (word, start, end) {
      String? active;
      for (final r in ranges) {
        if (start >= r.start && start < r.end) {
          active = r.text;
          break;
        }
      }
      widget.onActiveOption?.call(active);
    };
    TtsService.onManualComplete = () {
      if (mounted) setState(() => _playing = false);
      widget.onActiveOption?.call(null);
    };

    final combined = widget.options.isEmpty
        ? instruction
        : (instruction.isEmpty
            ? widget.options.join(', ')
            : '$instruction. ${widget.options.join(', ')}');

    await TtsService.speak(combined, widget.language);
  }

  @override
  void dispose() {
    if (_playing) {
      TtsService.onWordBoundary = null;
      TtsService.onManualComplete = null;
      widget.onActiveOption?.call(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!TtsService.supportsLanguage(widget.language)) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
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
      icon: Icon(
        _playing ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: 20,
      ),
      label: Text(
        _playing ? 'Stop' : widget.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onPressed: _toggle,
    );
  }
}

/// Companion to [ReadAloudButton] that reads ONLY the answer options (no
/// instruction), for screens using the separate "Read Question" /
/// "Read Options" button pair instead of one combined button. Reports the
/// currently-spoken option via [onActiveOption] so the caller can highlight
/// the matching on-screen button, same as [ReadAloudButton] does.
class ReadOptionsButton extends StatefulWidget {
  final List<String> options;
  final String language;
  final ValueChanged<String?>? onActiveOption;
  final String label;

  const ReadOptionsButton({
    super.key,
    required this.options,
    required this.language,
    this.onActiveOption,
    this.label = 'Read Options',
  });

  @override
  State<ReadOptionsButton> createState() => _ReadOptionsButtonState();
}

class _ReadOptionsButtonState extends State<ReadOptionsButton> {
  bool _playing = false;

  List<_OptionRange> _computeOptionRanges() {
    final ranges = <_OptionRange>[];
    var cursor = 0;
    for (final opt in widget.options) {
      final start = cursor;
      final end = start + opt.length;
      ranges.add(_OptionRange(opt, start, end));
      cursor = end + 2; // ", "
    }
    return ranges;
  }

  Future<void> _toggle() async {
    if (_playing) {
      await TtsService.stop();
      if (mounted) setState(() => _playing = false);
      widget.onActiveOption?.call(null);
      return;
    }

    final ranges = _computeOptionRanges();

    setState(() => _playing = true);

    TtsService.onWordBoundary = (word, start, end) {
      String? active;
      for (final r in ranges) {
        if (start >= r.start && start < r.end) {
          active = r.text;
          break;
        }
      }
      widget.onActiveOption?.call(active);
    };
    TtsService.onManualComplete = () {
      if (mounted) setState(() => _playing = false);
      widget.onActiveOption?.call(null);
    };

    await TtsService.speak(widget.options.join(', '), widget.language);
  }

  @override
  void dispose() {
    if (_playing) {
      TtsService.onWordBoundary = null;
      TtsService.onManualComplete = null;
      widget.onActiveOption?.call(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!TtsService.supportsLanguage(widget.language)) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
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
      icon: Icon(
        _playing ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: 20,
      ),
      label: Text(
        _playing ? 'Stop' : widget.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      onPressed: _toggle,
    );
  }
}
