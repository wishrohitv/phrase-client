import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF262626),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ProviderScope(child: PhraseApp()));
}

class PhraseApp extends ConsumerWidget {
  const PhraseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router so auth-driven redirects fire automatically
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Phrase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
