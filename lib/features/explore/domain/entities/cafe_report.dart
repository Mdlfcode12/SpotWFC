/// Report categories matching the CHECK constraint in `public.cafe_reports`.
/// Pure Dart — must not import Flutter.
enum CafeReportType {
  tutupPermanen('tutup_permanen', 'Kafe Tutup Permanen'),
  wifiBermasalah('wifi_bermasalah', 'Wi-Fi Bermasalah / Berubah'),
  infoSalah('info_salah', 'Info Harga / Colokan / Jam Salah'),
  lainnya('lainnya', 'Lainnya');

  const CafeReportType(this.value, this.label);

  final String value;
  final String label;
}

/// Input payload for reporting outdated or inaccurate cafe information.
class CafeReportInput {
  const CafeReportInput({
    required this.cafeId,
    required this.reportType,
    this.note,
  });

  final String cafeId;
  final CafeReportType reportType;
  final String? note;
}

/// Input payload for requesting city expansion (PRD Section 8).
class CityRequestInput {
  const CityRequestInput({required this.cityName, this.province, this.note});

  final String cityName;
  final String? province;
  final String? note;
}
