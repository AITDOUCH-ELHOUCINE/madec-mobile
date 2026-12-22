import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/core/services/deep_link_service.dart';

void main() {
  String? locate(String link) => DeepLinkService.locationFromUri(Uri.parse(link));

  test('the account e-mail link opens the sign-in screen', () {
    expect(locate('mymadec://login'), '/login');
  });

  test('the reset link keeps its code', () {
    expect(locate('mymadec://reset-password?token=abc-DEF_1'),
        '/reset-password?token=abc-DEF_1');
  });

  test('other links are ignored', () {
    expect(locate('mymadec://unknown'), isNull);
  });
}
