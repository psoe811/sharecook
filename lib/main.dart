import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_root.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Application entry point.
///
/// This file initializes global dependencies required before the UI is built:
/// - Flutter bindings
/// - Supabase client (backend connection)
/// - Locale-specific date formatting (German)
///
/// The app is wrapped in a [ProviderScope] to enable Riverpod state management
/// throughout the widget tree.
///
/// The Supabase URL and anon key are passed in at build time, e.g.:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing Supabase configuration. Start the app with '
      '--dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<key> '
      '(see README).',
    );
  }

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  // Enables locale-specific date formatting used across the UI.
  await initializeDateFormatting('de');

  runApp(
    // Riverpod requires the app to be enclosed in a ProviderScope.
    ProviderScope(
      child: MyApp(),
    ),
  );
}

/// Lightweight Riverpod-aware root widget.
///
/// Delegates the actual application configuration to [AppRoot]
/// (routing, themes, transitions, and global app behavior).
class MyApp extends ConsumerWidget {
  /// Creates the root widget.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppRoot();
  }
}
