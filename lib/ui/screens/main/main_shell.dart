import 'package:flutter/material.dart';

import '../../../app/route_names.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../state/app_scope.dart';
import '../features/chat_screens.dart';
import '../features/memory_screens.dart';
import 'home_screen.dart';
import 'us_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});
  final int initialIndex;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int index = widget.initialIndex;
  final pages = const [HomeScreen(), MemoriesScreen(), SizedBox.shrink(), ChatScreen(), UsScreen()];

  void select(int value) {
    if (value == 2) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const CreateTypeSheet(),
      );
      return;
    }
    setState(() => index = value);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: WaColors.ivory,
        body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: select,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories_rounded), label: 'Memories'),
            NavigationDestination(icon: _CreateNavIcon(), label: 'Create'),
            NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'Chat'),
            NavigationDestination(icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: 'Us'),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: c.pendingCall == null ? null : FloatingActionButton.small(
          heroTag: 'pending-call',
          onPressed: () => Navigator.pushNamed(context, WaRoutes.incomingCall, arguments: c.pendingCall),
          child: const Icon(Icons.call_rounded),
        ),
      ),
    );
  }
}

class _CreateNavIcon extends StatelessWidget {
  const _CreateNavIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 34,
        decoration: BoxDecoration(color: WaColors.burgundy, borderRadius: BorderRadius.circular(13)),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      );
}
