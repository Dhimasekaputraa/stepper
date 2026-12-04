import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../state/app_state.dart';
import '../state/chat_controller.dart';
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
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: const [
          HomeScreen(),
          AiAssistantScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: keyboardOpen
          ? null
          : _BottomNav(
              index: tab,
              onTap: (i) {
                FocusManager.instance.primaryFocus?.unfocus();
                context.read<AppState>().setTab(i);
              },
            ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.auto_awesome, 'AI Assistant'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Color(0xFF8C8C8C), width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 30,
                          color: i == index
                              ? AppColors.primary
                              : const Color(0xFF7A7A7A),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$2,
                          style: AppText.body(
                            12,
                            weight: FontWeight.w700,
                            color: i == index
                                ? AppColors.primary
                                : const Color(0xFF7A7A7A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
