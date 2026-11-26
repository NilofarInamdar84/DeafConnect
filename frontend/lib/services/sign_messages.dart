class SignMessages {
  static const Map<String, String> _messages = {
    'HELLO': 'A greeting: Hello.',
    'THANK_YOU': 'An expression of gratitude: Thank you.',
    'NO': 'A negative response: No.',
    'YES': 'An affirmative response: Yes.',
    'HELP': 'A request for assistance: Help.',
  };

  static String displayLabel(String label) {
    return label
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0]}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static String forLabel(String label) {
    final key = label.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
    return _messages[key] ?? 'Detected sign: ${displayLabel(label)}.';
  }
}
