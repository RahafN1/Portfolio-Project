import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/admin/form/trail_form_rules.dart';

void main() {
  test('extracts the link from shared text', () {
    expect(
      extractUrl('وادي لجب\nhttps://maps.app.goo.gl/abc?g_st=ic'),
      'https://maps.app.goo.gl/abc?g_st=ic',
    );
  });

  test('accepts Google Maps links only', () {
    expect(isGoogleMapsUrl('https://maps.app.goo.gl/abc'), isTrue);
    expect(isGoogleMapsUrl('https://www.google.com/maps/place/x'), isTrue);
    expect(isGoogleMapsUrl('https://maps.google.com/?q=1,2'), isTrue);
    expect(isGoogleMapsUrl('http://maps.app.goo.gl/abc'), isFalse);
    expect(isGoogleMapsUrl('https://google.com.evil.com/maps'), isFalse);
    expect(isGoogleMapsUrl('https://www.google.com/search?q=x'), isFalse);
  });

  test('detects Arabic letters', () {
    expect(hasArabic('مسار'), isTrue);
    expect(hasArabic('Lajab 2'), isFalse);
  });
}
