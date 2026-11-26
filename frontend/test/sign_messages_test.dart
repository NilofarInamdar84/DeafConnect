import 'package:deafconnect_app/services/sign_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provides an action message for every trained model label', () {
    const messages = {
      'HELLO': 'A greeting: Hello.',
      'HELP': 'A request for assistance: Help.',
      'NO': 'A negative response: No.',
      'THANK_YOU': 'An expression of gratitude: Thank you.',
      'YES': 'An affirmative response: Yes.',
    };

    for (final entry in messages.entries) {
      expect(SignMessages.forLabel(entry.key), entry.value);
    }
  });

  test('normalizes label separators before finding the action message', () {
    expect(
      SignMessages.forLabel('thank you'),
      'An expression of gratitude: Thank you.',
    );
    expect(
      SignMessages.forLabel('thank-you'),
      'An expression of gratitude: Thank you.',
    );
  });

  test('shows a readable fallback for labels without a custom message', () {
    expect(
      SignMessages.forLabel('GOOD MORNING'),
      'Detected sign: Good Morning.',
    );
  });
}
