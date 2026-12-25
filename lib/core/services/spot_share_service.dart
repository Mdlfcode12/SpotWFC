import 'package:spot_wfc/core/utils/currency_formatter.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';
import 'package:url_launcher/url_launcher.dart';

/// Contract for sharing formatted WFC spot summaries to WhatsApp.
abstract interface class SpotShareService {
  Future<bool> shareToWhatsApp(String message);
}

/// Formats shareable SpotWFC messages and launches `https://wa.me/?text=...`
/// via `url_launcher`.
class UrlSpotShareService implements SpotShareService {
  const UrlSpotShareService();

  /// Builds a concise, WhatsApp-ready summary highlighting WFC metrics,
  /// minimum price, and Google Maps link (PRD Section 7 PLG).
  static String buildShareMessage({required Cafe cafe, required Uri mapsUri}) {
    return 'Cek spot WFC ini: *${cafe.name}* (${cafe.city})\n'
        'Alamat: ${cafe.address}\n'
        '• ${cafe.outletStatus.shortLabel}\n'
        '• ${cafe.wifiSpeed.shortLabel}\n'
        '• ${cafe.noiseLevel.shortLabel}\n'
        '• ${CurrencyFormatter.formatCompactPrice(cafe.minPrice)}\n'
        'Rute: $mapsUri\n'
        'Ditemukan lewat SpotWFC — Anti-zonk cari spot nugas & WFC.';
  }

  /// Builds the official WhatsApp click-to-chat HTTPS URI with URL-encoded
  /// message text.
  static Uri buildWhatsAppUri(String message) {
    return Uri.https('wa.me', '/', {'text': message});
  }

  @override
  Future<bool> shareToWhatsApp(String message) async {
    final uri = buildWhatsAppUri(message);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
