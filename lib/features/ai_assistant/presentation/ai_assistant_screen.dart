import 'package:flutter/material.dart';

/// PLACEHOLDER tab AI Assistant. Diganti oleh desain rekan tim.
/// Syarat agar router tidak perlu diubah: tetap bernama `AiAssistantScreen`,
/// konstruktor `const AiAssistantScreen({super.key})` tanpa parameter wajib.
class AiAssistantScreen extends StatelessWidget {
  const AiAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded,
                    size: 48, color: scheme.primary),
                const SizedBox(height: 16),
                Text('Stevi', style: text.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Halaman asisten AI sedang dikerjakan.',
                  textAlign: TextAlign.center,
                  style: text.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
