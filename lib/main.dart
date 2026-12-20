import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'data/repositories/chat_repository.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_flow.dart';
import 'services/ai_instructor_service.dart';
import 'state/app_state.dart';
import 'state/chat_controller.dart';
import 'widgets/step_tracker_lifecycle.dart';
import 'services/reminder/reminder_background.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderScheduler.init(); 
  final appState = await AppState.create();
  if (appState.profile != null) {
    await ReminderScheduler.apply(appState.reminder);
  }
  final chat = ChatController(
    appState: appState,
    repository: ChatRepository(appState.database),
    ai: AiInstructorService(
      apiKey: AppConfig.geminiApiKey,
      modelName: AppConfig.geminiModel,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState),
        ChangeNotifierProvider<ChatController>.value(value: chat),
      ],
      child: const StepperApp(),
    ),
  );
}

class StepperApp extends StatelessWidget {
  const StepperApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    return MaterialApp(
      title: 'Stepper',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) {
        // Ikon status bar & navigasi sistem mengikuti tema yang aktif.
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: child!,
        );
      },
      home: const StepTrackerLifecycle(child: _RootGate()),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final hasProfile = context.select<AppState, bool>((s) => s.profile != null);
    return hasProfile ? const MainShell() : const OnboardingFlow();
  }
}