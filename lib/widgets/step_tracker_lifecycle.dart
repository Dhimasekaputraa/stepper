import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

/// Membungkus root aplikasi: menjalankan perekam langkah saat profil ada,
/// membiarkan sensor tetap didengarkan saat aplikasi di-minimize atau layar
/// dimatikan (selama proses masih hidup), dan memuat ulang angka saat
/// aplikasi kembali dibuka (hari bisa sudah berganti).
class StepTrackerLifecycle extends StatefulWidget {
  const StepTrackerLifecycle({super.key, required this.child});

  final Widget child;

  @override
  State<StepTrackerLifecycle> createState() => _StepTrackerLifecycleState();
}

class _StepTrackerLifecycleState extends State<StepTrackerLifecycle>
    with WidgetsBindingObserver {
  late final AppState _app;
  bool _hasProfile = false;

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _app.stepRecorder.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_app.profile != null) {
        // Pasang ulang langganan dan ambil snapshot: langkah yang terjadi
        // selama aplikasi di latar belakang masuk sebagai selisih sensor.
        _app.refreshSteps();
        _app.stepRecorder.start();
      }
    } else {
      // Jangan memutus langganan sensor: cukup simpan pembacaan tertunda.
      _app.stepRecorder.flush();
    }
  }

  @override
  Widget build(BuildContext context) {
    final has = context.select<AppState, bool>((s) => s.profile != null);
    if (has != _hasProfile) {
      _hasProfile = has;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        has ? _app.stepRecorder.start() : _app.stepRecorder.stop();
      });
    }
    return widget.child;
  }
}
