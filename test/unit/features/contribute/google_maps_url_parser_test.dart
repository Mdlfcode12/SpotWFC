import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/features/contribute/domain/utils/google_maps_url_parser.dart';

void main() {
  group('GoogleMapsUrlParser.isValidGoogleMapsUrl', () {
    test('accepts trusted HTTPS Google Maps links', () {
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl(
          'https://maps.app.goo.gl/abc123',
        ),
        isTrue,
      );
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl('https://goo.gl/maps/xyz789'),
        isTrue,
      );
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl(
          'https://www.google.com/maps/search/?api=1&query=-7.4059,109.2478',
        ),
        isTrue,
      );
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl(
          'https://maps.google.com/?q=-7.4059,109.2478',
        ),
        isTrue,
      );
    });

    test('rejects insecure HTTP, empty, or untrusted links', () {
      expect(GoogleMapsUrlParser.isValidGoogleMapsUrl(''), isFalse);
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl(
          'http://www.google.com/maps?q=1,2',
        ),
        isFalse,
      );
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl(
          'https://evil.example.com/maps?q=1,2',
        ),
        isFalse,
      );
      expect(
        GoogleMapsUrlParser.isValidGoogleMapsUrl('https://maps.app.goo.gl/'),
        isFalse,
      );
    });
  });

  group('GoogleMapsUrlParser.extractCoordinates', () {
    test('extracts from @lat,lng pattern', () {
      final coords = GoogleMapsUrlParser.extractCoordinates(
        'https://www.google.com/maps/place/Kopi/@-7.4059,109.2478,17z',
      );
      expect(coords, isNotNull);
      expect(coords?.lat, closeTo(-7.4059, 0.0001));
      expect(coords?.lng, closeTo(109.2478, 0.0001));
    });

    test('extracts from query=, q=, and encoded comma', () {
      final queryCoords = GoogleMapsUrlParser.extractCoordinates(
        'https://www.google.com/maps/search/?api=1&query=-7.4243%2C109.2302',
      );
      expect(queryCoords?.lat, closeTo(-7.4243, 0.0001));
      expect(queryCoords?.lng, closeTo(109.2302, 0.0001));

      final qCoords = GoogleMapsUrlParser.extractCoordinates(
        'https://maps.google.com/?q=-7.4192,109.2496',
      );
      expect(qCoords?.lat, closeTo(-7.4192, 0.0001));
      expect(qCoords?.lng, closeTo(109.2496, 0.0001));
    });

    test('extracts from !3dlat!4dlng place pattern', () {
      final coords = GoogleMapsUrlParser.extractCoordinates(
        'https://www.google.com/maps/place/Kopi/data=!3d-7.4125!4d109.2421',
      );
      expect(coords?.lat, closeTo(-7.4125, 0.0001));
      expect(coords?.lng, closeTo(109.2421, 0.0001));
    });

    test('returns null for missing or out-of-range coordinates', () {
      expect(
        GoogleMapsUrlParser.extractCoordinates('https://maps.app.goo.gl/short'),
        isNull,
      );
      expect(
        GoogleMapsUrlParser.extractCoordinates(
          'https://www.google.com/maps/@120.0,200.0,15z',
        ),
        isNull,
      );
    });
  });
}
