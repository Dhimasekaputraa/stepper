import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../state/chat_controller.dart';
import '../tracking/tracker_controller.dart';
import '../widgets/floating_nav.dart';
import '../widgets/tracker_banner.dart';
import 'ai_assistant_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';


class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChatController>().ensureLoaded();
      _maybeAskActivityPermission();
    });
  }

  Future<void> _maybeAskActivityPermission() async {
    final tracker = context.read<TrackerController>();
    if (!tracker.supported) return;
    await tracker.refreshPermission();
    if (!mounted || tracker.permission != TrackerPermission.denied) return;

    final agreed = await showActivityPermissionDialog(context);
    if (agreed == true) await tracker.requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tabIndex);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: tab,
              children: const [
                HomeScreen(),
                AiAssistantScreen(),
                ProfileScreen(),
              ],
            ),
          ),
          if (!keyboardOpen)
            Positioned(
              left: kFloatingNavSideMargin,
              right: kFloatingNavSideMargin,
              bottom: kFloatingNavGap + MediaQuery.viewPaddingOf(context).bottom,
              child: FloatingNavBar(
                index: tab,
                onTap: (i) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  context.read<AppState>().setTab(i);
                },
              ),
            ),
        ],
      ),
    );
  }
}