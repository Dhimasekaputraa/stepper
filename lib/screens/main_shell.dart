import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../state/app_state.dart';
import '../state/chat_controller.dart';
import '../widgets/floating_nav.dart';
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
      if (mounted) context.read<ChatController>().ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tabIndex);
    final mq = MediaQuery.of(context);
    final bottomInset = mq.viewInsets.bottom;
    final keyboardOpen = bottomInset > 0;

    return Scaffold(
      backgroundColor: context.colors.background,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            bottom: keyboardOpen ? bottomInset + 4 : 0,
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
              bottom: kFloatingNavGap + mq.viewPadding.bottom,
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