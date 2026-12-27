import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/core/theme/app_theme.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/contribute/data/repositories/contribute_repository_impl.dart';
import 'package:spot_wfc/features/contribute/domain/entities/cafe_submission.dart';
import 'package:spot_wfc/features/contribute/domain/repositories/photo_picker_service.dart';
import 'package:spot_wfc/features/contribute/presentation/providers/contribute_providers.dart';
import 'package:spot_wfc/features/contribute/presentation/screens/contribute_screen.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';

class _FakePhotoPickerService implements PhotoPickerService {
  @override
  Future<PickedPhoto?> pickFromCamera() async => PickedPhoto(
    bytes: Uint8List(512),
    fileName: 'camera.jpg',
    mimeType: 'image/jpeg',
  );

  @override
  Future<List<PickedPhoto>> pickFromGallery({required int maxCount}) async {
    return List.generate(
      maxCount,
      (index) => PickedPhoto(
        bytes: Uint8List(1024),
        fileName: 'gallery_$index.jpg',
        mimeType: 'image/jpeg',
      ),
    );
  }
}

void main() {
  testWidgets(
    'validates form, extracts Maps coords, enforces max 3 photos, and submits',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            enableMapTilesProvider.overrideWithValue(false),
            photoPickerServiceProvider.overrideWithValue(
              _FakePhotoPickerService(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ContributeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listScrollable = find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first;

      // Submit empty form -> shows validation messages.
      final submitButton = find.text('Kirim untuk Ditinjau');
      await tester.scrollUntilVisible(
        submitButton,
        250,
        scrollable: listScrollable,
      );
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Nama kafe minimal 2 karakter.'), findsOneWidget);

      // Scroll back to top and fill required text fields + Google Maps URL.
      final nameField = find.widgetWithText(TextFormField, 'Nama Kafe *');
      await tester.scrollUntilVisible(
        nameField,
        -250,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, 'Ruang Seduh Purwokerto');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Alamat / Patokan *'),
        'Jl. Prof. Dr. Suharso No. 90, Purwokerto',
      );
      final mapsField = find.widgetWithText(
        TextFormField,
        'Tautan Google Maps (Opsional)',
      );
      await tester.scrollUntilVisible(
        mapsField,
        200,
        scrollable: listScrollable,
      );
      await tester.enterText(
        mapsField,
        'https://www.google.com/maps/place/Kopi/@-7.4192,109.2496,17z',
      );
      await tester.pumpAndSettle();
      expect(find.text('Koordinat terdeteksi dari URL'), findsOneWidget);

      // Open map coordinate picker and confirm point.
      final pickerButton = find.text('Pilih Titik di Peta');
      await tester.scrollUntilVisible(
        pickerButton,
        150,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(pickerButton);
      await tester.pumpAndSettle();
      expect(find.text('Pilih Titik Lokasi Kafe'), findsOneWidget);
      await tester.tap(find.text('Pilih Titik Ini'));
      await tester.pumpAndSettle();

      // Pick photos from gallery (should fill up to 3/3 and hide add tile).
      final addPhotoTile = find.text('Tambah Foto\n(0/3)');
      await tester.scrollUntilVisible(
        addPhotoTile,
        250,
        scrollable: listScrollable,
      );
      await tester.ensureVisible(addPhotoTile);
      await tester.pumpAndSettle();
      await tester.tap(addPhotoTile);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih dari Galeri'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Foto\n(0/3)'), findsNothing);

      // Remove 1 photo -> add tile reappears showing (2/3).
      final removeButton = find.byIcon(Icons.close_rounded).first;
      await tester.ensureVisible(removeButton);
      await tester.pumpAndSettle();
      await tester.tap(removeButton);
      await tester.pumpAndSettle();
      expect(find.text('Tambah Foto\n(2/3)'), findsOneWidget);

      // Submit valid contribution.
      await tester.scrollUntilVisible(
        submitButton,
        250,
        scrollable: listScrollable,
      );
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('Usulan Spot Diterima!'), findsOneWidget);
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      // Scroll back to top and verify local pending banner appears.
      final pendingBanner = find.text('1 Usulan Menunggu Moderasi (Pending)');
      await tester.scrollUntilVisible(
        pendingBanner,
        -250,
        scrollable: listScrollable,
      );
      expect(pendingBanner, findsOneWidget);
      final saved = prefs.getStringList(
        ContributeRepositoryImpl.localSubmissionsKey,
      );
      expect(saved?.length, 1);
    },
  );
}
