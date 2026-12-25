import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/core/services/deep_link_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('custom-scheme route info is consumed before go_router sees it', () async {
    final service = DeepLinkService();
    final consumed = await service.didPushRouteInformation(
      RouteInformation(
        uri: Uri.parse('mymadec://reset-password?token=TEST1234567890123456'),
      ),
    );
    expect(consumed, isTrue);
  });

  test('regular routes are left to the router', () async {
    final service = DeepLinkService();
    final consumed = await service.didPushRouteInformation(
      RouteInformation(uri: Uri.parse('/home')),
    );
    expect(consumed, isFalse);
  });

  test('locationFromUri keeps the token', () {
    expect(
      DeepLinkService.locationFromUri(
        Uri.parse('mymadec://reset-password?token=ABC'),
      ),
      '/reset-password?token=ABC',
    );
  });
}
