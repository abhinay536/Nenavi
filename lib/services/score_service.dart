import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Reads patient scores from Firestore without composite-index queries.
class ScoreService {
  static Future<List<Map<String, dynamic>>> fetchScoresForPatient(
    String patientUid, {
    bool allowRetry = true,
  }) async {
    if (patientUid.isEmpty) return [];

    final query = FirebaseFirestore.instance
        .collection('scores')
        .where('patientUid', isEqualTo: patientUid);

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      // Force a genuine round-trip to the server. Right after a fresh
      // sign-in (especially immediately following a sign-out), the SDK's
      // local cache can momentarily answer a plain get() with a stale,
      // empty snapshot before the live connection is fully warmed up —
      // which is exactly what makes an existing score appear to vanish
      // until the next write. Source.server skips that stale-cache risk.
      snapshot = await query
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
    } catch (e) {
      debugPrint('ScoreService server fetch error for $patientUid: $e');
      try {
        // Genuinely offline (or server fetch failed for another reason) —
        // fall back to the default cache-aware get rather than failing
        // outright.
        snapshot = await query.get().timeout(const Duration(seconds: 20));
      } catch (e2) {
        if (allowRetry) {
          // One short, automatic retry covers the common transient case
          // (brief network hiccup right after login) without making the
          // caller deal with it.
          await Future.delayed(const Duration(seconds: 2));
          return fetchScoresForPatient(patientUid, allowRetry: false);
        }
        debugPrint('ScoreService fetch error for $patientUid: $e2');
        rethrow;
      }
    }

    final scores = snapshot.docs.map(_mapScoreDoc).toList();
    scores.sort((a, b) {
      final dateCompare = (b['date'] as String).compareTo(
        a['date'] as String,
      );
      if (dateCompare != 0) return dateCompare;
      final aTs = a['timestamp'];
      final bTs = b['timestamp'];
      if (aTs is Timestamp && bTs is Timestamp) {
        return bTs.compareTo(aTs);
      }
      return 0;
    });
    return scores;
  }

  static Future<Map<String, dynamic>?> fetchLatestScoreForPatient(
    String patientUid,
  ) async {
    final scores = await fetchScoresForPatient(patientUid);
    return scores.isEmpty ? null : scores.first;
  }

  static Map<String, dynamic> _mapScoreDoc(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return {
      'date': data['date'] ?? '',
      'time': data['time'] ?? '',
      'compositeScore':
          (data['compositeScore'] ?? data['composite_score'] ?? 0) as int,
      'difficulty': data['difficulty'] ?? 'Basic',
      'timestamp': data['timestamp'],
      'durationSeconds':
          (data['durationSeconds'] ?? data['duration_seconds']) as int?,
    };
  }
}
