import 'package:flutter/material.dart';

import '../services/secret_api_service.dart';

class RevealSecretScreen extends StatefulWidget {
  final String secretId;

  const RevealSecretScreen({
    super.key,
    required this.secretId,
  });

  @override
  State<RevealSecretScreen> createState() => _RevealSecretScreenState();
}

class _RevealSecretScreenState extends State<RevealSecretScreen> {
  final SecretApiService _apiService = SecretApiService();

  bool _isLoading = false;

  String? _revealedSecret;

  String? _errorMessage;

  Future<void> _revealSecret() async {
    if (_revealedSecret != null || _isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.burnSecret(
        secretId: widget.secretId,
      );

      if (!mounted) return;

      final secretText = result['secret_text'];

      if (secretText == null) {
        throw Exception('Secret text was not returned.');
      }

      setState(() {
        _revealedSecret = secretText.toString();
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        title: const Text('Reveal Secret'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.lock_open,
                  color: Colors.orange,
                  size: 65,
                ),
                const SizedBox(height: 25),
                const Text(
                  'One-time Secret',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                if (_revealedSecret == null) ...[
                  const Text(
                    'Once revealed, this secret will be '
                    'permanently destroyed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _revealSecret,
                      icon: const Icon(Icons.visibility),
                      label: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('Reveal & Burn Secret'),
                    ),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                    ),
                  ),
                ],
                if (_revealedSecret != null) ...[
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 55,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Secret Revealed!',
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      _revealedSecret!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'This secret has been burned. '
                    'It cannot be retrieved again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 30),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
