import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_root.dart';
import 'package:intl/date_symbol_data_local.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase init
  await Supabase.initialize(
    url: 'https://zmkonnesatghhxwmujxa.supabase.co',
    anonKey: 'REMOVED_SUPABASE_ANON_KEY',
  );

  await initializeDateFormatting('de');

  runApp(
    // Riverpod requires the app to be enclosed in a ProviderScope. Do not change or stuff WILL break.
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppRoot();
  }
}
