import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/sos/utils/sos_helpers.dart';

void main() {
  test('ambulance number follows the region', () {
    expect(ambulanceNumber('الرياض'), '911');
    expect(ambulanceNumber('مكة المكرمة'), '911');
    expect(ambulanceNumber('حائل'), '997');
  });

  test('message includes the map link', () {
    final text = sosMessage(trailName: 'كرا', lat: 21.3, lng: 40.2);
    expect(text, contains(mapLink(21.3, 40.2)));
  });

  test('message works without a location', () {
    final text = sosMessage(trailName: 'كرا', lat: null, lng: null);
    expect(text, contains('ما قدرت أحدد موقعي'));
  });

  test('sms body has no plus signs for spaces', () {
    final uri = smsUri('0500000000', 'a b');
    expect(uri.toString(), 'sms:0500000000?body=a%20b');
  });
}
