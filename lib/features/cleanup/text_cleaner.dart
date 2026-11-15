class TextCleaner {
  static String clean(String input) {
    var text = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return text;

    text = text.replaceAllMapped(
      RegExp(r'\s+([,.!?;:])'),
      (match) => match[1]!,
    );
    text = text.replaceAllMapped(
      RegExp(r'([,.!?;:])([A-Za-z0-9])'),
      (match) => '${match[1]} ${match[2]}',
    );
    text = text.replaceAllMapped(
      RegExp(r'(^|[.!?]\s+)([a-z])'),
      (match) => '${match[1]}${match[2]!.toUpperCase()}',
    );
    if (!RegExp(r'[.!?]$').hasMatch(text)) text = '$text.';
    return text;
  }

  static String professional(String input) {
    final cleaned = clean(input);
    if (cleaned.isEmpty) return cleaned;
    return cleaned.replaceAll(RegExp(r'\b(i)\b'), 'I');
  }

  static String bullets(String input) {
    final cleaned = clean(input).replaceAll(RegExp(r'[.!?]$'), '');
    if (cleaned.isEmpty) return '';
    final points = cleaned.split(RegExp(r'[,;]|\band\b', caseSensitive: false));
    if (points.length == 1) return '• ${points.single.trim()}';
    return points
        .map((point) => point.trim())
        .where((point) => point.isNotEmpty)
        .map((point) => '• $point')
        .join('\n');
  }
}
