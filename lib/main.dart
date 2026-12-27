import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spot_wfc/app.dart';
import 'package:spot_wfc/core/config/app_config.dart';
import 'package:spot_wfc/features/bookmarks/presentation/providers/bookmark_providers.dart';
import 'package:spot_wfc/features/contribute/presentation/providers/contribute_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error');
    return true;
  };

  final sharedPreferences = await SharedPreferences.getInstance();
  SupabaseClient? supabaseClient;

  if (AppConfig.isSupabaseConfigured) {
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
      );
      supabaseClient = Supabase.instance.client;
    } on Exception catch (error) {
      debugPrint('Supabase init failed, using local fallback: $error');
    }
  }

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      supabaseClientProvider.overrideWithValue(supabaseClient),
    ],
  );

  if (supabaseClient != null) {
    unawaited(_triggerBackgroundQueueSync(container));
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const SpotWfcApp()),
  );
}

Future<void> _triggerBackgroundQueueSync(ProviderContainer container) async {
  try {
    await container.read(localSubmissionsProvider.notifier).syncPending();
    await container.read(cafeReportRepositoryProvider).syncPendingQueue();
  } on Exception catch (error) {
    debugPrint('Background offline queue sync skipped: $error');
  }
}
