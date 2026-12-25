import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/services/external_map_launcher.dart';

void main() {
  group('UrlExternalMapLauncher.buildGoogleMapsUri', () {
    test('accepts valid HTTPS Google Maps URLs', () {
      final shortLink = UrlExternalMapLauncher.buildGoogleMapsUri(
        lat: -7.4059,
        lng: 109.2478,
        googleMapsUrl: 'https://maps.app.goo.gl/spotwfc123',
      );
      expect(shortLink.host, 'maps.app.goo.gl');

      final fullLink = UrlExternalMapLauncher.buildGoogleMapsUri(
        lat: -7.4059,
        lng: 109.2478,
        googleMapsUrl:
            'https://www.google.com/maps/search/?api=1&query=-7.4059,109.2478',
      );
      expect(fullLink.scheme, 'https');
      expect(fullLink.host, 'www.google.com');
    });

    test('falls back to coordinate URL for insecure or untrusted links', () {
      final httpLink = UrlExternalMapLauncher.buildGoogleMapsUri(
        lat: -7.4059,
        lng: 109.2478,
        googleMapsUrl: 'http://www.google.com/maps/search/?api=1&query=1,2',
      );
      expect(httpLink.scheme, 'https');
      expect(httpLink.queryParameters['query'], '-7.4059,109.2478');

      final untrustedHost = UrlExternalMapLauncher.buildGoogleMapsUri(
        lat: -7.4059,
        lng: 109.2478,
        googleMapsUrl: 'https://evil.example.com/maps?q=phish',
      );
      expect(untrustedHost.host, 'www.google.com');
      expect(untrustedHost.queryParameters['query'], '-7.4059,109.2478');
    });

    test('builds coordinate fallback URL when url is null or empty', () {
      final uri = UrlExternalMapLauncher.buildGoogleMapsUri(
        lat: -7.4243,
        lng: 109.2302,
      );
      expect(
        uri.toString(),
        'https://www.google.com/maps/search/?api=1&query=-7.4243%2C109.2302',
      );
    });
  });
}
