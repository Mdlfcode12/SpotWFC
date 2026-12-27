import 'package:spot_wfc/features/explore/domain/entities/cafe.dart';

const Object _sentinel = Object();

/// Ordering options for nearby WFC cafe results.
/// Pure Dart — must not import Flutter.
enum CafeSortBy {
  nearest('nearest', 'Terdekat'),
  cheapest('cheapest', 'Termurah'),
  bestWfc('best_wfc', 'Skor WFC');

  const CafeSortBy(this.value, this.label);

  final String value;
  final String label;
}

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
    this.sortBy = CafeSortBy.nearest,
    this.radiusMeters = defaultRadiusMeters,
  });

  static const int quickUnder25kPrice = 25000;
  static const int defaultRadiusMeters = 10000;
  static const List<({int meters, String label})> radiusPresets = [
    (meters: 2000, label: '2 km'),
    (meters: 5000, label: '5 km'),
    (meters: 10000, label: '10 km'),
    (meters: 50000, label: 'Semua'),
  ];

  final String searchQuery;
  final bool openNowOnly;
  final OutletStatus? outletStatus;
  final WifiSpeed? wifiSpeed;
  final NoiseLevel? noiseLevel;
  final int? maxPrice;
  final Set<FacilityType> requiredFacilities;
  final CafeSortBy sortBy;
  final int radiusMeters;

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
    if (sortBy != CafeSortBy.nearest) {
      count++;
    }
    if (radiusMeters != defaultRadiusMeters) {
      count++;
    }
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
      requiredFacilities.isNotEmpty ||
      sortBy != CafeSortBy.nearest ||
      radiusMeters != defaultRadiusMeters;

  CafeFilter copyWith({
    String? searchQuery,
    bool? openNowOnly,
    Object? outletStatus = _sentinel,
    Object? wifiSpeed = _sentinel,
    Object? noiseLevel = _sentinel,
    Object? maxPrice = _sentinel,
    Set<FacilityType>? requiredFacilities,
    CafeSortBy? sortBy,
    int? radiusMeters,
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
      sortBy: sortBy ?? this.sortBy,
      radiusMeters: radiusMeters ?? this.radiusMeters,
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
        other.sortBy == sortBy &&
        other.radiusMeters == radiusMeters &&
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
    sortBy,
    radiusMeters,
    Object.hashAllUnordered(requiredFacilities),
  );
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (a.length != b.length) {
    return false;
  }
  return a.containsAll(b);
}
