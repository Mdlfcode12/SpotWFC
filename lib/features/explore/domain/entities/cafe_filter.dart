import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

const Object _sentinel = Object();

/// Immutable filter criteria shared by quick-filter chips and the advanced
/// filter bottom sheet.
/// Pure Dart — must not import Flutter.
class CafeFilter {
  const CafeFilter({
    this.searchQuery = '',
    this.openNowOnly = false,
    this.outletStatus,
    this.wifiSpeed,
    this.noiseLevel,
    this.maxPrice,
    this.requiredFacilities = const {},
  });

  static const int quickUnder25kPrice = 25000;

  final String searchQuery;
  final bool openNowOnly;
  final OutletStatus? outletStatus;
  final WifiSpeed? wifiSpeed;
  final NoiseLevel? noiseLevel;
  final int? maxPrice;
  final Set<FacilityType> requiredFacilities;

  /// Count of active filters inside the Advanced Filter Bottom Sheet.
  int get activeAdvancedFilterCount {
    var count = 0;
    if (outletStatus != null) {
      count++;
    }
    if (wifiSpeed != null) {
      count++;
    }
    if (noiseLevel != null) {
      count++;
    }
    count += requiredFacilities.length;
    return count;
  }

  /// Whether any quick filter, advanced filter, or search text is active.
  bool get hasAnyFilter =>
      searchQuery.trim().isNotEmpty ||
      openNowOnly ||
      outletStatus != null ||
      wifiSpeed != null ||
      noiseLevel != null ||
      maxPrice != null ||
      requiredFacilities.isNotEmpty;

  CafeFilter copyWith({
    String? searchQuery,
    bool? openNowOnly,
    Object? outletStatus = _sentinel,
    Object? wifiSpeed = _sentinel,
    Object? noiseLevel = _sentinel,
    Object? maxPrice = _sentinel,
    Set<FacilityType>? requiredFacilities,
  }) {
    return CafeFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      openNowOnly: openNowOnly ?? this.openNowOnly,
      outletStatus: identical(outletStatus, _sentinel)
          ? this.outletStatus
          : outletStatus as OutletStatus?,
      wifiSpeed: identical(wifiSpeed, _sentinel)
          ? this.wifiSpeed
          : wifiSpeed as WifiSpeed?,
      noiseLevel: identical(noiseLevel, _sentinel)
          ? this.noiseLevel
          : noiseLevel as NoiseLevel?,
      maxPrice: identical(maxPrice, _sentinel)
          ? this.maxPrice
          : maxPrice as int?,
      requiredFacilities: requiredFacilities == null
          ? this.requiredFacilities
          : Set<FacilityType>.unmodifiable(requiredFacilities),
    );
  }

  CafeFilter reset() => const CafeFilter();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CafeFilter &&
        other.searchQuery == searchQuery &&
        other.openNowOnly == openNowOnly &&
        other.outletStatus == outletStatus &&
        other.wifiSpeed == wifiSpeed &&
        other.noiseLevel == noiseLevel &&
        other.maxPrice == maxPrice &&
        _setEquals(other.requiredFacilities, requiredFacilities);
  }

  @override
  int get hashCode => Object.hash(
    searchQuery,
    openNowOnly,
    outletStatus,
    wifiSpeed,
    noiseLevel,
    maxPrice,
    Object.hashAllUnordered(requiredFacilities),
  );
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (a.length != b.length) {
    return false;
  }
  return a.containsAll(b);
}
