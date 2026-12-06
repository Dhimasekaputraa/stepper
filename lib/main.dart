import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'data/repositories/chat_repository.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_flow.dart';
import 'services/ai_instructor_service.dart';
import 'state/app_state.dart';
import 'state/chat_controller.dart';
import 'tracking/tracker_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && Platform.isAndroid) {
    FlutterForegroundTask.initCommunicationPort();
  }

  final appState = await AppState.create();
  final tracker = TrackerController(appState: appState, steps: appState.steps);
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
        ChangeNotifierProvider<TrackerController>.value(value: tracker),
      ],
      child: const StepperApp(),
    ),
  );

  unawaited(tracker.init());
}

class StepperApp extends StatelessWidget {
  const StepperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stepper',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _RootGate(),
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