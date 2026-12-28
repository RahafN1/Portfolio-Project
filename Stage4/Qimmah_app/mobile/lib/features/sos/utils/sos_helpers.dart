// المناطق اللي يغطيها الرقم الموحد 911
const _unifiedRegions = ['الرياض', 'مكة', 'المدينة', 'الشرقية'];

// رقم الإسعاف حسب منطقة المسار (نمرر trail.regionAr)
String ambulanceNumber(String regionAr) {
  final unified = _unifiedRegions.any(regionAr.contains);
  return unified ? '911' : '997';
}

String mapLink(double lat, double lng) =>
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

// نص الرسالة اللي تروح للأهل
String sosMessage({
  required String trailName,
  required double? lat,
  required double? lng,
  double? accuracyMeters,
  DateTime? time,
  bool english = false,
}) {
  final lines = <String>[
    english
        ? 'I need help! I am hiking: $trailName'
        : 'أحتاج مساعدة! أنا في مسار: $trailName',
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
