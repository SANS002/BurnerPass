import 'package:flutter/material.dart';

import '../models/secret.dart';
import '../services/secret_api_service.dart';
import 'share_secret_screen.dart';
import 'lookup_secret_screen.dart';

class CreateSecretScreen extends StatefulWidget {
  const CreateSecretScreen({super.key});

  @override
  State<CreateSecretScreen> createState() => _CreateSecretScreenState();
}

class _CreateSecretScreenState extends State<CreateSecretScreen> {
  final TextEditingController _secretController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  final SecretApiService _apiService = SecretApiService();

  int _selectedTtl = 24;
  bool _isLoading = false;

  @override
  void dispose() {
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _createSecret() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final secret = await _apiService.createSecret(
        secretText: _secretController.text.trim(),
        ttlHours: _selectedTtl,
      );

      if (!mounted) return;

      _openShareScreen(secret);
    } catch (error) {
      if (!mounted) return;

      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openShareScreen(Secret secret) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShareSecretScreen(
          secret: secret,
        ),
      ),
    );
  }

  void _openLookupScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LookupSecretScreen(),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Create Secret',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          color: Colors.orange,
                          size: 35,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'BurnerPass',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 45),
                    const Text(
                      'Share a secret.',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'One-time access. Complete privacy.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 35),
                    const Text(
                      'Your secret',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _secretController,
                      maxLines: 5,
                      maxLength: 10000,
                      decoration: InputDecoration(
                        hintText: 'Enter your secret message...',
                        filled: true,
                        fillColor: const Color(0xFF1D293B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF405069),
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a secret';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'Expiration time',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: _selectedTtl,
                      dropdownColor: const Color(0xFF1D293B),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF1D293B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text('1 hour'),
                        ),
                        DropdownMenuItem(
                          value: 24,
                          child: Text('24 hours'),
                        ),
                        DropdownMenuItem(
                          value: 72,
                          child: Text('3 days'),
                        ),
                        DropdownMenuItem(
                          value: 168,
                          child: Text('7 days'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTtl = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _createSecret,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Create Secret',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton(
                        onPressed: _openLookupScreen,
                        child: const Text(
                          'Already have a Secret ID? Retrieve it',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        'Your secret is encrypted and self-destructs.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
