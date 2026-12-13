import 'package:flutter/material.dart';

class CafeLoadState extends StatelessWidget {
  final String message;
  final bool loading;
  final VoidCallback? onRetry;
  const CafeLoadState({super.key, required this.message, this.loading = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (loading) const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, softWrap: true),
          if (onRetry != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FilledButton.icon(onPressed: onRetry,
                icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
            ),
        ]),
      ),
    );
  }
}
