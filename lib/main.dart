import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(CinemaTheme.overlayStyle);
  runApp(
    const ProviderScope(
      child: CineGuideApp(),
    ),
  );
}

class CineGuideApp extends ConsumerWidget {
  const CineGuideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CINEGUIDE',
      debugShowCheckedModeBanner: false,
      theme: CinemaTheme.dark,
      routerConfig: router,
    );
  }
}
