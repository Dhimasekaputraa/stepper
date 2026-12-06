import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:workmanager/workmanager.dart';

import '../data/repositories/step_repository.dart';
import '../state/app_state.dart';
import 'background.dart';
import 'step_sensor.dart';
import 'step_tracker.dart';
import 'tracking_logic.dart';

enum TrackerPermission {
  unknown,
  granted,
  denied,
  permanentlyDenied,
}


class TrackerController extends ChangeNotifier with WidgetsBindingObserver {
  TrackerController({
    required AppState appState,
    required StepRepository steps,
  })  : _app = appState,
        _tracker = StepTracker(steps: steps);

  final AppState _app;
  final StepTracker _tracker;
  final PedometerStepSensor _sensor = const PedometerStepSensor();

  TrackerPermission permission = TrackerPermission.unknown;
  bool sensorUnavailable = false;
  bool serviceRunning = false;

  bool _active = false;
  bool _syncing = false;
  bool _foregroundTaskInitialized = false;
  String _windowKey = '';

  StreamSubscription<int>? _live;
  Timer? _flushTimer;
  int? _pendingTotal;
  Timer? _minuteTicker;

  bool get supported => !kIsWeb && Platform.isAndroid;


  Future<void> init() async {
    if (!supported) return;
    WidgetsBinding.instance.addObserver(this);
    _app.addListener(_onAppChanged);
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    _windowKey = _currentWindowKey();

    try {
      _initForegroundTask();
      await Workmanager().initialize(trackerCallbackDispatcher);
    } catch (e) {
      debugPrint('Inisialisasi tracker gagal: $e');
    }

    await refreshPermission();
    if (_app.profile != null && permission == TrackerPermission.granted) {
      await _activate();
    }
  }

  @override
  void dispose() {
    if (supported) {
      WidgetsBinding.instance.removeObserver(this);
      _app.removeListener(_onAppChanged);
      FlutterForegroundTask.removeTaskDataCallback(_onTaskData);
    }
    _flushTimer?.cancel();
    _minuteTicker?.cancel();
    _live?.cancel();
    super.dispose();
  }

  void _initForegroundTask() {
    if (_foregroundTaskInitialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'stepper_tracker',
        channelName: 'Pemantauan langkah',
        channelDescription:
            'Muncul saat Stepper memantau langkahmu selama Waktu Aktif Tracker.',
        channelImportance: NotificationChannelImportance.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(60000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
    _foregroundTaskInitialized = true;
  }


  Future<void> refreshPermission() async {
    if (!supported) return;
    _setPermission(await Permission.activityRecognition.status);
  }

  Future<void> requestPermission() async {
    if (!supported) return;
    if (permission == TrackerPermission.permanentlyDenied) {
      await openAppSettings();
      return;
    }
    _setPermission(await Permission.activityRecognition.request());
    if (permission == TrackerPermission.granted && _app.profile != null) {
      await _activate();
    }
  }

  void _setPermission(PermissionStatus status) {
    final next = status.isGranted
        ? TrackerPermission.granted
        : status.isPermanentlyDenied
            ? TrackerPermission.permanentlyDenied
            : TrackerPermission.denied;
    if (next != permission) {
      permission = next;
      notifyListeners();
    }
  }

  Future<void> _activate() async {
    if (_active) return;
    _active = true;
    await _snapshotAndRefresh();
    await _scheduleBackgroundSnapshots();
    await _startLive();
    await syncService();
    _minuteTicker ??=
        Timer.periodic(const Duration(minutes: 1), (_) => syncService());
  }

  Future<void> _deactivate() async {
    _active = false;
    await _stopLive();
    _minuteTicker?.cancel();
    _minuteTicker = null;
    try {
      await Workmanager().cancelByUniqueName(kSnapshotTaskName);
    } catch (e) {
      debugPrint('Gagal membatalkan snapshot: $e');
    }
    await syncService(); 
  }

  Future<void> _scheduleBackgroundSnapshots() async {
    try {
      final scheduled =
          await Workmanager().isScheduledByUniqueName(kSnapshotTaskName);
      if (!scheduled) {
        await Workmanager().registerPeriodicTask(
          kSnapshotTaskName,
          kSnapshotTaskName,
          frequency: const Duration(minutes: 15),
        );
      }
    } catch (e) {
      debugPrint('Gagal menjadwalkan snapshot: $e');
    }
  }


  Future<void> _snapshotAndRefresh() async {
    final result = await _tracker.snapshot();
    if (result.status == SnapshotStatus.sensorUnavailable) {
      sensorUnavailable = true;
    } else if (result.status != SnapshotStatus.noReading) {
      sensorUnavailable = false;
    }
    await _app.refreshSteps();
    notifyListeners();
  }

  /// Dipanggil saat pengguna menarik layar Beranda untuk menyegarkan.
  Future<void> refreshNow() async {
    if (_active) {
      await _snapshotAndRefresh();
    } else {
      await _app.refreshSteps();
    }
  }

  Future<void> _startLive() async {
    if (_live != null) return;
    try {
      final stream = await _sensor.totalStream();
      _live = stream.listen(
        _onSensorTotal,
        onError: (Object error) {
          sensorUnavailable = true;
          notifyListeners();
        },
      );
    } catch (_) {
      sensorUnavailable = true;
      notifyListeners();
    }
  }

  Future<void> _stopLive() async {
    await _live?.cancel();
    _live = null;
    _flushTimer?.cancel();
    _flushTimer = null;
    await _flush();
  }

  void _onSensorTotal(int total) {
    if (sensorUnavailable) {
      sensorUnavailable = false;
      notifyListeners();
    }
    _pendingTotal = total;
    _flushTimer ??= Timer(const Duration(seconds: 2), () {
      _flushTimer = null;
      unawaited(_flush());
    });
  }

  Future<void> _flush() async {
    final total = _pendingTotal;
    _pendingTotal = null;
    if (total == null) return;
    try {
      await _tracker.recordTotal(total, DateTime.now());
      await _app.refreshSteps();
    } catch (e) {
      debugPrint('Gagal mencatat langkah: $e');
    }
  }

  Future<void> syncService({bool askNotification = false}) async {
    if (!supported || _syncing) return;
    _syncing = true;
    try {
      final want = _app.profile != null &&
          permission == TrackerPermission.granted &&
          shouldMonitor(_app.reminder, DateTime.now());
      final running = await FlutterForegroundTask.isRunningService;

      if (want && !running) {
        if (askNotification) await _askNotificationPermission();
        final result = await FlutterForegroundTask.startService(
          serviceId: kTrackerServiceId,
          notificationTitle: 'Stepper memantau langkahmu',
          notificationText: 'Aktif selama Waktu Aktif Tracker.',
          callback: startTrackerService,
        );
        debugPrint('Mulai service: $result');
      } else if (!want && running) {
        await FlutterForegroundTask.stopService();
      }

      final nowRunning = await FlutterForegroundTask.isRunningService;
      if (nowRunning != serviceRunning) {
        serviceRunning = nowRunning;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Sinkronisasi service gagal: $e');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _askNotificationPermission() async {
    final status = await FlutterForegroundTask.checkNotificationPermission();
    if (status != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
  }

  void _onTaskData(Object data) {
    if (data is Map && data['event'] == 'steps') {
      unawaited(_app.refreshSteps());
    }
  }


  String _currentWindowKey() {
    final r = _app.reminder;
    return '${r.activeWindowEnabled}|${r.activeStart}|${r.activeEnd}';
  }

  void _onAppChanged() {
    if (_app.profile != null &&
        !_active &&
        permission == TrackerPermission.granted) {
      unawaited(_activate());
    }
    final key = _currentWindowKey();
    if (key != _windowKey) {
      _windowKey = key;
      if (_active) unawaited(syncService(askNotification: true));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_onResumed());
    } else if (state == AppLifecycleState.paused) {
      unawaited(_stopLive());
    }
  }

  Future<void> _onResumed() async {
    await refreshPermission();
    if (_app.profile == null) return;
    if (permission != TrackerPermission.granted) {
      await _deactivate();
      return;
    }
    if (!_active) {
      await _activate();
      return;
    }
    await _snapshotAndRefresh();
    await _startLive();
    await syncService();
  }
}
