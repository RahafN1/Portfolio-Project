// قواعد التحقق من حقول نموذج المسار

final _arabic = RegExp(r'[\u0621-\u064A]');

bool hasArabic(String text) => _arabic.hasMatch(text);

// لما تنسخين من قوقل ماب ممكن يجي اسم المكان قبل الرابط، فنطلع الرابط بس
String extractUrl(String text) =>
    RegExp(r'https?://\S+').firstMatch(text)?.group(0) ?? text.trim();

// نفس شروط السيرفر
bool isGoogleMapsUrl(String text) {
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme != 'https' || text.length > 500) return false;
  final host = uri.host.toLowerCase();
  if (host == 'maps.app.goo.gl') return true;
  if (host == 'goo.gl') return uri.path.startsWith('/maps');
  if (!RegExp(r'^(www\.|maps\.)?google\.(com|com\.sa)$').hasMatch(host)) {
    return false;
  }
  return host.startsWith('maps.') || uri.path.startsWith('/maps');
}
