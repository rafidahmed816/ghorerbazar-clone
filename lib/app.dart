import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/env/env_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static Future<void> init() async {
    await dotenv.load(fileName: ".env");
    final url = EnvConfig.supabaseUrl;
    final anonKey = EnvConfig.supabaseAnonKey;

    // If environment variables are missing, skip Supabase init but allow app to start
    if (url.isEmpty || anonKey.isEmpty) {
      debugPrint(
        '[init] Missing SUPABASE_URL or SUPABASE_ANON_KEY. App will run without Supabase initialization.',
      );
      return;
    }

    try {
      await Supabase.initialize(url: url, anonKey: anonKey);
    } catch (e, st) {
      // Don't block app startup on initialization failure
      debugPrint('[init] Supabase initialization failed: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: Consumer(
        builder: (context, ref, _) {
          final mode = ref.watch(themeModeProvider);
          return MaterialApp.router(
            title: 'Supabase Auth App',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: mode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
