import 'package:flutter/material.dart';
import 'package:nenavi/widgets/assessment_timer.dart';
import 'package:nenavi/widgets/speakable_text.dart';

// ── Visualization / Visuospatial Task Screen ──────────────────────────────────
// Shows a composite drawing and 6 options (all in black/white).
// Patient selects which options are parts that make up the composite, then
// taps "Next" once — scoring happens silently and the screen advances
// straight to the next puzzle (or finishes). No intermediate "Submit" /
// feedback step, and no scrolling is ever required to reach the button.
//
// Puzzles use cropped images from assets/images/vis_*.png.

class VisualizationTaskScreen extends StatefulWidget {
  final String language;
  final DateTime endTime;
  final Function(int score) onComplete;

  const VisualizationTaskScreen({
    super.key,
    required this.language,
    required this.endTime,
    required this.onComplete,
  });

  // ── Puzzle definitions ────────────────────────────────────────────────────
  static const _puzzles = [
    _VisPuzzle(
      compositeImage: 'assets/images/vis_q1_composite.png',
      candidates: [
        'assets/images/vis_q1_circle.png',
        'assets/images/vis_q1_pentagon.png',
        'assets/images/vis_q1_arch.png',
        'assets/images/vis_q1_triangle.png',
        'assets/images/vis_q1_diamond.png',
        'assets/images/vis_q1_hexagon.png',
      ],
      correctIndices: {0, 1},
      isScored: true,
    ),
    _VisPuzzle(
      compositeImage: 'assets/images/vis_q2_composite.png',
      candidates: [
        'assets/images/vis_q2_square.png',
        'assets/images/vis_q2_corner3d.png',
        'assets/images/vis_q2_boxoutline.png',
        'assets/images/vis_q2_octagon.png',
        'assets/images/vis_q2_cbracket.png',
        'assets/images/vis_q2_parallelogram.png',
      ],
      correctIndices: {0, 2},
      isScored: true,
    ),
    _VisPuzzle(
      compositeImage: 'assets/images/vis_q3_composite.png',
      candidates: [
        'assets/images/vis_q3_lshape.png',
        'assets/images/vis_q3_twopiece.png',
        'assets/images/vis_q3_jpiece.png',
        'assets/images/vis_q3_toprightcorner.png',
        'assets/images/vis_q3_bottomleft.png',
        'assets/images/vis_q3_spiece.png',
      ],
      correctIndices: {2, 5},
      isScored: true,
    ),
    // ── Puzzle 4: Face ───────────────────────────────────────────────────────
    _VisPuzzle(
      compositeImage: 'assets/images/vis_q4_composite.png',
      candidates: [
        'assets/images/vis_q4_face_outline.png',
        'assets/images/vis_q4_eyes.png',
        'assets/images/vis_q4_nose.png',
        'assets/images/vis_q4_mouth.png',
        'assets/images/vis_q4_ear_left.png',
        'assets/images/vis_q4_ear_right.png',
      ],
      correctIndices: {2, 5},
      isScored: true,
    ),
  ];

  
  /// Total achievable points across all puzzles (SATURN: 0-4 points max for visuospatial domain).
  /// Nenavi has 4 tests (Shape, Face, Line Draw, Cube), each worth up to 2 points,
  /// but final score is capped at 4 to match SATURN's structure.
  static int get maxScore =>
      _puzzles.fold(0, (sum, p) => sum + (p.isScored ? p.correctIndices.length : 0));
  

  @override
  State<VisualizationTaskScreen> createState() =>
      _VisualizationTaskScreenState();
}

class _VisualizationTaskScreenState extends State<VisualizationTaskScreen> {
  bool _showingInstructions = true;

  static const _puzzles = VisualizationTaskScreen._puzzles;

  // ── State ─────────────────────────────────────────────────────────────────
  int _puzzleIndex = 0;
  final Set<int> _selected = {};
  int _score = 0;

  // ── Localisation ──────────────────────────────────────────────────────────
  static const _strings = {
    'en': {
      'appBarTitle': 'Visuospatial',
      'instruction':
          'YOU WILL SEE A DRAWING.\n'
          'PICK THE SMALL DRAWINGS THAT MAKE UP THE BIG DRAWING, THEN TAP NEXT.',
      'example': 'EXAMPLE: A SMILEY FACE IS MADE OF A CIRCLE AND TWO DOTS.',
      'begin': 'Begin',
      'composite': 'What shapes make this drawing?',
      'pick': 'Select the parts (choose 2):',
      'next': 'Next',
      'done': 'Finish',
    },
    'kn': {
      'appBarTitle': 'ದೃಶ್ಯೀಕರಣ',
      'instruction':
          'ನೀವು ಒಂದು ರೇಖಾಚಿತ್ರ ನೋಡುತ್ತೀರಿ.\n'
          'ದೊಡ್ಡ ಚಿತ್ರವನ್ನು ಮಾಡುವ ಸಣ್ಣ ರೇಖಾಚಿತ್ರಗಳನ್ನು ಆರಿಸಿ, ನಂತರ ಮುಂದೆ ಒತ್ತಿ.',
      'example': 'ಉದಾಹರಣೆ: ನಗುಮೊಗ = ವೃತ್ತ + ಎರಡು ಚುಕ್ಕೆ.',
      'begin': 'ಪ್ರಾರಂಭಿಸಿ',
      'composite': 'ಈ ಚಿತ್ರ ಯಾವ ಆಕಾರಗಳಿಂದ ಮಾಡಲ್ಪಟ್ಟಿದೆ?',
      'pick': 'ಭಾಗಗಳನ್ನು ಆರಿಸಿ (2 ಆಯ್ಕೆ ಮಾಡಿ):',
      'next': 'ಮುಂದೆ',
      'done': 'ಮುಗಿಸಿ',
    },
    'tcy': {
      'appBarTitle': 'ದೃಶ್ಯೀಕರಣ',
      'instruction':
          'ಈರ್ ಒಂಜಿ ಚಿತ್ರ ತೂಪರ್.\n'
          'ಮಲ್ಲ ಚಿತ್ರ ಮಲ್ಪರೆ ಉಪಯೋಗ ಮಲ್ಪಿನ ಎಲ್ಯ ಚಿತ್ರಲೆನ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ, ಬೊಕ್ಕ ಮುಂದೆ ಒತ್ತುಲೆ.',
      'example': 'ಉದಾಹರಣೆ: ನಗು ಮೊಕ = ವೃತ್ತ + ರಡ್ಡ್ ಚುಕ್ಕೆ.',
      'begin': 'ಸುರು ಮಲ್ಪುಲೆ',
      'composite': 'ಈ ಚಿತ್ರ ಯಾವ ಆಕಾರೊಲೆಡ್ದ್ ಮಲ್ಪಿನ?',
      'pick': 'ಭಾಗೊಲೆನ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ (2 ಆಯ್ಕೆ):',
      'next': 'ದುಂಬು',
      'done': 'ಮುಗಿಪಾಲೆ',
    },
  };

  String _t(String key) {
    final lang = widget.language;
    return (_strings[lang] ?? _strings['en']!)[key]!;
  }

  void _next() {
    // Score this puzzle silently.
    final puzzle = _puzzles[_puzzleIndex];
    int pts = 0;
    
    if (puzzle.isScored) {
      // SATURN: all-or-nothing per puzzle. 1 point only if BOTH correct
      // images are chosen and no wrong images selected.
      final correctSelected = _selected
          .where((idx) => puzzle.correctIndices.contains(idx))
          .length;
      final wrongSelected = _selected
          .where((idx) => !puzzle.correctIndices.contains(idx))
          .length;
      if (correctSelected == puzzle.correctIndices.length && wrongSelected == 0) {
        pts = 1;
      }
      _score += pts;
    }

    final wasLastPuzzle = _puzzleIndex + 1 >= _puzzles.length;
    if (wasLastPuzzle) {
      
      // SATURN scoring: Visuospatial domain returns 0-4 points
      // (one point per test: Shape, Face, Line Draw, Cube)
      // Cap at 4 to match SATURN structure
      final finalScore = (_score > 4) ? 4 : _score;
      widget.onComplete(finalScore);
    } else {
      setState(() {
        _puzzleIndex++;
        _selected.clear();
      });
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('appBarTitle')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: AssessmentTimer(
              endTime: widget.endTime,
              onExpire: () {
                if (mounted) Navigator.pop(context, (_score > 4) ? 4 : _score);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _showingInstructions ? _buildInstructions() : _buildPuzzle(),
      ),
    );
  }

  Widget _buildInstructions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Text(
            _t('instruction'),
            style: const TextStyle(fontSize: 22, height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Center(
            child: PlayAudioButton(
              textToRead: '${_t('instruction')} ${_t('example')}',
              language: widget.language,
              label: 'Read Instructions',
            ),
          ),
          const SizedBox(height: 24),

          // ── Smiley face example (image-style, matching uploaded reference) ─
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  _t('example'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Row: circle + "AND" + dot-eyes + "MAKE" + smiley.
                // Wrapped in a FittedBox so on narrow phones it scales down
                // to fit instead of overflowing — previously the row could
                // overflow the screen width and the last item (the smiley)
                // would get clipped off entirely, making it look "missing".
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Plain circle
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: _CirclePainter(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('+',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                    ),
                    // Two dots only
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: _DotsPainter(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('=',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                    ),
                    // Full smiley face
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: _SmileyPainter(),
                    ),
                  ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: () => setState(() => _showingInstructions = false),
              child: Text(_t('begin'), style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPuzzle() {
    if (_puzzleIndex >= _puzzles.length) return const SizedBox.shrink();
    final puzzle = _puzzles[_puzzleIndex];

    // Fixed, non-scrolling layout: every section gets a share of the
    // available vertical space via Expanded/flex, so the question, the
    // image, the 6 options, and the Next button are always all visible
    // at once — no SingleChildScrollView, ever.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_puzzleIndex + 1} / ${_puzzles.length}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          TtsHighlightText(
            text: _t('composite'),
            language: widget.language,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            _t('pick'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Center(
            child: PlayAudioButton(
              textToRead: '${_t('composite')} ${_t('pick')}',
              language: widget.language,
              label: 'Read Aloud',
            ),
          ),
          const SizedBox(height: 4),

          // ── Composite image ───────────────────────────────────────────
          Expanded(
            flex: 3,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 2),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  puzzle.compositeImage,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      '(composite image)',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          const SizedBox(height: 6),

          // ── 6 option grid ─────────────────────────────────────────────
          Expanded(
            flex: 5,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: puzzle.candidates.length,
              itemBuilder: (ctx, idx) {
                final selected = _selected.contains(idx);

                Color borderColor = Colors.grey.shade400;
                double borderWidth = 1.5;
                Color bgColor = Colors.white;

                if (selected) {
                  borderColor = NenaviAccentColors.selected;
                  borderWidth = 4;
                  bgColor = NenaviAccentColors.selected.withValues(
                    alpha: 0.12,
                  );
                }

                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selected.remove(idx);
                    } else if (_selected.length < 2) {
                      _selected.add(idx);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: borderColor,
                        width: borderWidth,
                      ),
                      color: bgColor,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: NenaviAccentColors.selected
                                    .withValues(alpha: 0.35),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Stack(
                      children: [
                        // Fill entire tile with the image
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              puzzle.candidates[idx],
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  'Option ${idx + 1}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (selected)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: NenaviAccentColors.selected,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // ── Next / Finish button ────────────────────────────────────────
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _selected.isEmpty ? null : _next,
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(fontSize: 22),
              ),
              child: Text(
                _puzzleIndex + 1 < _puzzles.length ? _t('next') : _t('done'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data ──────────────────────────────────────────────────────────────────────
class _VisPuzzle {
  final String compositeImage;
  final List<String> candidates;
  final Set<int> correctIndices;
  final bool isScored;
  
  const _VisPuzzle({
    required this.compositeImage,
    required this.candidates,
    required this.correctIndices,
    this.isScored = true,
  });
}

/// Bright, high-contrast accent used to make "selected" state unmistakable
/// for older adults, independent of the app's normal warm palette.
class NenaviAccentColors {
  static const Color selected = Color(0xFF1565C0); // strong, clear blue
}

// ── Custom painters for the smiley-face instruction example ──────────────────

class _CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width / 2 - 4, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final cx = size.width / 2;
    final cy = size.height / 2 - 4;
    
    // Eyes (dots)
    canvas.drawCircle(Offset(cx - 14, cy), 7, fill);
    canvas.drawCircle(Offset(cx + 14, cy), 7, fill);
    
    // Smile arc (mouth) - same as in _SmileyPainter
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cx, cy + 12), width: 28, height: 18),
      0,          // start at right (3 o'clock)
      3.14159,    // sweep 180° clockwise → bottom semicircle = smile
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _SmileyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final fill = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 4;

    // Outer circle
    canvas.drawCircle(Offset(cx, cy), r, stroke);
    // Eyes
    canvas.drawCircle(Offset(cx - 12, cy - 10), 5, fill);
    canvas.drawCircle(Offset(cx + 12, cy - 10), 5, fill);
    // Smile arc — from left (π) sweeping down and right to right side (2π)
    // This draws the upward-curving bottom arc = smile
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cx, cy + 2), width: 36, height: 22),
      0,          // start at right (3 o'clock)
      3.14159,    // sweep 180° clockwise → bottom semicircle = smile
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
