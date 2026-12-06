/// Türkçe karakterleri bozmadan arama ve eşleştirme anahtarı üretir.
String normalizeKey(String value) {
  final collapsed = value.trim().replaceAll(RegExp(r'\s+'), ' ');
  final mapped = collapsed.replaceAll('İ', 'i').replaceAll('I', 'ı');
  return mapped.toLowerCase().replaceAll('i̇', 'i');
}

String cleanText(String value) => value.trim().replaceAll(RegExp(r'\s+'), ' ');

String? blankToNull(String? value) {
  if (value == null) return null;
  final cleaned = cleanText(value);
  return cleaned.isEmpty ? null : cleaned;
}
