import 'dart:typed_data';

import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

/// Represents a client-compressed photo selected for cafe submission.
/// Pure Dart — must not import Flutter.
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;

  int get sizeInBytes => bytes.length;

  String get sizeKbLabel {
    final kb = sizeInBytes / 1024;
    if (kb < 1) {
      return '$sizeInBytes B';
    }
    return '${kb.toStringAsFixed(0)} KB';
  }
}

/// Immutable payload for submitting a new WFC spot contribution.
class CafeSubmissionInput {
  const CafeSubmissionInput({
    required this.name,
    required this.address,
    required this.city,
    required this.lat,
    required this.lng,
    this.googleMapsUrl,
    required this.minPrice,
    required this.outletStatus,
    required this.wifiSpeed,
    required this.noiseLevel,
    required this.openingHours,
    required this.facilities,
    required this.photos,
  });

  final String name;
  final String address;
  final String city;
  final double lat;
  final double lng;
  final String? googleMapsUrl;
  final int minPrice;
  final OutletStatus outletStatus;
  final WifiSpeed wifiSpeed;
  final NoiseLevel noiseLevel;
  final Map<String, String> openingHours;
  final Set<FacilityType> facilities;
  final List<PickedPhoto> photos;
}

/// Delivery state of a submitted cafe contribution.
enum ContributionStatus {
  submittedOnline('submitted_online', 'Terkirim • Menunggu Moderasi'),
  queuedOffline('queued_offline', 'Tersimpan Lokal • Menunggu Koneksi');

  const ContributionStatus(this.value, this.label);

  final String value;
  final String label;

  static ContributionStatus fromValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'submitted_online' => ContributionStatus.submittedOnline,
      _ => ContributionStatus.queuedOffline,
    };
  }
}

/// Lightweight local record showing the user's submitted pending spots.
class ContributionRecord {
  const ContributionRecord({
    required this.id,
    required this.name,
    required this.city,
    required this.submittedAt,
    required this.status,
    required this.photoCount,
  });

  factory ContributionRecord.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse(
      json['submitted_at']?.toString() ?? '',
    );
    final rawCount = json['photo_count'];
    final photoCount = rawCount is num
        ? rawCount.toInt()
        : int.tryParse(rawCount?.toString() ?? '') ?? 0;

    return ContributionRecord(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      submittedAt: parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0),
      status: ContributionStatus.fromValue(json['status']?.toString()),
      photoCount: photoCount,
    );
  }

  final String id;
  final String name;
  final String city;
  final DateTime submittedAt;
  final ContributionStatus status;
  final int photoCount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'city': city,
      'submitted_at': submittedAt.toIso8601String(),
      'status': status.value,
      'photo_count': photoCount,
    };
  }
}
