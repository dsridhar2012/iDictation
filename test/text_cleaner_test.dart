import 'package:flutter_test/flutter_test.dart';
import 'package:idictation/features/cleanup/text_cleaner.dart';

void main() {
  group('TextCleaner', () {
    test('normalizes whitespace and sentence casing', () {
      expect(TextCleaner.clean('  hello   world  '), 'Hello world.');
      expect(TextCleaner.clean('hello ,world'), 'Hello, world.');
      expect(TextCleaner.clean(''), isEmpty);
    });

    test('formats professional output locally', () {
      expect(TextCleaner.professional('i can send this today'),
          'I can send this today.');
    });

    test('makes readable bullets from a list-like sentence', () {
      expect(
        TextCleaner.bullets('first item, second item'),
        '• First item\n• second item',
      );
      expect(TextCleaner.bullets(''), isEmpty);
    });
  });
}
