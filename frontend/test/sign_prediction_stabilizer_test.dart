import 'package:deafconnect_app/services/sign_prediction_stabilizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026);

  DateTime at(int milliseconds) {
    return start.add(Duration(milliseconds: milliseconds));
  }

  test('does not confirm until a sign is consistent for 400 milliseconds', () {
    final stabilizer = SignPredictionStabilizer();

    expect(stabilizer.observe('HELLO', timestamp: at(0)), isFalse);
    expect(stabilizer.observe('HELLO', timestamp: at(100)), isFalse);
    expect(stabilizer.observe('HELLO', timestamp: at(200)), isFalse);
    expect(stabilizer.observe('HELLO', timestamp: at(300)), isFalse);
    expect(stabilizer.observe('HELLO', timestamp: at(400)), isTrue);
  });

  test(
    'ignores an occasional noisy frame without flickering the candidate',
    () {
      final stabilizer = SignPredictionStabilizer();

      expect(stabilizer.observe('HELLO', timestamp: at(0)), isFalse);
      expect(stabilizer.observe('HELLO', timestamp: at(100)), isFalse);
      expect(stabilizer.candidateLabel, isNull);
      expect(stabilizer.observe('YES', timestamp: at(200)), isFalse);
      expect(stabilizer.candidateLabel, isNull);
      expect(stabilizer.observe('HELLO', timestamp: at(300)), isFalse);
      expect(stabilizer.candidateLabel, 'HELLO');
      expect(stabilizer.observe('HELLO', timestamp: at(400)), isTrue);
    },
  );

  test('alternating predictions are neither shown nor confirmed', () {
    final stabilizer = SignPredictionStabilizer();

    expect(stabilizer.observe('HELLO', timestamp: at(0)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(100)), isFalse);
    expect(stabilizer.observe('HELLO', timestamp: at(200)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(300)), isFalse);
    expect(stabilizer.candidateLabel, isNull);
  });

  test('requires a replacement sign to stabilize before changing labels', () {
    final stabilizer = SignPredictionStabilizer();

    for (var index = 0; index <= 4; index++) {
      expect(
        stabilizer.observe('HELLO', timestamp: at(index * 100)),
        index == 4,
      );
    }

    expect(stabilizer.observe('YES', timestamp: at(500)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(600)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(700)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(800)), isFalse);
    expect(stabilizer.observe('YES', timestamp: at(900)), isTrue);
  });

  test('resets the observation window after a long gap', () {
    final stabilizer = SignPredictionStabilizer();

    expect(stabilizer.observe('HELP', timestamp: at(0)), isFalse);
    expect(stabilizer.observe('HELP', timestamp: at(100)), isFalse);
    expect(stabilizer.observe('HELP', timestamp: at(700)), isFalse);
    expect(stabilizer.observe('HELP', timestamp: at(800)), isFalse);
    expect(stabilizer.candidateLabel, isNull);
  });

  test('reset clears observations and pending candidates', () {
    final stabilizer = SignPredictionStabilizer();

    expect(stabilizer.observe('HELP', timestamp: at(0)), isFalse);
    expect(stabilizer.observe('HELP', timestamp: at(150)), isFalse);
    stabilizer.reset();

    expect(stabilizer.candidateLabel, isNull);
    expect(stabilizer.observe('HELP', timestamp: at(200)), isFalse);
    expect(stabilizer.observe('HELP', timestamp: at(300)), isFalse);
  });
}
