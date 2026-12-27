import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/features/contribute/data/repositories/contribute_repository_impl.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/usecases/submit_cafe_usecase.dart';
import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

void main() {
  PickedPhoto samplePhoto({
    String fileName = 'meja.jpg',
    int byteLength = 1024,
  }) {
    return PickedPhoto(
      bytes: Uint8List(byteLength),
      fileName: fileName,
      mimeType: 'image/jpeg',
    );
  }

  CafeSubmissionInput validInput({
    String name = 'Kopi Kerja Baru',
    String address = 'Jl. HR Boenyamin No. 99',
    String city = 'Purwokerto',
    double lat = -7.4059,
    double lng = 109.2478,
    String? googleMapsUrl = 'https://maps.app.goo.gl/test123',
    int minPrice = 18000,
    List<PickedPhoto>? photos,
  }) {
    return CafeSubmissionInput(
      name: name,
      address: address,
      city: city,
      lat: lat,
      lng: lng,
      googleMapsUrl: googleMapsUrl,
      minPrice: minPrice,
      outletStatus: OutletStatus.banyak,
      wifiSpeed: WifiSpeed.kencang,
      noiseLevel: NoiseLevel.tenang,
      openingHours: const {'senin': '08:00-22:00'},
      facilities: const {FacilityType.acIndoor, FacilityType.musala},
      photos: photos ?? [samplePhoto()],
    );
  }

  group('SubmitCafeUseCase & ContributeRepositoryImpl (offline queue)', () {
    test('queues valid submission offline and stores pending record', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = ContributeRepositoryImpl(prefs: prefs);
      final useCase = SubmitCafeUseCase(repo);

      final record = await useCase(validInput());
      expect(record.name, 'Kopi Kerja Baru');
      expect(record.status, ContributionStatus.queuedOffline);
      expect(record.photoCount, 1);

      final pending = prefs.getStringList(
        ContributeRepositoryImpl.pendingSubmissionsKey,
      );
      expect(pending?.length, 1);
      final decoded = jsonDecode(pending?.first ?? '{}') as Map;
      expect(decoded['status'], 'pending');
      expect(decoded['outlet_status'], 'banyak');

      final history = repo.loadLocalSubmissions();
      expect(history.length, 1);
      expect(history.first.name, 'Kopi Kerja Baru');
      expect(repo.getPendingQueueCount(), 1);
      expect(await repo.syncPendingSubmissions(), 0);
    });

    test(
      'rejects invalid name, address, price, coordinates, and URL',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final useCase = SubmitCafeUseCase(
          ContributeRepositoryImpl(prefs: prefs),
        );

        await expectLater(
          () => useCase(validInput(name: 'A')),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(validInput(address: 'Jl')),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(validInput(minPrice: -1000)),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(validInput(lat: 99)),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(validInput(googleMapsUrl: 'https://evil.example/maps')),
          throwsA(isA<SubmissionValidationException>()),
        );
      },
    );

    test(
      'rejects more than 3 photos, oversized photo, or invalid extension',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final useCase = SubmitCafeUseCase(
          ContributeRepositoryImpl(prefs: prefs),
        );

        await expectLater(
          () => useCase(
            validInput(
              photos: [
                samplePhoto(fileName: '1.jpg'),
                samplePhoto(fileName: '2.jpg'),
                samplePhoto(fileName: '3.jpg'),
                samplePhoto(fileName: '4.jpg'),
              ],
            ),
          ),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(
            validInput(
              photos: [
                samplePhoto(
                  byteLength: SubmitCafeUseCase.maxPhotoSizeBytes + 1,
                ),
              ],
            ),
          ),
          throwsA(isA<SubmissionValidationException>()),
        );
        await expectLater(
          () => useCase(validInput(photos: [samplePhoto(fileName: 'doc.pdf')])),
          throwsA(isA<SubmissionValidationException>()),
        );
      },
    );

    test(
      'syncPendingSubmissions replays queue, retains failures, skips malformed JSON, and keeps concurrent entries',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final offlineRepo = ContributeRepositoryImpl(prefs: prefs);

        final first = await offlineRepo.submitCafe(
          validInput(name: 'Kopi Sukses'),
        );
        final second = await offlineRepo.submitCafe(
          validInput(name: 'Kopi Gagal'),
        );
        expect(first.id, isNot(second.id));

        // Inject one malformed JSON entry alongside queued submissions.
        final queueWithBad = List<String>.of(
          prefs.getStringList(ContributeRepositoryImpl.pendingSubmissionsKey) ??
              const [],
        )..add('{invalid-json');
        await prefs.setStringList(
          ContributeRepositoryImpl.pendingSubmissionsKey,
          queueWithBad,
        );

        final submittedNames = <String>[];
        final syncRepo = ContributeRepositoryImpl(
          prefs: prefs,
          remoteSubmitOverride: (params) async {
            final name = params['cafe_name']?.toString() ?? '';
            if (name == 'Kopi Sukses') {
              // Simulate a concurrent offline enqueue happening during await.
              await offlineRepo.submitCafe(validInput(name: 'Kopi Baru'));
              submittedNames.add(name);
              return;
            }
            throw Exception('Temporary network failure');
          },
        );

        final syncedCount = await syncRepo.syncPendingSubmissions();
        expect(syncedCount, 1);
        expect(submittedNames, ['Kopi Sukses']);

        final remaining =
            prefs.getStringList(
              ContributeRepositoryImpl.pendingSubmissionsKey,
            ) ??
            const [];
        expect(remaining.length, 2);
        final remainingNames = remaining
            .map((raw) => (jsonDecode(raw) as Map)['name']?.toString())
            .toSet();
        expect(remainingNames, {'Kopi Gagal', 'Kopi Baru'});

        final history = syncRepo.loadLocalSubmissions();
        final firstUpdated = history.firstWhere((r) => r.id == first.id);
        final secondUpdated = history.firstWhere((r) => r.id == second.id);
        expect(firstUpdated.status, ContributionStatus.submittedOnline);
        expect(secondUpdated.status, ContributionStatus.queuedOffline);
      },
    );
  });
}
