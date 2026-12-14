import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/secret.dart';

class ShareSecretScreen extends StatelessWidget {
  final Secret secret;

  const ShareSecretScreen({
    super.key,
    required this.secret,
  });

  String get _shareUrl {
    final currentUri = Uri.base;

    final appBaseUri = Uri(
      scheme: currentUri.scheme,
      host: currentUri.host,
      port: currentUri.hasPort ? currentUri.port : null,
      path: currentUri.path,
    );

    return appBaseUri
        .replace(
          fragment: '/lookup?id=${Uri.encodeQueryComponent(secret.secretId)}',
        )
        .toString();
  }

  Future<void> _copyShareLink(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: _shareUrl),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share link copied successfully!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        title: const Text('Share Secret'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 70,
                ),
                const SizedBox(height: 25),
                const Text(
                  'Secret Created!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Your secret is ready to be shared.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 30),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Shareable Link',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D293B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    _shareUrl,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _copyShareLink(context),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy Share Link'),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Expires at',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  secret.expiresAt.toLocal().toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'The recipient can open this link, '
                  'check availability and reveal the secret.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Back to Create Secret'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
