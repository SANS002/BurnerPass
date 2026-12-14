import 'package:flutter/material.dart';

import '../services/secret_api_service.dart';
import 'reveal_secret_screen.dart';

class LookupSecretScreen extends StatefulWidget {
  final String? initialSecretId;

  const LookupSecretScreen({
    super.key,
    this.initialSecretId,
  });

  @override
  State<LookupSecretScreen> createState() => _LookupSecretScreenState();
}

class _LookupSecretScreenState extends State<LookupSecretScreen> {
  final TextEditingController _secretIdController = TextEditingController();

  final SecretApiService _apiService = SecretApiService();

  bool _isLoading = false;

  Map<String, dynamic>? _statusData;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _secretIdController.text = widget.initialSecretId ?? '';

    if (widget.initialSecretId?.isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _checkSecret();
        }
      });
    }
  }

  @override
  void dispose() {
    _secretIdController.dispose();
    super.dispose();
  }

  Future<void> _checkSecret() async {
    final secretId = _secretIdController.text.trim();

    if (secretId.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a Secret ID';
        _statusData = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusData = null;
    });

    try {
      final result = await _apiService.checkSecretStatus(
        secretId: secretId,
      );

      if (!mounted) return;

      setState(() {
        _statusData = result;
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

  void _openRevealScreen() {
    final secretId = _statusData?['id']?.toString();

    if (secretId == null || secretId.isEmpty) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RevealSecretScreen(
          secretId: secretId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAccessible = _statusData?['is_accessible'] == true;

    final expiryValue = _statusData?['expires_at'];

    final expiryDate =
        expiryValue == null ? null : DateTime.tryParse(expiryValue.toString());

    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        title: const Text('Find Your Secret'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 480,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Retrieve a secret.',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Enter the Secret ID to check its availability.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Secret ID',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _secretIdController,
                  decoration: InputDecoration(
                    hintText: 'Enter your Secret ID',
                    filled: true,
                    fillColor: const Color(0xFF1D293B),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _checkSecret,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Check Secret'),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 25),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 15,
                    ),
                  ),
                ],
                if (_statusData != null) ...[
                  const SizedBox(height: 25),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAccessible
                              ? 'Secret is available'
                              : 'Secret is unavailable',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isAccessible
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                        ),
                        if (expiryDate != null) ...[
                          const SizedBox(height: 15),
                          const Text(
                            'Expires at:',
                            style: TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            expiryDate.toLocal().toString(),
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ],
                        if (isAccessible) ...[
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _openRevealScreen,
                              icon: const Icon(Icons.visibility),
                              label: const Text(
                                'Reveal Secret',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Warning: Revealing the secret '
                            'will permanently burn it.',
                            style: TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
