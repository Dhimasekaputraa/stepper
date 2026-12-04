import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class StepperApp extends ConsumerStatefulWidget {
  const StepperApp({super.key});

  @override
  ConsumerState<StepperApp> createState() => _StepperAppState();
}

class _StepperAppState extends ConsumerState<StepperApp>
    with WidgetsBindingObserver {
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

  bool get _hasProfile => ref.read(hasProfileProvider).value ?? false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final recorder = ref.read(foregroundRecorderProvider);
    switch (state) {
      case AppLifecycleState.resumed:
        ref.invalidate(todayStepsProvider); // hari bisa sudah berganti
        ref.invalidate(weekSummaryProvider);
        if (_hasProfile) recorder.start(); // snapshot + dengarkan sensor
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        recorder.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mulai/berhenti merekam saat profil ada/tidak ada (mis. selesai
    // onboarding, atau setelah "Hapus semua data").
    ref.listen(hasProfileProvider, (_, next) {
      final recorder = ref.read(foregroundRecorderProvider);
      if (next.value == true) {
        recorder.start();
      } else {
        recorder.stop();
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Stepper',
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
