import 'package:shared_preferences/shared_preferences.dart';

// جهة الاتصال وقت الطوارئ
class EmergencyContact {
  final String name;
  final String phone;

  const EmergencyContact({required this.name, required this.phone});
}

// تنحفظ على الجهاز بس، وما نرسلها لأي سيرفر
class EmergencyContactStore {
  static const _nameKey = 'sos_contact_name';
  static const _phoneKey = 'sos_contact_phone';

  // يرجّع null لو المستخدم ما أضاف أحد
  Future<EmergencyContact?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_phoneKey);
    if (phone == null || phone.isEmpty) return null;

    return EmergencyContact(
      name: prefs.getString(_nameKey) ?? '',
      phone: phone,
    );
  }

  Future<void> save(EmergencyContact contact) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, contact.name.trim());
    // نشيل المسافات والشرطات عشان رابط الرسالة يشتغل صح
    await prefs.setString(
      _phoneKey,
      contact.phone.replaceAll(RegExp(r'[\s\-()]'), ''),
    );
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.remove(_phoneKey);
  }
}
