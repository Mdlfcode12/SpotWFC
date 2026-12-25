import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/services/spot_share_service.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

void main() {
  const mapsUrl =
      'https://www.google.com/maps/search/?api=1&query=-7.4059,109.2478';
  const sampleCafe = Cafe(
    id: '10000000-0000-4000-8000-000000000001',
    name: 'Kopi Ruang Fokus Unsoed',
    address: 'Jl. HR Boenyamin No. 48, Bancarkembar',
    city: 'Purwokerto',
    googleMapsUrl: mapsUrl,
    minPrice: 18000,
    outletStatus: OutletStatus.banyak,
    wifiSpeed: WifiSpeed.kencang,
    noiseLevel: NoiseLevel.tenang,
    photos: [],
    lat: -7.4059,
    lng: 109.2478,
    distanceMeters: 650,
    facilities: [FacilityType.acIndoor, FacilityType.musala],
    openingHours: {'senin': '08:00-23:00'},
  );

  group('UrlSpotShareService', () {
    test('buildShareMessage includes spot metadata, WFC metrics, and link', () {
      final mapsUri = Uri.parse(mapsUrl);
      final message = UrlSpotShareService.buildShareMessage(
        cafe: sampleCafe,
        mapsUri: mapsUri,
      );

      expect(message, contains('*Kopi Ruang Fokus Unsoed*'));
      expect(message, contains('(Purwokerto)'));
      expect(message, contains('Jl. HR Boenyamin No. 48, Bancarkembar'));
      expect(message, contains(sampleCafe.outletStatus.shortLabel));
      expect(message, contains(sampleCafe.wifiSpeed.shortLabel));
      expect(message, contains(sampleCafe.noiseLevel.shortLabel));
      expect(message, contains('Mulai Rp18rb'));
      expect(message, contains(mapsUri.toString()));
      expect(message, contains('SpotWFC'));
    });

    test(
      'buildWhatsAppUri returns official wa.me HTTPS URI with text param',
      () {
        const message = 'Cek spot WFC: *Kopi* & Teman\nBaris 2';
        final uri = UrlSpotShareService.buildWhatsAppUri(message);

        expect(uri.scheme, 'https');
        expect(uri.host, 'wa.me');
        expect(uri.path, '/');
        expect(uri.queryParameters['text'], message);
      },
    );
  });
}
