import 'package:url_launcher/url_launcher.dart';

/// Contract for opening external navigation links (Google Maps deep-link).
abstract interface class ExternalMapLauncher {
  Future<bool> openGoogleMaps({
    required double lat,
    required double lng,
    String? googleMapsUrl,
  });
}

/// Validates and launches Google Maps URLs using `url_launcher`.
class UrlExternalMapLauncher implements ExternalMapLauncher {
  const UrlExternalMapLauncher();

  /// Builds a validated HTTPS Google Maps URI. Falls back to a safe coordinate
  /// search URL whenever [googleMapsUrl] is null, non-HTTPS, or uses an
  /// untrusted host.
  static Uri buildGoogleMapsUri({
    required double lat,
    required double lng,
    String? googleMapsUrl,
  }) {
    final raw = googleMapsUrl?.trim();
    if (raw != null && raw.isNotEmpty) {
      final parsed = Uri.tryParse(raw);
      if (parsed != null && _isAllowedGoogleMapsUri(parsed)) {
        return parsed;
      }
    }
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$lat,$lng',
    });
  }

  static bool _isAllowedGoogleMapsUri(Uri uri) {
    if (uri.scheme.toLowerCase() != 'https') {
      return false;
    }
    final host = uri.host.toLowerCase();
    if (host == 'maps.app.goo.gl') {
      return uri.path.isNotEmpty;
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

  @override
  Future<bool> openGoogleMaps({
    required double lat,
    required double lng,
    String? googleMapsUrl,
  }) async {
    final uri = buildGoogleMapsUri(
      lat: lat,
      lng: lng,
      googleMapsUrl: googleMapsUrl,
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
