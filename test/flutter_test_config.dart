import 'dart:async';

import 'package:google_fonts/google_fonts.dart';

/// Disables runtime HTTP font fetching across the entire Flutter test suite so
/// widget tests remain deterministic and offline-safe.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await testMain();
}
