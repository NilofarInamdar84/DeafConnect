class SignPredictionStabilizer {
  static const int windowSize = 5;
  static const int requiredMatches = 4;
  static const int candidateMatches = 2;
  static const Duration minimumConfirmationDuration = Duration(
    milliseconds: 400,
  );
  static const Duration minimumCandidateDuration = Duration(milliseconds: 250);
  static const Duration maximumObservationGap = Duration(milliseconds: 500);

  final List<_PredictionObservation> _recentPredictions = [];

  String? get candidateLabel {
    final label = _leadingLabel(candidateMatches);
    if (label == null) {
      return null;
    }

    final matchingPredictions = _recentPredictions
        .where((prediction) => prediction.label == label)
        .toList(growable: false);
    if (matchingPredictions.length < candidateMatches ||
        matchingPredictions.last.timestamp.difference(
              matchingPredictions.first.timestamp,
            ) <
            minimumCandidateDuration) {
      return null;
    }

    return label;
  }

  bool observe(String label, {required DateTime timestamp}) {
    if (_recentPredictions.isNotEmpty &&
        timestamp.difference(_recentPredictions.last.timestamp) >
            maximumObservationGap) {
      _recentPredictions.clear();
    }

    _recentPredictions.add(
      _PredictionObservation(label: label, timestamp: timestamp),
    );
    if (_recentPredictions.length > windowSize) {
      _recentPredictions.removeAt(0);
    }

    final leadingLabel = _leadingLabel(requiredMatches);
    if (leadingLabel == null || leadingLabel != label) {
      return false;
    }

    final matchingPredictions = _recentPredictions
        .where((prediction) => prediction.label == leadingLabel)
        .toList(growable: false);
    return matchingPredictions.length >= requiredMatches &&
        matchingPredictions.last.timestamp.difference(
              matchingPredictions.first.timestamp,
            ) >=
            minimumConfirmationDuration;
  }

  String? _leadingLabel(int minimumCount) {
    if (_recentPredictions.isEmpty) {
      return null;
    }

    final counts = <String, int>{};
    for (final prediction in _recentPredictions) {
      counts.update(prediction.label, (count) => count + 1, ifAbsent: () => 1);
    }

    String? leadingLabel;
    var leadingCount = 0;
    var tied = false;
    for (final entry in counts.entries) {
      if (entry.value > leadingCount) {
        leadingLabel = entry.key;
        leadingCount = entry.value;
        tied = false;
      } else if (entry.value == leadingCount) {
        tied = true;
      }
    }

    return leadingCount >= minimumCount && !tied ? leadingLabel : null;
  }

  void reset() {
    _recentPredictions.clear();
  }
}

class _PredictionObservation {
  const _PredictionObservation({required this.label, required this.timestamp});

  final String label;
  final DateTime timestamp;
}
