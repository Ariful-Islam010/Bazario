import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/admin_constants.dart';
import 'core/router/admin_router.dart';
import 'core/theme/admin_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await Supabase.initialize(
    url: AdminConstants.supabaseUrl,
    publishableKey: AdminConstants.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: BazarioAdminApp()));
}

class BazarioAdminApp extends ConsumerWidget {
  const BazarioAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: 'Bazario Admin',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.theme,
      darkTheme: AdminTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
