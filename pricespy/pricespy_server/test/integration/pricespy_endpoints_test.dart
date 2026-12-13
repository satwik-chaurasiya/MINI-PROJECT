import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given PriceSpy endpoints', (sessionBuilder, endpoints) {
    test('searchProducts returns 3 flagship forecasts and compareProducts returns 4 stores', () async {
      final flagship = await endpoints.product.searchProducts(sessionBuilder);
      expect(flagship.length, 3);
      expect(flagship.first.forecasts.length, 3);
      expect(flagship.first.chartData.length, 45);

      final quotes = await endpoints.product.compareProducts(
        sessionBuilder,
        'iPhone 15',
      );
      expect(quotes.length, 4);
      expect(
        quotes.map((q) => q.platform),
        containsAll(['Amazon', 'Flipkart', 'Walmart', 'eBay']),
      );
    });

    test('watchlist enforces Row-Level Security between users', () async {
      final userAId = const Uuid().v4();
      final userBId = const Uuid().v4();

      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(userAId, {}),
      );
      final userB = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(userBId, {}),
      );

      final created = await endpoints.watchlist.createAlert(
        userA,
        productId: 'prod_iphone15_128',
        productName: 'Apple iPhone 15 (128 GB, Black)',
        targetPrice: 60000,
        notifyMethod: 'Email',
        platform: 'Amazon',
        currentPrice: 65999,
        storeUrl: 'https://www.amazon.in/dp/B0CHX1W1XY',
      );
      expect(created.id, isNotNull);

      final listA = await endpoints.watchlist.getWatchlist(userA);
      final listB = await endpoints.watchlist.getWatchlist(userB);
      expect(listA.length, 1);
      expect(listB, isEmpty);

      final deletedByB = await endpoints.watchlist.deleteAlert(
        userB,
        created.id!,
      );
      expect(deletedByB, isFalse);

      final deletedByA = await endpoints.watchlist.deleteAlert(
        userA,
        created.id!,
      );
      expect(deletedByA, isTrue);
    });

    test('profile supports 6-digit phone OTP generation and verification', () async {
      final userId = const Uuid().v4();
      final authed = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(userId, {}),
      );

      final updated = await endpoints.profile.updateProfile(
        authed,
        fullName: 'Satwik Test',
        country: 'India',
        stateName: 'Karnataka',
        phoneNumber: '+919876543210',
      );
      expect(updated.isPhoneVerified, isFalse);

      final dispatch = await endpoints.profile.requestPhoneOtp(authed);
      expect(dispatch.success, isTrue);
      expect(dispatch.expiresInSeconds, 300);
      expect(dispatch.phoneOtpPreview?.length, 6);

      final badVerify = await endpoints.profile.verifyPhoneOtp(authed, '000000');
      if (dispatch.phoneOtpPreview != '000000') {
        expect(badVerify.success, isFalse);
      }

      final goodVerify = await endpoints.profile.verifyPhoneOtp(
        authed,
        dispatch.phoneOtpPreview!,
      );
      expect(goodVerify.success, isTrue);

      final profileAfter = await endpoints.profile.getMyProfile(authed);
      expect(profileAfter.isPhoneVerified, isTrue);
      expect(profileAfter.phoneOtpHash, isNull);
    });

    test('telemetry submitContactForm creates ticket ID', () async {
      final ticket = await endpoints.telemetry.submitContactForm(
        sessionBuilder,
        name: 'Test User',
        email: 'user@example.com',
        subject: 'Deployment check',
        message: 'Testing Serverpod contact ticket persistence.',
      );
      expect(ticket, startsWith('TICK-'));
    });
  });
}
