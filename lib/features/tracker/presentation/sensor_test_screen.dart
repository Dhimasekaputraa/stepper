import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

///  - pembacaan pertama = baseline (0 langkah)          -> BR-08
///  - sensor_total < pembacaan terakhir (reboot)        -> FR-TRK-02
///    delta = sensor_total yang baru
/// Layar bakal dihapus setelah modul tracker selesai.
class SensorTestScreen extends StatefulWidget {
  const SensorTestScreen({super.key});

  @override
  State<SensorTestScreen> createState() => _SensorTestScreenState();
}

class _Reading {
  _Reading({
    required this.time,
    required this.total,
    required this.delta,
    required this.rebootDetected,
  });

  final DateTime time;
  final int total;
  final int delta;
  final bool rebootDetected;
}

class _SensorTestScreenState extends State<SensorTestScreen>
    with WidgetsBindingObserver {
  PermissionStatus? _permission;
  StreamSubscription<StepCount>? _subscription;
  String? _error;

  int? _rawTotal;
  int? _lastTotal;
  int _sessionSteps = 0;
  int _rebootCount = 0;
  DateTime? _lastUpdate;
  final List<_Reading> _log = [];

  bool get _granted => _permission?.isGranted ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  /// Pengguna bisa memberi izin lewat Setelan lalu kembali ke aplikasi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _recheckPermission();
  }

  Future<void> _requestPermission() async {
    final status = await Permission.activityRecognition.request();
    if (!mounted) return;
    setState(() => _permission = status);
    if (status.isGranted) _startListening();
  }

  Future<void> _recheckPermission() async {
    final status = await Permission.activityRecognition.status;
    if (!mounted) return;
    setState(() => _permission = status);
    if (status.isGranted && _subscription == null) _startListening();
  }

  void _startListening() {
    _subscription?.cancel();
    setState(() => _error = null);
    _subscription = Pedometer.stepCountStream.listen(
      _onStep,
      onError: _onError,
      cancelOnError: false,
    );
  }

  void _onStep(StepCount event) {
    final total = event.steps;
    final last = _lastTotal;

    var delta = 0;
    var reboot = false;
    if (last != null) {
      if (total >= last) {
        delta = total - last;
      } else {
        delta = total; // ponsel di-reboot, penghitung mulai dari nol lagi
        reboot = true;
      }
    }

    setState(() {
      _error = null;
      _rawTotal = total;
      _lastTotal = total;
      _sessionSteps += delta;
      _lastUpdate = DateTime.now();
      if (reboot) _rebootCount++;
      _log.insert(
        0,
        _Reading(
          time: _lastUpdate!,
          total: total,
          delta: delta,
          rebootDetected: reboot,
        ),
      );
      if (_log.length > 30) _log.removeLast();
    });
  }

  void _onError(Object error) {
    if (!mounted) return;
    setState(() => _error = error.toString());
  }

  void _resetSession() {
    setState(() {
      _lastTotal = null;
      _sessionSteps = 0;
      _rebootCount = 0;
      _log.clear();
    });
    // Pembacaan berikutnya akan menjadi baseline baru.
    _startListening();
  }

  static String _clock(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}.${two(t.minute)}.${two(t.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uji sensor langkah')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (!_granted) _buildPermissionCard() else ..._buildTestBody(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- izin

  Widget _buildPermissionCard() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final checking = _permission == null;
    final permanent = _permission?.isPermanentlyDenied ?? false;

    final String title;
    final String body;
    if (checking) {
      title = 'Memeriksa izin…';
      body = 'Tunggu sebentar.';
    } else if (permanent) {
      title = 'Izin aktivitas fisik dimatikan';
      body = 'Buka Setelan, pilih Izin, lalu aktifkan Aktivitas fisik agar '
          'langkahmu bisa dihitung.';
    } else {
      title = 'Izinkan akses aktivitas fisik';
      body = 'Stepper membaca sensor langkah di ponsel untuk '
          'menghitung langkahmu. Data tetap di perangkat.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.directions_walk_rounded,
                size: 40, color: scheme.primary),
            const SizedBox(height: 20),
            Text(title, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(body, style: text.bodyLarge),
            if (!checking) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: permanent ? openAppSettings : _requestPermission,
                child: Text(permanent ? 'Buka setelan' : 'Izinkan'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------- isi uji

  List<Widget> _buildTestBody() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return [
      // Satu-satunya elemen yang "berteriak": angka langkah.
      Container(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Langkah sejak layar dibuka',
              style: text.titleMedium?.copyWith(color: scheme.onPrimary),
            ),
            const SizedBox(height: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                '$_sessionSteps',
                key: ValueKey(_sessionSteps),
                style: text.displayLarge?.copyWith(
                  color: scheme.primaryContainer,
                  fontSize: 88,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _rawTotal == null
                  ? 'Menunggu pembacaan sensor pertama…'
                  : 'Jalan beberapa langkah, angka ini akan naik.',
              style: text.bodyMedium?.copyWith(
                color: scheme.onPrimary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      if (_error != null) ...[
        _buildErrorCard(_error!),
        const SizedBox(height: 16),
      ],

      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _InfoRow(
                label: 'Total sensor (sejak ponsel menyala)',
                value: _rawTotal?.toString() ?? '–',
              ),
              _InfoRow(
                label: 'Baseline sesi ini',
                value: _lastTotal == null
                    ? '–'
                    : (_rawTotal! - _sessionSteps).toString(),
              ),
              _InfoRow(
                label: 'Reboot terdeteksi',
                value: '$_rebootCount kali',
              ),
              _InfoRow(
                label: 'Pembaruan terakhir',
                value: _lastUpdate == null ? '–' : _clock(_lastUpdate!),
                isLast: true,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),

      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _resetSession,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Mulai ulang sesi'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),

      Text('Pembacaan terbaru', style: text.titleLarge),
      const SizedBox(height: 12),
      if (_log.isEmpty)
        Text(
          'Belum ada pembacaan. Sensor biasanya mengirim data setelah kamu '
          'mulai berjalan.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        )
      else
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                for (final r in _log)
                  ListTile(
                    dense: true,
                    title: Text('Total ${r.total}'),
                    subtitle: Text(
                      r.rebootDetected
                          ? '${_clock(r.time)} · reboot, delta = total baru'
                          : _clock(r.time),
                    ),
                    trailing: Text(
                      '+${r.delta}',
                      style: text.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _buildErrorCard(String message) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sensor tidak bisa dibaca',
            style: text.titleMedium?.copyWith(color: scheme.onErrorContainer),
          ),
          const SizedBox(height: 6),
          Text(
            'Ponsel ini mungkin tidak punya sensor langkah, atau aplikasi berjalan di emulator/desktop.'
            'Coba Jalankan aplikasi di perangkat Android yang memilik sensor langkah.\n\n'
            'Detail: $message',
            style: text.bodyMedium?.copyWith(color: scheme.onErrorContainer),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: text.bodyMedium)),
          const SizedBox(width: 16),
          Text(
            value,
            style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
