import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/database_helper.dart';
import '../services/score_service.dart';
import '../main.dart';
import '../widgets/language_selector.dart';
import 'package:nenavi/widgets/assessment_timer.dart';
import 'package:nenavi/widgets/speakable_text.dart';
import '../localization.dart';

class PatientHistoryScreen extends StatefulWidget {
  final String lang;
  final String? patientUid;
  final String? patientEmail;
  const PatientHistoryScreen({super.key, this.patientUid, this.patientEmail, required this.lang});
  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _scoresFuture;
  late Future<Map<String, dynamic>> _patientDetailsFuture;

  @override
  void initState() {
    super.initState();
    _scoresFuture = _fetchScores();
    _patientDetailsFuture = _fetchPatientDetails();
  }

  Future<Map<String, dynamic>> _fetchPatientDetails() async {
    final uid = widget.patientUid;
    if (uid == null || uid.isEmpty) {
      return {};
    }
    
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      
      if (doc.exists) {
        return {
          'name': doc.data()?['name'] ?? 'N/A',
          'age': doc.data()?['age'] ?? 'N/A',
          'phone': doc.data()?['phone'] ?? 'N/A',
          'email': doc.data()?['email'] ?? 'N/A',
          'emergencyContact': doc.data()?['emergencyContact'] ?? 'N/A',
          'emergencyPhone': doc.data()?['emergencyPhone'] ?? 'N/A',
        };
      }
    } catch (e) {
      debugPrint('Error fetching patient details: $e');
    }
    
    return {};
  }

  Future<List<Map<String, dynamic>>> _fetchScores() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final uid = widget.patientUid?.isNotEmpty == true
        ? widget.patientUid
        : currentUser?.uid;
    if (uid == null || uid.isEmpty) return [];

    final viewingOwnScores =
        widget.patientUid == null || widget.patientUid == currentUser?.uid;

    try {
      final scores = await ScoreService.fetchScoresForPatient(uid);
      if (scores.isNotEmpty) {
        // Sort oldest-first for graphing (ScoreService returns newest-first)
        final sorted = List<Map<String, dynamic>>.from(scores);
        sorted.sort((a, b) {
          final dateCompare =
              (a['date'] as String).compareTo(b['date'] as String);
          if (dateCompare != 0) return dateCompare;
          final aTs = a['timestamp'];
          final bTs = b['timestamp'];
          if (aTs is Timestamp && bTs is Timestamp) return aTs.compareTo(bTs);
          return 0;
        });
        return sorted;
      }
    } catch (e) {
      debugPrint('Firestore fetch error: $e');
      if (!viewingOwnScores) rethrow;
    }

    if (!viewingOwnScores) return [];

    // Fall back to local SQLite — already sorted oldest-first by date+timestamp
    final local = await DatabaseHelper().getAllScores(patientUid: uid);
    return local.map((r) => {
      'date': r['date'] ?? '',
      'time': r['time'] ?? '',
      'compositeScore': r['composite_score'] ?? 0,
      'difficulty': r['difficulty'] ?? 'Basic',
      'timestamp': r['timestamp'] ?? 0,
      'durationSeconds': r['duration_seconds'],
    }).toList();
  }

  // Tooltip state: index of the touched spot (-1 = none)
  int _touchedIndex = -1;

  LineChartData _buildChart(List<Map<String, dynamic>> scores) {
    // scores is oldest-first
    final spots = <FlSpot>[
      for (var i = 0; i < scores.length; i++)
        FlSpot(
          i.toDouble(),
          ((scores[i]['compositeScore'] as int?) ?? 0).toDouble(),
        ),
    ];

    // The composite score is meant to be 0-30, but the chart's Y axis is
    // now derived from the actual data rather than hardcoded to 30. If any
    // stored score is above 30 (e.g. older data from before the scoring
    // scale was finalised), a fixed maxY:30 silently clipped every point to
    // the top of the chart, which is what made the line look flat/broken.
    final dataMax = spots.isEmpty
        ? 30.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final chartMaxY = dataMax <= 30 ? 30.0 : ((dataMax / 10).ceil() * 10).toDouble();
    final yInterval = chartMaxY / 6;

    return LineChartData(
      minX: 0,
      maxX: spots.length > 1 ? (spots.length - 1).toDouble() : 1,
      minY: 0,
      maxY: chartMaxY,
      clipData: const FlClipData.all(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: yInterval,
        getDrawingHorizontalLine: (_) => FlLine(
          color: NenaviTheme.secondary.withValues(alpha: 0.18),
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: NenaviTheme.secondary.withValues(alpha: 0.3)),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          axisNameWidget: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Text(
              'Score',
              style: NenaviTheme.small(color: NenaviTheme.secondary)
                  .copyWith(fontSize: 11),
            ),
          ),
          axisNameSize: 20,
          sideTitles: SideTitles(
            showTitles: true,
            interval: yInterval,
            reservedSize: 36,
            getTitlesWidget: (v, meta) {
              if (v == meta.max || v == meta.min) return const SizedBox.shrink();
              return Text(
                v.toInt().toString(),
                style: NenaviTheme.small(color: NenaviTheme.secondary)
                    .copyWith(fontSize: 11),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
            getTitlesWidget: (v, meta) {
              final idx = v.toInt();
              if (idx < 0 || idx >= scores.length) return const SizedBox.shrink();
              // Only show every nth label if too many points
              final step = scores.length > 10 ? (scores.length / 5).ceil() : 1;
              if (idx % step != 0 && idx != scores.length - 1) {
                return const SizedBox.shrink();
              }
              final date = (scores[idx]['date'] as String?) ?? '';
              // Show MM-DD
              final label = date.length >= 10 ? date.substring(5) : date;
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  label,
                  style: NenaviTheme.small(color: NenaviTheme.secondary)
                      .copyWith(fontSize: 10),
                ),
              );
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => NenaviTheme.accent.withValues(alpha: 0.9),
          tooltipRoundedRadius: 8,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final idx = spot.x.toInt();
              final entry = idx >= 0 && idx < scores.length ? scores[idx] : null;
              final date = (entry?['date'] as String?) ?? '';
              final time = (entry?['time'] as String?) ?? '';
              final score = spot.y.toInt();
              final timeLabel = time.isNotEmpty ? '\n$time' : '';
              return LineTooltipItem(
                '$date$timeLabel\n$score / 30',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: spots.length > 2,
          color: NenaviTheme.primary,
          barWidth: 3,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, _, __, idx) => FlDotCirclePainter(
              radius: _touchedIndex == idx ? 7 : 5,
              color: NenaviTheme.primary,
              strokeWidth: 2,
              strokeColor: Colors.white,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: NenaviTheme.primary.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NenaviTheme.background,
      appBar: AppBar(
        title: Text(
          widget.patientEmail?.isNotEmpty == true
              ? widget.patientEmail!
              : 'Score History',
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: LanguageSelector(),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _scoresFuture,
        builder: (context, scorSnap) {
          if (scorSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (scorSnap.hasError) {
            return Center(child: NenaviError('Could not load scores.'));
          }

          final docs = scorSnap.data ?? [];
          
          return FutureBuilder<Map<String, dynamic>>(
            future: _patientDetailsFuture,
            builder: (context, detailsSnap) {
              final patientDetails = detailsSnap.data ?? {};
              
              if (docs.isEmpty) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      if (patientDetails.isNotEmpty)
                        _buildPatientDetailsCard(patientDetails),
                      const SizedBox(height: 32),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bar_chart, size: 72, color: NenaviTheme.secondary),
                            const SizedBox(height: 16),
                            Text(
                              'No scores recorded yet.',
                              style: NenaviTheme.subheading(color: NenaviTheme.accent),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  if (patientDetails.isNotEmpty)
                    _buildPatientDetailsCard(patientDetails),
                  // ── Chart ──────────────────────────────────────────────
                  Container(
                    color: NenaviTheme.cardBg,
                    padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 10),
                          child: Text(
                            Localization.get('Progress', widget.lang),
                            style: NenaviTheme.label(color: NenaviTheme.accent),
                          ),
                        ),
                        SizedBox(
                          height: 220,
                          child: LineChart(
                            _buildChart(docs),
                            duration: const Duration(milliseconds: 150),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFD5C9B0)),

                  // ── Score list (newest first) ───────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      itemCount: docs.length,
                      itemBuilder: (ctx, i) {
                        // Reverse index so newest appears at top
                        final d = docs[docs.length - 1 - i];
                        final score = (d['compositeScore'] as int?) ?? 0;
                        final date = d['date'] as String? ?? '';
                        final time = d['time'] as String? ?? '';
                        final diff = d['difficulty'] ?? 'Basic';
                        final durationSeconds = d['durationSeconds'] as int?;
                        final durationLabel = (durationSeconds != null)
                            ? '${(durationSeconds ~/ 60)}m ${(durationSeconds % 60)}s'
                            : null;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: scoreColor(score),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$score',
                                      style: NenaviTheme.subheading(
                                        color: scoreTextColor(score),
                                      ).copyWith(fontSize: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      time.isNotEmpty ? '$date  ·  $time' : date,
                                      style: NenaviTheme.body(
                                        color: NenaviTheme.accent,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${Localization.get('Score', widget.lang)}: $score / 30   ·   $diff',
                                      style: NenaviTheme.small(
                                        color: NenaviTheme.secondary,
                                      ),
                                    ),
                                    if (durationLabel != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        '${Localization.get('TimeTaken', widget.lang)}: $durationLabel',
                                        style: NenaviTheme.small(
                                          color: NenaviTheme.secondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPatientDetailsCard(Map<String, dynamic> details) {
    return Container(
      color: NenaviTheme.cardBg,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient Details',
            style: NenaviTheme.subheading(color: NenaviTheme.accent),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Name', details['name']),
          _buildDetailRow('Age', details['age']),
          _buildDetailRow('Contact', details['phone']),
          _buildDetailRow('Email', details['email']),
          if (details['emergencyContact'] != null && details['emergencyContact'].toString().isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Emergency Contact',
                  style: NenaviTheme.label(color: NenaviTheme.accent),
                ),
                const SizedBox(height: 8),
                _buildDetailRow('Name', details['emergencyContact']),
                _buildDetailRow('Phone', details['emergencyPhone']),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    final displayValue = value?.toString().isEmpty ?? true ? 'N/A' : value.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: NenaviTheme.small(color: NenaviTheme.secondary),
          ),
          Text(
            displayValue,
            style: NenaviTheme.body(color: NenaviTheme.accent).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
