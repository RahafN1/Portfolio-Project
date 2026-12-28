// رقم الإسعاف (الهلال الأحمر)
const ambulanceNumber = '997';

String mapLink(double lat, double lng) =>
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

// نص الرسالة اللي تروح للأهل
String sosMessage({
  String? trailName,
  required double? lat,
  required double? lng,
  double? accuracyMeters,
  DateTime? time,
  bool english = false,
}) {
  final lines = <String>[
    english ? 'I need help!' : 'أحتاج مساعدة!',
    if (trailName != null)
      english ? 'I am hiking: $trailName' : 'أنا في مسار: $trailName',
  ];

  if (lat == null || lng == null) {
    lines.add(english ? 'My location is unavailable.' : 'ما قدرت أحدد موقعي.');
  } else {
    lines.add(mapLink(lat, lng));
    if (accuracyMeters != null) {
      final m = accuracyMeters.round();
      lines.add(english ? 'Accuracy: $m m' : 'دقة الموقع: $m متر');
    }
    if (time != null) {
      final h = time.hour.toString().padLeft(2, '0');
      final min = time.minute.toString().padLeft(2, '0');
      lines.add(english ? 'Location time: $h:$min' : 'وقت الموقع: $h:$min');
    }
  }
  return lines.join('\n');
}

Uri callUri(String phone) => Uri(scheme: 'tel', path: phone);

// نرمّز النص بأنفسنا عشان المسافات ما تتحول إلى +
Uri smsUri(String phone, String body) =>
    Uri.parse('sms:$phone?body=${Uri.encodeComponent(body)}');
