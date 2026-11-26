import 'package:deafconnect_app/services/prediction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('predicts a supported sign using the bundled model', () async {
    final prediction = await PredictionService.predict(
      List<double>.filled(63, 0),
    );

    expect(prediction.label, anyOf('HELLO', 'HELP', 'NO', 'THANK_YOU', 'YES'));
    expect(prediction.confidence, inInclusiveRange(0, 1));
    expect(prediction.margin, inInclusiveRange(0, 1));
  });

  test('rejects an invalid feature count', () {
    expect(
      () => PredictionService.predict(List<double>.filled(62, 0)),
      throwsA(isA<PredictionServiceException>()),
    );
  });

  test('rejects non-finite landmark values', () {
    final features = List<double>.filled(63, 0)..[0] = double.nan;

    expect(
      () => PredictionService.predict(features),
      throwsA(isA<PredictionServiceException>()),
    );
  });
}
