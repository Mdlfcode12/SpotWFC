/// Pure Dart validator and coordinate extractor for Google Maps URLs.
abstract final class GoogleMapsUrlParser {
  static final RegExp _atCoordPattern = RegExp(r'@(-?\d+\.\d+),(-?\d+\.\d+)');
  static final RegExp _queryCoordPattern = RegExp(
    r'[?&](?:query|q|ll)=(-?\d+\.\d+)(?:,|%2[Cc])(-?\d+\.\d+)',
  );
  static final RegExp _placeCoordPattern = RegExp(
    r'!3d(-?\d+\.\d+)!4d(-?\d+\.\d+)',
  );

  /// Returns `true` if [raw] is a valid HTTPS Google Maps URL.
  static bool isValidGoogleMapsUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return false;
    }

    final host = uri.host.toLowerCase();
    if (host == 'maps.app.goo.gl') {
      return uri.path.length > 1;
    }
    if (host == 'goo.gl') {
      return uri.path.startsWith('/maps');
    }
    final isGoogleDomain =
        host == 'google.com' ||
        host == 'www.google.com' ||
        host == 'google.co.id' ||
        host == 'www.google.co.id' ||
        host == 'maps.google.com';
    return isGoogleDomain &&
        (host == 'maps.google.com' || uri.path.startsWith('/maps'));
  }

  /// Extracts `(lat, lng)` from common Google Maps URL patterns, or returns
  /// `null` if coordinates are absent or out of valid bounds.
  static ({double lat, double lng})? extractCoordinates(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final patterns = [_placeCoordPattern, _queryCoordPattern, _atCoordPattern];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(trimmed);
      if (match == null) {
        continue;
      }
      final lat = double.tryParse(match.group(1) ?? '');
      final lng = double.tryParse(match.group(2) ?? '');
      if (lat != null &&
          lng != null &&
          lat >= -90 &&
          lat <= 90 &&
          lng >= -180 &&
          lng <= 180) {
        return (lat: lat, lng: lng);
      }
    }

    return null;
  }
}
