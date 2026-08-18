import 'package:flutter/material.dart';

import '../core/theme/whileaway_theme.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../ui/screens/auth/auth_screens.dart';
import '../ui/screens/main/main_shell.dart';
import 'route_factory.dart';

class WhileAwayApp extends StatefulWidget {
  const WhileAwayApp({super.key, required this.controller});
  final AppController controller;

  @override
  State<WhileAwayApp> createState() => _WhileAwayAppState();
}

class _WhileAwayAppState extends State<WhileAwayApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      widget.controller.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      widget.controller.onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        title: 'WhileAway',
        debugShowCheckedModeBanner: false,
        theme: buildWhileAwayTheme(),
        onGenerateRoute: WaRouteFactory.generate,
        home: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            switch (widget.controller.status) {
              case AppStatus.launching:
                return const SplashScreen();
              case AppStatus.signedOut:
                return const WelcomeScreen();
              case AppStatus.locked:
                return const AppUnlockScreen();
              case AppStatus.offline:
                return const OfflineStartupScreen();
              case AppStatus.signedIn:
                return const MainShell();
            }
          },
        ),
      ),
    );
  }
}
